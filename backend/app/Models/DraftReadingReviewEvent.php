<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

#[Fillable([
    'id', 'observation_id', 'survey_id', 'station', 'action',
    'reviewed_reading_m', 'correction_reason', 'reviewer_id', 'reviewed_at',
])]
class DraftReadingReviewEvent extends Model
{
    public $incrementing = false;

    protected $keyType = 'string';

    protected function casts(): array
    {
        return [
            'reviewed_reading_m' => 'decimal:3',
            'reviewed_at' => 'datetime',
        ];
    }

    public function observation(): BelongsTo
    {
        return $this->belongsTo(DraftReadingObservation::class, 'observation_id');
    }

    public function reviewer(): BelongsTo
    {
        return $this->belongsTo(User::class, 'reviewer_id');
    }
}
