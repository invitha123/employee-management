<?php

namespace Database\Seeders;

use App\Models\Employee;
use Illuminate\Database\Seeder;

class DatabaseSeeder extends Seeder
{
    public function run(): void
    {
        $t = now()->startOfDay();

        $rows = [
            // name, department, designation, joined, active
            ['Asha Rao',        'Engineering', 'Senior Engineer',   $t->copy()->subYears(8),               true],  // green
            ['Ravi Kumar',      'Finance',     'Accounts Manager',  $t->copy()->subYears(6)->subDays(10),  true],  // green
            ['Vikram Singh',    'Operations',  'Ops Manager',       $t->copy()->subYears(5)->subDay(),     true],  // green (edge: 5y 1d)
            ['Lakshmi Menon',   'HR',          'HR Director',       $t->copy()->subYears(11),              true],  // green
            ['Dev Malhotra',    'Engineering', 'Tech Lead',         $t->copy()->subYears(7)->subMonths(3), true],  // green
            ['Priya Nair',      'Engineering', 'QA Engineer',       $t->copy()->subYears(5),               true],  // not green (exactly 5y)
            ['Meena Iyer',      'HR',          'HR Executive',      $t->copy()->subYears(2),               true],
            ['Sneha Patel',     'Design',      'UI Designer',       $t->copy()->subMonths(4),              true],
            ['Arjun Reddy',     'Sales',       'Account Executive', $t->copy()->subYears(3)->subMonths(6), true],
            ['Nisha Gupta',     'Finance',     'Analyst',           $t->copy()->subYears(1)->subDays(20),  true],
            ['Karan Shah',      'Sales',       'Sales Lead',        $t->copy()->subYears(9),               false], // not green (inactive)
            ['Farah Khan',      'Design',      'Design Manager',    $t->copy()->subYears(6),               false], // not green (inactive)
        ];

        foreach ($rows as [$name, $dept, $role, $joined, $active]) {
            Employee::create([
                'name' => $name,
                'email' => strtolower(str_replace(' ', '.', $name)).'@example.com',
                'department' => $dept,
                'designation' => $role,
                'joining_date' => $joined->toDateString(),
                'is_active' => $active,
            ]);
        }
    }
}
