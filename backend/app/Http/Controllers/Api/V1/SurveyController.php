<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Models\DraftReading;
use App\Models\DraftReadingObservation;
use App\Models\DraftReadingReviewEvent;
use App\Models\SurveyRecord;
use App\Models\User;
use App\Models\Vessel;
use App\Services\DraftSurveyCalculator;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Str;
use Symfony\Component\HttpKernel\Exception\HttpException;

class SurveyController extends Controller
{
    private const STATIONS = ['FP', 'FS', 'MP', 'MS', 'AP', 'AS'];

    public function index(Request $request): JsonResponse
    {
        $query = SurveyRecord::query()->with(['vessel', 'creator', 'readings', 'observations']);
        $this->scopeForUser($query, $request);

        $surveys = $query
            ->when($request->filled('status'), fn (Builder $q) => $q->where('status', $request->string('status')))
            ->when($request->filled('vessel_id'), fn (Builder $q) => $q->where('vessel_id', $request->string('vessel_id')))
            ->when($request->filled('search'), function (Builder $q) use ($request): void {
                $search = $request->string('search')->toString();
                $q->where(function (Builder $inner) use ($search): void {
                    $inner->where('port', 'like', "%{$search}%")
                        ->orWhere('survey_type', 'like', "%{$search}%")
                        ->orWhereHas('vessel', function (Builder $vessel) use ($search): void {
                            $vessel->where('name', 'like', "%{$search}%")
                                ->orWhere('imo_number', 'like', "%{$search}%");
                        });
                });
            })
            ->orderBy('survey_date', $request->string('sort', 'desc')->toString() === 'asc' ? 'asc' : 'desc')
            ->orderBy('id', $request->string('sort', 'desc')->toString() === 'asc' ? 'asc' : 'desc')
            ->paginate(min($request->integer('per_page', 25), 100));

        return response()->json($surveys);
    }

    public function store(Request $request): JsonResponse
    {
        $data = $request->validate([
            'id' => ['nullable', 'string', 'max:64'],
            'vessel_id' => ['required', 'exists:vessels,id'],
            'survey_date' => ['required', 'date'],
            'port' => ['nullable', 'string', 'max:190'],
            'survey_type' => ['nullable', 'string', 'max:80'],
            'bl_cargo_mt' => ['nullable', 'numeric', 'min:0'],
            'shore_scale_cargo_mt' => ['nullable', 'numeric', 'min:0'],
            'remarks' => ['nullable', 'string'],
            'status' => ['nullable', 'in:draft,submitted'],
            'payload' => ['nullable', 'array'],
            'calculation_results' => ['nullable', 'array'],
            'calculation_version' => ['nullable', 'string', 'max:80'],
        ]);

        $id = $data['id'] ?? (string) Str::uuid();
        $existing = SurveyRecord::withTrashed()->find($id);
        if ($existing && $existing->created_by !== $request->user()->id && ! $request->user()->isAdmin()) {
            throw new HttpException(403, 'This survey belongs to another surveyor.');
        }
        if ($existing && $existing->status === 'approved' && ! $request->user()->isAdmin()) {
            throw new HttpException(409, 'An approved survey cannot be changed by a surveyor.');
        }
        if ($existing && $existing->trashed()) {
            $existing->restore();
        }

        $survey = SurveyRecord::updateOrCreate(
            ['id' => $id],
            array_merge($data, [
                'id' => $id,
                'created_by' => $existing?->created_by ?? $request->user()->id,
                'survey_type' => $data['survey_type'] ?? 'draft_survey',
                'status' => $data['status'] ?? ($existing?->status ?? 'draft'),
            ]),
        );

        return response()->json(['survey' => $survey->load('vessel')], $existing ? 200 : 201);
    }

    public function show(Request $request, SurveyRecord $survey): JsonResponse
    {
        $this->ensureCanRead($request, $survey);

        return response()->json([
            'survey' => $survey->load(['vessel', 'creator', 'readings', 'observations.reviews']),
        ]);
    }

    public function update(Request $request, SurveyRecord $survey): JsonResponse
    {
        $this->ensureCanAccess($request, $survey);
        if ($survey->status === 'approved' && ! $request->user()->isAdmin()) {
            throw new HttpException(409, 'An approved survey cannot be edited by a surveyor.');
        }

        $data = $request->validate([
            'port' => ['sometimes', 'nullable', 'string', 'max:190'],
            'survey_type' => ['sometimes', 'nullable', 'string', 'max:80'],
            'bl_cargo_mt' => ['sometimes', 'nullable', 'numeric', 'min:0'],
            'shore_scale_cargo_mt' => ['sometimes', 'nullable', 'numeric', 'min:0'],
            'remarks' => ['sometimes', 'nullable', 'string'],
            'status' => ['sometimes', 'in:draft,submitted,under_review,approved,rejected'],
        ]);

        $survey->update($data);

        return response()->json(['survey' => $survey->fresh(['vessel', 'creator', 'readings'])]);
    }

