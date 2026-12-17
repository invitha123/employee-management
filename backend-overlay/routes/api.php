<?php

use App\Http\Controllers\EmployeeController;
use Illuminate\Support\Facades\Route;

// GET/POST /api/employees, GET/PUT/PATCH/DELETE /api/employees/{employee}
Route::apiResource('employees', EmployeeController::class);
