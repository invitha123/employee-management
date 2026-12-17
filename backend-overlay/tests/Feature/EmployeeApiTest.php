<?php

namespace Tests\Feature;

use App\Models\Employee;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class EmployeeApiTest extends TestCase
{
    use RefreshDatabase;

    private function make(string $name, $joined, bool $active = true): Employee
    {
        return Employee::create([
            'name' => $name,
            'email' => strtolower($name).'@example.com',
            'department' => 'Eng',
            'designation' => 'Dev',
            'joining_date' => $joined->toDateString(),
            'is_active' => $active,
        ]);
    }

    private function highlightFor(string $name): bool
    {
        $rows = $this->getJson('/api/employees')->assertOk()->json('data');

        return collect($rows)->firstWhere('name', $name)['highlight'];
    }

    private function payload(array $override = []): array
    {
        return array_merge([
            'name' => 'New Person',
            'email' => 'new@example.com',
            'department' => 'Eng',
            'designation' => 'Dev',
            'joining_date' => now()->subYear()->toDateString(),
            'is_active' => true,
        ], $override);
    }

    // ---- Listing & highlight rule -------------------------------------

    public function test_lists_all_employees(): void
    {
        $this->make('A', now()->subYears(1));
        $this->make('B', now()->subYears(7), false);

        $this->getJson('/api/employees')->assertOk()->assertJsonCount(2, 'data');
    }

    public function test_active_over_five_years_is_highlighted(): void
    {
        $this->make('Old', now()->subYears(6));
        $this->assertTrue($this->highlightFor('Old'));
    }

    public function test_just_over_five_years_is_highlighted(): void
    {
        $this->make('Edge', now()->startOfDay()->subYears(5)->subDay());
        $this->assertTrue($this->highlightFor('Edge'));
    }

    public function test_exactly_five_years_is_not_highlighted(): void
    {
        $this->make('Exact', now()->startOfDay()->subYears(5));
        $this->assertFalse($this->highlightFor('Exact'));
    }

    public function test_inactive_long_serving_is_not_highlighted(): void
    {
        $this->make('Gone', now()->subYears(10), false);
        $this->assertFalse($this->highlightFor('Gone'));
    }

    public function test_recent_joiner_is_not_highlighted(): void
    {
        $this->make('New', now()->subMonths(3));
        $this->assertFalse($this->highlightFor('New'));
    }

    public function test_tenure_label_is_readable(): void
    {
        $this->make('Edge', now()->startOfDay()->subYears(5)->subDay());
        $row = $this->getJson('/api/employees')->json('data.0');
        $this->assertSame('5 yrs 1 day', $row['tenure']);
        $this->assertSame(5, $row['years_of_service']);
    }

    // ---- Create / update / delete -------------------------------------

    public function test_can_create_employee(): void
    {
        $this->postJson('/api/employees', $this->payload())
            ->assertCreated()
            ->assertJsonPath('data.name', 'New Person')
            ->assertJsonPath('data.highlight', false);

        $this->assertDatabaseHas('employees', ['email' => 'new@example.com']);
    }

    public function test_create_validates_input(): void
    {
        $this->postJson('/api/employees', $this->payload([
            'name' => '',
            'email' => 'not-an-email',
            'joining_date' => now()->addDay()->toDateString(), // future
        ]))->assertStatus(422)->assertJsonValidationErrors(['name', 'email', 'joining_date']);
    }

    public function test_email_must_be_unique(): void
    {
        $this->make('Dup', now()->subYear());
        $this->postJson('/api/employees', $this->payload(['email' => 'dup@example.com']))
            ->assertStatus(422)->assertJsonValidationErrors(['email']);
    }

    public function test_can_update_employee_and_keep_own_email(): void
    {
        $e = $this->make('Sam', now()->subYears(2));

        $this->putJson("/api/employees/{$e->id}", $this->payload([
            'email' => 'sam@example.com', // unchanged email must not trip uniqueness
            'name' => 'Sam Updated',
            'joining_date' => now()->subYears(8)->toDateString(),
        ]))->assertOk()
            ->assertJsonPath('data.name', 'Sam Updated')
            ->assertJsonPath('data.highlight', true);
    }

    public function test_deactivating_removes_highlight(): void
    {
        $e = $this->make('Vet', now()->subYears(9));
        $this->assertTrue($this->highlightFor('Vet'));

        $this->putJson("/api/employees/{$e->id}", $this->payload([
            'name' => 'Vet', 'email' => 'vet@example.com',
            'joining_date' => now()->subYears(9)->toDateString(),
            'is_active' => false,
        ]))->assertOk();

        $this->assertFalse($this->highlightFor('Vet'));
    }

    public function test_can_delete_employee(): void
    {
        $e = $this->make('Bye', now()->subYear());

        $this->deleteJson("/api/employees/{$e->id}")->assertNoContent();
        $this->assertDatabaseMissing('employees', ['id' => $e->id]);
        $this->getJson("/api/employees/{$e->id}")->assertNotFound();
    }
}
