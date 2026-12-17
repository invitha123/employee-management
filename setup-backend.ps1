# Creates a fresh Laravel app in ./backend and applies the Employee code on top.
# Requires: PHP 8.2+ (with sqlite extension) and Composer.
$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot

if (-not (Test-Path backend)) {
    composer create-project laravel/laravel backend
}

Push-Location backend
php artisan install:api --no-interaction     # enables routes/api.php
Pop-Location

# Overlay our files onto the Laravel project
Copy-Item -Recurse -Force backend-overlay\* backend\

Push-Location backend
php artisan migrate:fresh --seed --force
php artisan test
Write-Host "`nDone. Start the API with:  cd backend; php artisan serve --host=0.0.0.0"
Pop-Location
