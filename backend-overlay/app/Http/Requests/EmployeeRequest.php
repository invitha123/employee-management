<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

/** Validation shared by create (POST) and update (PUT/PATCH). */
class EmployeeRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true; // auth is out of scope for this exercise
    }

    public function rules(): array
    {
        $employee = $this->route('employee'); // null on create

        return [
            'name' => ['required', 'string', 'max:100'],
            'email' => ['required', 'email', 'max:150', Rule::unique('employees', 'email')->ignore($employee)],
            'department' => ['required', 'string', 'max:80'],
            'designation' => ['required', 'string', 'max:80'],
            'joining_date' => ['required', 'date_format:Y-m-d', 'before_or_equal:today'],
            'is_active' => ['required', 'boolean'],
        ];
    }
}
