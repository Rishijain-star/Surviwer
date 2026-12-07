<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;

#[Fillable([
    'id', 'name', 'imo_number', 'callsign', 'length_m', 'breadth_m',
    'max_draft_m', 'lbp_m', 'lbm_m', 'summer_draft_m', 'winter_draft_m',
    'fwa_mm', 'lightship_mt', 'lightship_kg', 'constant_mt', 'forward_mark_distance_m',
    'mid_mark_distance_m', 'aft_mark_distance_m', 'owner', 'flag',
    'official_number', 'source_name', 'source_version',
])]
class Vessel extends Model
{
    public $incrementing = false;

    protected $keyType = 'string';

    protected function casts(): array
    {
        return [
            'length_m' => 'decimal:3',
            'breadth_m' => 'decimal:3',
            'max_draft_m' => 'decimal:3',
            'lbp_m' => 'decimal:3',
            'lbm_m' => 'decimal:3',
            'summer_draft_m' => 'decimal:3',
            'winter_draft_m' => 'decimal:3',
            'fwa_mm' => 'decimal:3',
            'lightship_mt' => 'decimal:3',
            'lightship_kg' => 'decimal:3',
            'constant_mt' => 'decimal:3',
            'forward_mark_distance_m' => 'decimal:6',
            'mid_mark_distance_m' => 'decimal:6',
            'aft_mark_distance_m' => 'decimal:6',
        ];
    }

    public function hydrostaticPoints(): HasMany
    {
        return $this->hasMany(HydrostaticPoint::class);
    }

    public function surveys(): HasMany
    {
        return $this->hasMany(SurveyRecord::class);
    }
}
