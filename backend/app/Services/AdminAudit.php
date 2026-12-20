<?php

namespace App\Services;

use Illuminate\Support\Facades\DB;

final class AdminAudit
{
    public static function deletion(string $entityType, string $entityId): void
    {
        DB::table('admin_audit_logs')->insert([
            'actor_id' => auth()->id(),
            'action' => 'delete',
            'entity_type' => $entityType,
            'entity_id' => $entityId,
            'created_at' => now(),
        ]);
    }
}
