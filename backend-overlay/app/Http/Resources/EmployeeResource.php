<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/** @mixin \App\Models\Employee */
class EmployeeResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'name' => $this->name,
            'email' => $this->email,
            'department' => $this->department,
            'designation' => $this->designation,
            'joining_date' => $this->joining_date->toDateString(),
            'is_active' => $this->is_active,
            'years_of_service' => $this->yearsOfService(),
            'tenure' => $this->tenureLabel(),
            'highlight' => $this->isHighlighted(),
        ];
    }
}
