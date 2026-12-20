<?php
namespace App\Services;

use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Str;
use RuntimeException;

final class SurveyDatasetMaintenance
{
    // Explicit dependency order; users, credentials, tokens and user audit are excluded.
    public const TABLES = ['draft_readings', 'draft_reading_review_events', 'draft_reading_observations', 'survey_records', 'hydrostatic_points', 'vessels'];
    public const CONFIRMATION = 'DELETE-ALL-SHIPS-AND-SURVEYS-KEEP-USERS';

    private function lockDataset(): void
    {
        if (DB::getDriverName() === 'pgsql') {
            DB::statement('LOCK TABLE users, '.implode(', ', self::TABLES).', admin_audit_logs IN ACCESS EXCLUSIVE MODE');
        }
    }

    private function dataset(): array
    {
        $tables = [];
        foreach (self::TABLES as $table) $tables[$table] = DB::table($table)->orderBy('id')->get()->map(fn ($row) => (array) $row)->all();
        $tables['admin_audit_logs'] = DB::table('admin_audit_logs')->whereIn('entity_type', ['vessel', 'survey'])->orderBy('id')->get()->map(fn ($row) => (array) $row)->all();
        return ['tables' => $tables, 'user_vessel_assignments' => DB::table('users')->orderBy('id')->get(['id', 'default_vessel_id'])->map(fn ($row) => (array) $row)->all()];
    }

    private function checksum(array $data): string
    {
        return hash('sha256', json_encode($data, JSON_THROW_ON_ERROR | JSON_UNESCAPED_SLASHES));
    }

    public function export(int $actorId): array
    {
        return DB::transaction(function () use ($actorId): array {
            $this->lockDataset();
            $data = $this->dataset();
            $disk = Storage::disk('public');
            $files = $disk->allFiles('survey-evidence'); sort($files);
            $media = []; $size = 0;
            foreach ($files as $path) {
                $size += $disk->size($path);
                if ($size > 16 * 1024 * 1024) throw new RuntimeException('Evidence exceeds the safe export limit. Use an operator volume backup before reset.');
                $bytes = $disk->get($path);
                $media[] = ['path' => $path, 'sha256' => hash('sha256', $bytes), 'bytes' => strlen($bytes), 'base64' => base64_encode($bytes)];
            }
            $id = (string) Str::uuid(); $checksum = $this->checksum($data);
            $counts = array_map('count', $data['tables']);
            $counts['users_retained'] = count($data['user_vessel_assignments']);
            $counts['evidence_files'] = count($media);
            $manifest = array_map(fn ($file) => array_diff_key($file, ['base64' => true]), $media);
            DB::table('survey_data_backups')->insert(['id' => $id, 'dataset_sha256' => $checksum, 'counts' => json_encode($counts, JSON_THROW_ON_ERROR), 'media_manifest' => json_encode($manifest, JSON_THROW_ON_ERROR), 'status' => 'exported', 'actor_id' => $actorId, 'created_at' => now(), 'updated_at' => now()]);
            return ['format' => 'vessel-survey-dataset-v1', 'backup_id' => $id, 'dataset_sha256' => $checksum, 'created_at' => now()->toIso8601String(), 'counts' => $counts, ...$data, 'media' => $media];
        });
    }

    public function reset(string $id, string $checksum, string $confirmation): array
    {
        if ($confirmation !== self::CONFIRMATION) throw new RuntimeException('Explicit ship/survey reset confirmation is required.');
        return DB::transaction(function () use ($id, $checksum): array {
            $this->lockDataset();
            $backup = DB::table('survey_data_backups')->where('id', $id)->lockForUpdate()->first();
            if (!$backup || !hash_equals($backup->dataset_sha256, $checksum)) throw new RuntimeException('A matching downloaded backup is required.');
            if (in_array($backup->status, ['reset', 'completed'], true)) return ['backup_id' => $id, 'already_reset' => true];
            if (!hash_equals($backup->dataset_sha256, $this->checksum($this->dataset()))) throw new RuntimeException('Ship/survey data changed after export. Download a fresh backup before reset.');
            DB::table('users')->update(['default_vessel_id' => null]);
            foreach (self::TABLES as $table) DB::table($table)->delete();
            DB::table('admin_audit_logs')->whereIn('entity_type', ['vessel', 'survey'])->delete();
            DB::table('admin_audit_logs')->insert(['actor_id' => $backup->actor_id, 'action' => 'maintenance_reset', 'entity_type' => 'survey_dataset', 'entity_id' => $id, 'created_at' => now()]);
            DB::table('survey_data_backups')->where('id', $id)->update(['status' => 'reset', 'updated_at' => now()]);
            return ['backup_id' => $id, 'reset' => true, 'users_retained' => DB::table('users')->count()];
        });
    }

    public function cleanupEvidence(string $id): array
    {
        $backup = DB::table('survey_data_backups')->where('id', $id)->first();
        if (!$backup || !in_array($backup->status, ['reset', 'completed'], true)) throw new RuntimeException('A completed database reset is required before evidence cleanup.');
        if ($backup->status === 'completed') return ['completed' => true, 'already_clean' => true];
        if (DB::table('survey_records')->exists()) throw new RuntimeException('New surveys exist. Operator review is required before old evidence cleanup.');
        $manifest = json_decode($backup->media_manifest, true, 512, JSON_THROW_ON_ERROR);
        $disk = Storage::disk('public');
        foreach ($manifest as $file) {
            $path = $file['path'];
            if (!str_starts_with($path, 'survey-evidence/') || str_contains($path, '..') || str_contains($path, "\0")) throw new RuntimeException('Invalid backup evidence path.');
            if ($disk->exists($path) && !hash_equals($file['sha256'], hash('sha256', $disk->get($path)))) throw new RuntimeException('Evidence changed since backup. Cleanup stopped.');
        }
        foreach ($manifest as $file) {
            if ($disk->exists($file['path']) && !$disk->delete($file['path'])) throw new RuntimeException('Evidence cleanup failed. Retry using the same backup ID.');
        }
        DB::table('survey_data_backups')->where('id', $id)->update(['status' => 'completed', 'updated_at' => now()]);
        return ['completed' => true, 'evidence_files_removed' => count($manifest)];
    }
}
