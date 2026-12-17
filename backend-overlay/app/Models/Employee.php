<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Employee extends Model
{
    use HasFactory;

    protected $fillable = [
        'name', 'email', 'department', 'designation', 'joining_date', 'is_active',
    ];

    protected $casts = [
        'joining_date' => 'date',
        'is_active' => 'boolean',
    ];

    /** Whole completed years of service. */
    public function yearsOfService(): int
    {
        return $this->joining_date->startOfDay()->diff(now()->startOfDay())->y;
    }

    /** Human readable tenure, e.g. "5 yrs 1 day", "3 mo 12 days". */
    public function tenureLabel(): string
    {
        $d = $this->joining_date->startOfDay()->diff(now()->startOfDay());
        $parts = [];
        if ($d->y) {
            $parts[] = $d->y.($d->y === 1 ? ' yr' : ' yrs');
        }
        if ($d->m) {
            $parts[] = $d->m.' mo';
        }
        if ($d->d) {
            $parts[] = $d->d.($d->d === 1 ? ' day' : ' days');
        }

        return $parts ? implode(' ', array_slice($parts, 0, 3)) : 'Joined today';
    }

    /**
     * Business rule: active AND tenure strictly more than 5 years,
     * i.e. joined before (today - 5 years).
     */
    public function isHighlighted(): bool
    {
        return $this->is_active
            && $this->joining_date->startOfDay()->lt(now()->startOfDay()->subYears(5));
    }
}
