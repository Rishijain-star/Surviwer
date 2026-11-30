<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Models\Vessel;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class VesselController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $vessels = Vessel::query()
            ->when($request->string('search')->isNotEmpty(), function ($query) use ($request): void {
                $search = $request->string('search')->toString();
                $query->where(function ($inner) use ($search): void {
                    $inner->where('name', 'like', "%{$search}%")
                        ->orWhere('imo_number', 'like', "%{$search}%");
                });
            })
            ->orderBy('name')
            ->paginate(min($request->integer('per_page', 50), 100));

        return response()->json($vessels);
    }

    public function show(Vessel $vessel): JsonResponse
    {
        return response()->json([
            'vessel' => $vessel,
            'hydrostatic_points' => $vessel->hydrostaticPoints()->orderBy('draft_m')->get(),
        ]);
    }
}
