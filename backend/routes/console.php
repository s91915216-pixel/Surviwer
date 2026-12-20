<?php

use Illuminate\Foundation\Inspiring;
use Illuminate\Support\Facades\Artisan;

Artisan::command('inspire', function () {
    $this->comment(Inspiring::quote());
})->purpose('Display an inspiring quote');


Artisan::command('survey-data:reset {--backup=} {--checksum=} {--confirm=}', function (\App\Services\SurveyDatasetMaintenance $maintenance) {
    try {
        $result = $maintenance->reset((string) $this->option('backup'), (string) $this->option('checksum'), (string) $this->option('confirm'));
        $this->info(json_encode($result, JSON_THROW_ON_ERROR));
        return 0;
    } catch (\Throwable $error) {
        $this->error($error->getMessage());
        return 1;
    }
})->purpose('Operator-only, backup-guarded reset of ship/survey records; keeps users and login sessions.');
