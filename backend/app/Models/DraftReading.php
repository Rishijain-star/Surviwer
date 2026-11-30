<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

#[Fillable([
    'id', 'survey_id', 'station', 'reading_m', 'captured_at',
    'observation_id', 'review_event_id', 'confidence', 'is_manual_override',
    'created_by',
])]
class DraftReading extends Model
{
    public $incrementing = false;

    protected $keyType = 'string';

    protected function casts(): array
    {
        return [
            'reading_m' => 'decimal:3',
            'captured_at' => 'datetime',
            'confidence' => 'decimal:3',
            'is_manual_override' => 'boolean',
        ];
    }

    public function survey(): BelongsTo
    {
        return $this->belongsTo(SurveyRecord::class, 'survey_id');
    }
}
