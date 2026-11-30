<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

#[Fillable([
    'id', 'vessel_id', 'draft_m', 'volume_m3', 'displacement_mt',
    'tpc_mt_per_cm', 'lcb_m', 'lcf_m', 'mtc_mt_m', 'tkm_m', 'vcb_m',
    'lkm_m', 'disp_mt', 'ext_m', 'source_version',
])]
class HydrostaticPoint extends Model
{
    public $incrementing = false;

    protected $keyType = 'string';

    protected function casts(): array
    {
        return [
            'draft_m' => 'decimal:3',
            'volume_m3' => 'decimal:3',
            'displacement_mt' => 'decimal:3',
            'tpc_mt_per_cm' => 'decimal:3',
            'lcb_m' => 'decimal:3',
            'lcf_m' => 'decimal:3',
            'mtc_mt_m' => 'decimal:3',
            'tkm_m' => 'decimal:3',
            'vcb_m' => 'decimal:3',
            'lkm_m' => 'decimal:3',
            'disp_mt' => 'decimal:3',
            'ext_m' => 'decimal:3',
        ];
    }

    public function vessel(): BelongsTo
    {
        return $this->belongsTo(Vessel::class);
    }
}