    public function destroy(Request $request, SurveyRecord $survey): JsonResponse
    {
        $this->ensureCanAccess($request, $survey);
        if (! $request->user()->isAdmin() && $survey->status !== 'draft') {
            throw new HttpException(403, 'Only administrators can delete submitted or approved surveys.');
        }

        $survey->delete();

        return response()->json(['deleted' => true]);
    }

    public function submit(Request $request, SurveyRecord $survey): JsonResponse
    {
        $this->ensureCanAccess($request, $survey);
        $survey->update([
            'status' => 'submitted',
            'submitted_at' => now(),
        ]);

        return response()->json(['survey' => $survey->fresh()]);
    }

    public function calculate(Request $request, SurveyRecord $survey, DraftSurveyCalculator $calculator): JsonResponse
    {
        $this->ensureCanAccess($request, $survey);
        $data = $request->validate([
            'readings' => ['required', 'array:FP,FS,MP,MS,AP,AS'],
            'readings.FP' => ['required', 'numeric', 'between:0,30'],
            'readings.FS' => ['required', 'numeric', 'between:0,30'],
            'readings.MP' => ['required', 'numeric', 'between:0,30'],
            'readings.MS' => ['required', 'numeric', 'between:0,30'],
            'readings.AP' => ['required', 'numeric', 'between:0,30'],
            'readings.AS' => ['required', 'numeric', 'between:0,30'],
            'density' => ['nullable', 'numeric', 'between:0.5,2'],
            'deductables' => ['nullable', 'array'],
            'deductables.*' => ['numeric', 'min:0'],
        ]);

        $results = $calculator->calculate(
            $survey->vessel,
            $data['readings'],
            isset($data['density']) ? (float) $data['density'] : null,
            array_map('floatval', $data['deductables'] ?? []),
        );
        DB::transaction(function () use ($survey, $data, $results): void {
            $survey->update([
                'calculation_results' => $results,
                'calculation_version' => $results['calculation_version'],
            ]);
            foreach ($data['readings'] as $station => $readingValue) {
                DraftReading::updateOrCreate(
                    ['id' => "{$survey->id}:{$station}"],
                    [
                        'survey_id' => $survey->id,
                        'station' => $station,
                        'reading_m' => $readingValue,
                        'captured_at' => now(),
                    ],
                );
            }
        });

        return response()->json(['survey' => $survey->fresh(['vessel', 'readings']), 'results' => $results]);
    }

    public function storeObservation(Request $request): JsonResponse
    {
        $data = $request->validate([
            'id' => ['required', 'string', 'max:64'],
            'survey_id' => ['required', 'exists:survey_records,id'],
            'station' => ['required', 'in:FP,FS,MP,MS,AP,AS'],
            'captured_at' => ['required', 'date'],
            'image_path' => ['nullable', 'string', 'max:500'],
            'media_type' => ['nullable', 'in:image,video'],
            'video_path' => ['nullable', 'string', 'max:500'],
            'image_sha256' => ['nullable', 'string', 'size:64'],
            'raw_ocr_text' => ['nullable', 'string'],
            'suggested_reading_m' => ['nullable', 'numeric', 'between:0,30'],
            'confidence' => ['nullable', 'numeric', 'between:0,100'],
            'model_version' => ['nullable', 'string', 'max:120'],
            'source' => ['nullable', 'in:camera,manual,import'],
        ]);
        $survey = SurveyRecord::findOrFail($data['survey_id']);
        $this->ensureCanAccess($request, $survey);

        $observation = DraftReadingObservation::find($data['id']);
        if ($observation) {
            $sameObservation = $observation->survey_id === $data['survey_id']
                && $observation->station === $data['station']
                && $observation->image_sha256 === ($data['image_sha256'] ?? null)
                && (float) $observation->suggested_reading_m === (float) ($data['suggested_reading_m'] ?? 0);

            if (! $sameObservation) {
                throw new HttpException(409, 'Observation ID already exists with different data.');
            }

            return response()->json(['observation' => $observation], 200);
        }

        $observation = DraftReadingObservation::create(array_merge($data, [
            'created_by' => $request->user()->id,
            'source' => $data['source'] ?? 'camera',
        ]));

        return response()->json(['observation' => $observation], 201);
    }

