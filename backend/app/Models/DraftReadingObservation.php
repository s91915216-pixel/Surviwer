<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

#[Fillable([
    'id', 'survey_id', 'station', 'captured_at', 'image_path', 'media_type', 'video_path',
    'image_sha256', 'raw_ocr_text', 'suggested_reading_m', 'confidence',
    'model_version', 'source', 'created_by', 'extraction_metadata',
])]
class DraftReadingObservation extends Model
{
    public $incrementing = false;

    protected $keyType = 'string';

    protected function casts(): array
    {
        return [
            'captured_at' => 'datetime',
            'suggested_reading_m' => 'decimal:3',
            'confidence' => 'decimal:3',
            'extraction_metadata' => 'array',
        ];
    }

    public function survey(): BelongsTo
    {
        return $this->belongsTo(SurveyRecord::class, 'survey_id');
    }

    public function reviews(): HasMany
    {
        return $this->hasMany(DraftReadingReviewEvent::class, 'observation_id');
    }
}
