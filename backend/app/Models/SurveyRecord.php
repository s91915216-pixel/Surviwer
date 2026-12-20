<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\SoftDeletes;

#[Fillable([
    'id', 'vessel_id', 'created_by', 'status', 'survey_date', 'port',
    'survey_type', 'bl_cargo_mt', 'shore_scale_cargo_mt', 'remarks',
    'payload', 'calculation_results', 'calculation_version', 'submitted_at',
    'reviewed_at', 'reviewed_by', 'approved_report',
])]
class SurveyRecord extends Model
{
    use SoftDeletes;

    public $incrementing = false;

    protected $keyType = 'string';
    protected $hidden = ['approved_report'];

    protected function casts(): array
    {
        return [
            'survey_date' => 'date',
            'bl_cargo_mt' => 'decimal:3',
            'shore_scale_cargo_mt' => 'decimal:3',
            'payload' => 'array',
            'calculation_results' => 'array',
            'submitted_at' => 'datetime',
            'reviewed_at' => 'datetime',
            'approved_report' => 'array',
        ];
    }

    public function vessel(): BelongsTo
    {
        return $this->belongsTo(Vessel::class);
    }

    public function creator(): BelongsTo
    {
        return $this->belongsTo(User::class, 'created_by');
    }

    public function readings(): HasMany
    {
        return $this->hasMany(DraftReading::class, 'survey_id');
    }

    public function observations(): HasMany
    {
        return $this->hasMany(DraftReadingObservation::class, 'survey_id');
    }
}