    public function uploadObservationMedia(Request $request, SurveyRecord $survey, DraftReadingObservation $observation): JsonResponse
    {
        $this->ensureCanAccess($request, $survey);
        if ($observation->survey_id !== $survey->id) {
            throw new HttpException(422, 'Observation does not belong to this survey.');
        }

        $data = $request->validate([
            'media' => ['required', 'file', 'mimes:jpg,jpeg,png,webp,mp4,mov', 'max:20480'],
        ]);
        $path = $data['media']->store('survey-evidence/'.$survey->id, 'public');
        $mime = (string) $data['media']->getMimeType();
        $isVideo = str_starts_with($mime, 'video/');
        $updates = $isVideo
            ? ['video_path' => Storage::disk('public')->url($path)]
            : ['image_path' => Storage::disk('public')->url($path)];
        $updates['media_type'] = $isVideo
            ? ($observation->image_path ? 'image+video' : 'video')
            : ($observation->video_path ? 'image+video' : 'image');
        $observation->update($updates);

        return response()->json(['observation' => $observation->fresh()]);
    }

    public function reviewObservation(Request $request, DraftReadingObservation $observation): JsonResponse
    {
        $data = $request->validate([
            'id' => ['nullable', 'string', 'max:64'],
            'station' => ['required', 'in:FP,FS,MP,MS,AP,AS'],
            'action' => ['required', 'in:accepted,corrected,rejected'],
            'reviewed_reading_m' => ['required_unless:action,rejected', 'nullable', 'numeric', 'between:0,30'],
            'correction_reason' => ['nullable', 'string', 'max:500'],
            'reviewed_at' => ['nullable', 'date'],
        ]);
        $survey = $observation->survey;

        if ($observation->station !== $data['station']) {
            throw new HttpException(422, 'Observation station cannot be changed during review.');
        }

        $event = DB::transaction(function () use ($data, $request, $observation, $survey): DraftReadingReviewEvent {
            $event = DraftReadingReviewEvent::firstOrCreate(
                ['id' => $data['id'] ?? (string) Str::uuid()],
                [
                    'observation_id' => $observation->id,
                    'survey_id' => $survey->id,
                    'station' => $observation->station,
                    'action' => $data['action'],
                    'reviewed_reading_m' => $data['reviewed_reading_m'] ?? null,
                    'correction_reason' => $data['correction_reason'] ?? null,
                    'reviewer_id' => $request->user()->id,
                    'reviewed_at' => $data['reviewed_at'] ?? now(),
                ],
            );

            if ($event->action !== 'rejected' && $event->reviewed_reading_m !== null) {
                DraftReading::updateOrCreate(
                    ['survey_id' => $survey->id, 'station' => $observation->station],
                    [
                        'id' => "{$survey->id}:{$observation->station}",
                        'reading_m' => $event->reviewed_reading_m,
                        'captured_at' => $event->reviewed_at,
                        'observation_id' => $observation->id,
                        'review_event_id' => $event->id,
                        'confidence' => $observation->confidence,
                        'is_manual_override' => $event->action === 'corrected',
                        'created_by' => $request->user()->id,
                    ],
                );
            }

            $survey->update([
                'status' => 'under_review',
                'reviewed_at' => $event->reviewed_at,
                'reviewed_by' => $request->user()->id,
            ]);

            return $event;
        });

        return response()->json(['review_event' => $event->load('observation')], 201);
    }

    public function storeReview(Request $request): JsonResponse
    {
        $data = $request->validate([
            'id' => ['required', 'string', 'max:64'],
            'observation_id' => ['required', 'exists:draft_reading_observations,id'],
            'survey_id' => ['required', 'exists:survey_records,id'],
            'station' => ['required', 'in:FP,FS,MP,MS,AP,AS'],
            'action' => ['required', 'in:accepted,corrected,rejected'],
            'reviewed_reading_m' => ['required_unless:action,rejected', 'nullable', 'numeric', 'between:0,30'],
            'correction_reason' => ['nullable', 'string', 'max:500'],
            'reviewed_at' => ['required', 'date'],
        ]);
        $survey = SurveyRecord::findOrFail($data['survey_id']);
        $observation = DraftReadingObservation::findOrFail($data['observation_id']);
        $this->ensureCanAccess($request, $survey);
        if ($observation->survey_id !== $survey->id || $observation->station !== $data['station']) {
            throw new HttpException(422, 'Review scope does not match the observation.');
        }

        $event = DB::transaction(function () use ($data, $request, $observation, $survey): DraftReadingReviewEvent {
            $event = DraftReadingReviewEvent::firstOrCreate(
                ['id' => $data['id']],
                [
                    'observation_id' => $observation->id,
                    'survey_id' => $survey->id,
                    'station' => $observation->station,
                    'action' => $data['action'],
                    'reviewed_reading_m' => $data['reviewed_reading_m'] ?? null,
                    'correction_reason' => $data['correction_reason'] ?? null,
                    'reviewer_id' => $request->user()->id,
                    'reviewed_at' => $data['reviewed_at'],
                ],
            );
            if ($event->action !== 'rejected' && $event->reviewed_reading_m !== null) {
                DraftReading::updateOrCreate(
                    ['survey_id' => $survey->id, 'station' => $observation->station],
                    [
                        'id' => "{$survey->id}:{$observation->station}",
                        'reading_m' => $event->reviewed_reading_m,
                        'captured_at' => $event->reviewed_at,
                        'observation_id' => $observation->id,
                        'review_event_id' => $event->id,
                        'confidence' => $observation->confidence,
                        'is_manual_override' => $event->action === 'corrected',
                        'created_by' => $request->user()->id,
                    ],
                );
            }

            return $event;
        });

        return response()->json(['review_event' => $event->load('observation')], 201);
    }

