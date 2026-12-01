<?php

namespace Tests\Feature;

use App\Models\DraftReadingObservation;
use App\Models\HydrostaticPoint;
use App\Models\SurveyRecord;
use App\Models\User;
use App\Models\Vessel;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Str;
use Tests\TestCase;

class DraftSurveyApiTest extends TestCase
{
    use RefreshDatabase;

    public function test_api_guard_returns_unauthorized_json_without_a_browser_redirect(): void
    {
        $this->get('/api/v1/admin/summary')
            ->assertUnauthorized();
    }

    public function test_admin_login_issues_an_admin_scoped_token(): void
    {
        $admin = User::factory()->create([
            'username' => 'captain.admin',
            'email' => 'admin@example.test',
            'password' => 'secret-password',
            'role' => 'admin',
        ]);

        $response = $this->postJson('/api/v1/admin/login', [
            'identifier' => 'admin@example.test',
            'password' => 'secret-password',
            'device_name' => 'test-browser',
        ]);

        $response->assertOk()
            ->assertJsonPath('user.id', $admin->id)
            ->assertJsonPath('user.role', 'admin');
        $this->assertDatabaseCount('personal_access_tokens', 1);
    }

    public function test_surveyor_cannot_use_admin_login_or_review_readings(): void
    {
        $surveyor = User::factory()->create([
            'email' => 'surveyor@example.test',
            'password' => 'secret-password',
            'role' => 'surveyor',
        ]);
        $vessel = $this->createVesselWithTable();
        $survey = SurveyRecord::create([
            'id' => 'survey-1',
            'vessel_id' => $vessel->id,
            'created_by' => $surveyor->id,
            'survey_date' => '2026-11-30',
        ]);
        $observation = DraftReadingObservation::create([
            'id' => 'observation-1',
            'survey_id' => $survey->id,
            'station' => 'FP',
            'captured_at' => now(),
            'suggested_reading_m' => 9.4,
            'confidence' => 96,
        ]);

        $this->postJson('/api/v1/admin/login', [
            'identifier' => 'surveyor@example.test',
            'password' => 'secret-password',
        ])->assertStatus(422);

        $token = $surveyor->createToken('test')->plainTextToken;
        $this->withToken($token)->postJson(
            "/api/v1/draft-reading-observations/{$observation->id}/review",
            ['station' => 'FP', 'action' => 'accepted', 'reviewed_reading_m' => 9.4],
        )->assertForbidden();
    }

    public function test_admin_review_materializes_a_reading_without_mutating_observation(): void
    {
        $admin = User::factory()->create([
            'email' => 'admin@example.test',
            'password' => 'secret-password',
            'role' => 'admin',
        ]);
        $surveyor = User::factory()->create(['email' => 'surveyor@example.test']);
        $vessel = $this->createVesselWithTable();
        $survey = SurveyRecord::create([
            'id' => 'survey-review',
            'vessel_id' => $vessel->id,
            'created_by' => $surveyor->id,
            'survey_date' => '2026-11-30',
        ]);
        $observation = DraftReadingObservation::create([
            'id' => 'observation-review',
            'survey_id' => $survey->id,
            'station' => 'FP',
            'captured_at' => now(),
            'raw_ocr_text' => '9.40',
            'suggested_reading_m' => 9.4,
            'confidence' => 96,
            'model_version' => 'test-model',
        ]);
        $token = $admin->createToken('test-admin', ['admin'])->plainTextToken;

        $response = $this->withToken($token)->postJson(
            "/api/v1/draft-reading-observations/{$observation->id}/review",
            [
                'id' => 'review-1',
                'station' => 'FP',
                'action' => 'corrected',
                'reviewed_reading_m' => 9.42,
                'correction_reason' => 'Waterline mark manually confirmed.',
            ],
        );

        $response->assertCreated();
        $this->assertDatabaseHas('draft_reading_observations', [
            'id' => $observation->id,
            'suggested_reading_m' => 9.4,
        ]);
        $this->assertDatabaseHas('draft_readings', [
            'survey_id' => $survey->id,
            'station' => 'FP',
            'reading_m' => 9.42,
            'is_manual_override' => 1,
        ]);
    }

