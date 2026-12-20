<?php
namespace App\Services;

use App\Models\SurveyRecord;
use Illuminate\Support\Facades\Storage;

final class SurveyReport
{
    public function document(SurveyRecord $survey): array
    {
        if ($survey->status === 'approved' && $survey->approved_report) return $survey->approved_report;
        $survey->loadMissing(['vessel', 'creator', 'readings', 'observations.reviews']);
        $readings = $survey->readings->pluck('reading_m', 'station')->all();
        foreach (['FP','FS','MP','MS','AP','AS'] as $station) {
            if (!isset($readings[$station])) abort(422, 'All six recorded readings are required for a report.');
        }
        if (!$survey->calculation_results) abort(422, 'A server calculation is required for a report.');
        $cargo = $survey->calculation_results['cargo_mt'] ?? null;
        return [
            'schema_version' => 'survey-report-v1',
            'generated_at' => now()->toISOString(),
            'survey_id' => $survey->id, 'status' => $survey->status,
            'survey_date' => $survey->survey_date->toDateString(), 'port' => $survey->port,
            'survey_type' => $survey->survey_type,
            'vessel' => $survey->calculation_results['vessel_snapshot'] ?? $survey->vessel->toArray(),
            'readings' => $readings, 'calculations' => $survey->calculation_results,
            'calculation_version' => $survey->calculation_version,
            'reconciliation' => [
                'units' => 'MT', 'bl_cargo' => $survey->bl_cargo_mt, 'draft_cargo' => $cargo,
                'shore_cargo' => $survey->shore_scale_cargo_mt,
                'bl_short_excess' => $cargo === null || $survey->bl_cargo_mt === null ? null : (float)$cargo-(float)$survey->bl_cargo_mt,
                'shore_discrepancy' => $cargo === null || $survey->shore_scale_cargo_mt === null ? null : (float)$survey->shore_scale_cargo_mt-(float)$cargo,
                'rule' => 'B/L excess (+)/short (-) = Draft - B/L; Shore discrepancy = Shore - Draft',
            ],
            'surveyor' => $survey->creator?->only(['id','name']),
            'reviewer_id' => $survey->reviewed_by, 'reviewed_at' => $survey->reviewed_at?->toISOString(),
            'remarks' => $survey->remarks,
            'evidence' => $survey->observations->map(fn ($o) => [
                'station' => $o->station, 'suggestion' => $o->suggested_reading_m,
                'confidence' => $o->confidence, 'captured_at' => $o->captured_at,
                'raw_text' => $o->raw_ocr_text, 'model_version' => $o->model_version,
                'extraction_metadata' => $o->extraction_metadata,
                'image_url' => $this->mediaUrl($o->image_path), 'video_url' => $this->mediaUrl($o->video_path),
                'reviews' => $o->reviews->toArray(),
            ])->all(),
        ];
    }

    private function mediaUrl(?string $value): ?string
    {
        if (!$value) return null;
        $path = parse_url($value, PHP_URL_PATH);
        if (!is_string($path) || !str_starts_with($path, '/storage/') || str_contains(rawurldecode($path), '..')) return null;
        $host = parse_url($value, PHP_URL_HOST);
        if ($host && $host !== parse_url(config('app.url'), PHP_URL_HOST)) return null;
        return url($path);
    }

    public function pdf(array $report): string
    {
        $publicRoot = realpath(Storage::disk('public')->path(''));
        foreach ($report['evidence'] as &$evidence) {
            $evidence['local_image'] = null;
            $path = parse_url($evidence['image_url'] ?? '', PHP_URL_PATH);
            if (!$publicRoot || !$path || !str_starts_with($path, '/storage/')) continue;
            $file = realpath(Storage::disk('public')->path(rawurldecode(substr($path, 9))));
            if ($file && str_starts_with($file, $publicRoot.DIRECTORY_SEPARATOR) && is_file($file) && filesize($file) <= 20*1024*1024 && in_array(strtolower(pathinfo($file, PATHINFO_EXTENSION)), ['jpg','jpeg','png','webp'])) $evidence['local_image'] = $file;
        }
        unset($evidence);
        $options = new \Dompdf\Options(['isRemoteEnabled' => false, 'isPhpEnabled' => false, 'isJavascriptEnabled' => false, 'defaultFont' => 'DejaVu Sans', 'chroot' => $publicRoot ?: storage_path('app/public')]);
        $pdf = new \Dompdf\Dompdf($options);
        $pdf->loadHtml(view('reports.survey', ['report'=>$report])->render());
        $pdf->setPaper('A4'); $pdf->render();
        $pdf->getCanvas()->page_text(460, 815, 'Page {PAGE_NUM} / {PAGE_COUNT}', null, 8);
        return $pdf->output();
    }
}