    public function approve(Request $request, SurveyRecord $survey): JsonResponse
    {
        $this->ensureAdmin($request);
        if (! in_array($survey->status, ['submitted', 'under_review'], true)) {
            throw new HttpException(422, 'Only submitted surveys can be approved.');
        }
        if ($survey->calculation_results === null) {
            throw new HttpException(422, 'A completed draft survey calculation is required before approval.');
        }
        $survey->update([
            'status' => 'approved',
            'reviewed_at' => now(),
            'reviewed_by' => $request->user()->id,
        ]);

        return response()->json(['survey' => $survey->fresh()->load(['vessel', 'readings'])]);
    }

    public function accuracySummary(Request $request): JsonResponse
    {
        $this->ensureAdmin($request);
        $observations = DraftReadingObservation::query()->count();
        $latestEvents = DraftReadingReviewEvent::query()
            ->with('observation')
            ->latest('reviewed_at')
            ->get()
            ->unique('observation_id');
        $reviewed = $latestEvents->count();
        $corrected = $latestEvents->where('action', 'corrected')->count();
        $accepted = $latestEvents->where('action', 'accepted')->count();
        $rejected = $latestEvents->where('action', 'rejected')->count();
        $errors = $latestEvents
            ->filter(fn (DraftReadingReviewEvent $event): bool => $event->action !== 'rejected'
                && $event->reviewed_reading_m !== null
                && $event->observation?->suggested_reading_m !== null)
            ->map(fn (DraftReadingReviewEvent $event): float => abs(
                (float) $event->reviewed_reading_m - (float) $event->observation->suggested_reading_m,
            ));

        return response()->json([
            'observations' => $observations,
            'reviewed' => $reviewed,
            'accepted' => $accepted,
            'corrected' => $corrected,
            'rejected' => $rejected,
            'correction_rate_pct' => $reviewed > 0 ? round(($corrected / $reviewed) * 100, 3) : 0,
            'mean_absolute_error_m' => $errors->isNotEmpty() ? round($errors->avg(), 3) : null,
            'max_absolute_error_m' => $errors->isNotEmpty() ? round($errors->max(), 3) : null,
        ]);
    }

    public function adminSummary(Request $request): JsonResponse
    {
        $this->ensureAdmin($request);
        $startOfMonth = now()->startOfMonth();

        return response()->json([
            'vessels' => Vessel::query()->count(),
            'active_surveyors' => User::query()->where('role', 'surveyor')->where('is_active', true)->count(),
            'total_members' => User::query()->whereIn('role', ['user', 'surveyor'])->count(),
            'active_members' => User::query()->whereIn('role', ['user', 'surveyor'])->where('is_active', true)->count(),
            'inactive_members' => User::query()->whereIn('role', ['user', 'surveyor'])->where('is_active', false)->count(),
            'surveys_this_month' => SurveyRecord::query()->whereDate('survey_date', '>=', $startOfMonth)->count(),
            'needs_review' => SurveyRecord::query()->whereIn('status', ['submitted', 'under_review'])->count(),
        ]);
    }

    private function scopeForUser(Builder $query, Request $request): void
    {
        // Survey history is shared across active surveyors so that a user
        // taking over the same vessel can review the previous survey.
        // Mutating endpoints still use ensureCanAccess below.
    }

    private function ensureCanRead(Request $request, SurveyRecord $survey): void
    {
        if (! $request->user()->is_active) {
            throw new HttpException(403, 'Your account is inactive.');
        }
    }

    private function ensureCanAccess(Request $request, SurveyRecord $survey): void
    {
        if (! $request->user()->isAdmin() && $survey->created_by !== $request->user()->id) {
            throw new HttpException(403, 'You do not have access to this survey.');
        }
    }

    private function ensureAdmin(Request $request): void
    {
        if (! $request->user()->isAdmin()) {
            throw new HttpException(403, 'Administrator access is required.');
        }
    }
}
