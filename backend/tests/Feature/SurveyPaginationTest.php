<?php

namespace Tests\Feature;

use App\Models\SurveyRecord;
use App\Models\User;
use App\Models\Vessel;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class SurveyPaginationTest extends TestCase
{
    use RefreshDatabase;

    public function test_recent_surveys_page_by_creation_time_and_remain_scoped_to_the_user(): void
    {
        $user = User::factory()->create(['role' => 'user']);
        $other = User::factory()->create(['role' => 'user']);
        $vessel = Vessel::create(['id' => 'qa-pagination-vessel', 'name' => 'QA vessel', 'lbp_m' => 100, 'lbm_m' => 98]);
        for ($index = 1; $index <= 21; $index++) {
            $survey = SurveyRecord::create(['id' => sprintf('qa-%02d', $index), 'vessel_id' => $vessel->id,
                'created_by' => $user->id, 'survey_date' => $index === 21 ? '2026-01-01' : '2026-12-20', 'status' => 'draft']);
            $survey->forceFill(['created_at' => now()->startOfDay()->addMinutes($index)])->save();
        }
        SurveyRecord::create(['id' => 'other-private', 'vessel_id' => $vessel->id,
            'created_by' => $other->id, 'survey_date' => '2026-12-20', 'status' => 'draft']);
        $this->withToken($user->createToken('pagination')->plainTextToken);
        $first = $this->getJson('/api/v1/surveys?per_page=10&page=1&order_by=created_at&sort=desc')->assertOk()
            ->assertJsonCount(10, 'data')->assertJsonPath('total', 21)->assertJsonPath('last_page', 3)
            ->assertJsonPath('data.0.id', 'qa-21')->assertJsonPath('data.9.id', 'qa-12');
        $second = $this->getJson('/api/v1/surveys?per_page=10&page=2&order_by=created_at&sort=desc')->assertOk()
            ->assertJsonCount(10, 'data')->assertJsonPath('from', 11)->assertJsonPath('to', 20)
            ->assertJsonPath('data.0.id', 'qa-11')->assertJsonPath('data.9.id', 'qa-02');
        $this->assertEmpty(array_intersect(array_column($first->json('data'), 'id'), array_column($second->json('data'), 'id')));
        $this->getJson('/api/v1/surveys?per_page=10&page=3&order_by=created_at&sort=desc')->assertOk()
            ->assertJsonCount(1, 'data')->assertJsonPath('data.0.id', 'qa-01');
        // Existing clients retain survey-date sorting unless they request creation order.
        $this->getJson('/api/v1/surveys?per_page=10&sort=desc')->assertOk()->assertJsonPath('data.0.id', 'qa-20');
    }

    public function test_unknown_sort_columns_are_rejected(): void
    {
        $user = User::factory()->create(['role' => 'user']);
        $this->withToken($user->createToken('pagination')->plainTextToken)
            ->getJson('/api/v1/surveys?order_by=password')->assertUnprocessable();
    }
}