    public function test_calculation_uses_vessel_hydrostatics_and_persists_versioned_results(): void
    {
        $surveyor = User::factory()->create();
        $vessel = $this->createVesselWithTable();
        $survey = SurveyRecord::create([
            'id' => 'survey-calc',
            'vessel_id' => $vessel->id,
            'created_by' => $surveyor->id,
            'survey_date' => '2026-11-30',
        ]);
        $token = $surveyor->createToken('test')->plainTextToken;

        $response = $this->withToken($token)->postJson(
            "/api/v1/surveys/{$survey->id}/calculate",
            [
                'readings' => [
                    'FP' => 9.40,
                    'FS' => 9.42,
                    'MP' => 9.48,
                    'MS' => 9.50,
                    'AP' => 9.55,
                    'AS' => 9.58,
                ],
                'density' => 1.0185,
                'deductables' => [100, 50, 25],
            ],
        );

        $response->assertOk()
            ->assertJsonPath('results.calculation_version', 'federal-dart-v2')
            ->assertJsonPath('results.mean_forward_m', 9.41)
            ->assertJsonPath('results.quarter_mean_draft_m', 9.497)
            ->assertJsonPath('results.hog_sag', '0.4 cm Sag')
            ->assertJsonPath('results.density_correction_mt', -447.261)
            ->assertJsonPath('results.final_displacement_mt', 70082.393)
            ->assertJsonPath('results.net_displacement_mt', 69907.393);
        $this->assertNotNull($survey->fresh()->calculation_results);
    }

    public function test_admin_can_crud_users_vessels_hydrostatics_and_surveys(): void
    {
        $admin = User::factory()->create(['role' => 'admin']);
        $token = $admin->createToken('admin-web', ['admin'])->plainTextToken;

        $createUser = $this->withToken($token)->postJson('/api/v1/admin/users', [
            'name' => 'Capt. Vikram',
            'username' => 'vikram',
            'email' => 'vikram@example.com',
            'password' => 'secret123',
            'role' => 'surveyor',
        ]);
        $createUser->assertCreated();
        $userId = $createUser->json('user.id');

        $this->withToken($token)->putJson("/api/v1/admin/users/{$userId}", [
            'is_active' => false,
        ])->assertOk()->assertJsonPath('user.is_active', false);

        $createVessel = $this->withToken($token)->postJson('/api/v1/vessels', [
            'name' => 'MV Arabian Sea',
            'imo_number' => '9911223',
            'lbp_m' => 210,
            'lbm_m' => 200,
        ]);
        $createVessel->assertCreated();
        $vesselId = $createVessel->json('vessel.id');

        $this->withToken($token)->postJson("/api/v1/vessels/{$vesselId}/hydrostatics", [
            'points' => [
                ['draft_m' => 5.0, 'displacement_mt' => 15000, 'tpc_mt_per_cm' => 30, 'lcf_m' => 1.0, 'mtc_mt_m' => 220],
                ['draft_m' => 10.0, 'displacement_mt' => 35000, 'tpc_mt_per_cm' => 40, 'lcf_m' => 1.5, 'mtc_mt_m' => 320],
            ],
        ])->assertOk()->assertJsonPath('vessel.hydrostatic_points_count', 2);

        $this->withToken($token)->deleteJson("/api/v1/vessels/{$vesselId}")->assertOk();
        $this->withToken($token)->deleteJson("/api/v1/admin/users/{$userId}")->assertOk();
    }

    private function createVesselWithTable(): Vessel
    {
        $vessel = Vessel::create([
            'id' => 'vessel-'.Str::lower(Str::random(8)),
            'name' => 'M.V. Federal Dart',
            'imo_number' => '9805245-'.Str::random(4),
            'lbp_m' => 200,
            'lbm_m' => 180,
            'lightship_mt' => 10_000,
            'forward_mark_distance_m' => 18,
            'mid_mark_distance_m' => 9,
            'aft_mark_distance_m' => -3.6,
        ]);

        foreach (range(8, 11) as $draft) {
            HydrostaticPoint::create([
                'id' => $vessel->id.':'.$draft,
                'vessel_id' => $vessel->id,
                'draft_m' => $draft,
                'displacement_mt' => 70_000 + (($draft - 9) * 1_000),
                'tpc_mt_per_cm' => 20 + ($draft * 0.5),
                'lcf_m' => 10 + $draft,
                'mtc_mt_m' => 100 + ($draft * 2),
            ]);
        }

        return $vessel;
    }
}
