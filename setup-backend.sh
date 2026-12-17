#!/usr/bin/env bash
# Creates a fresh Laravel app in ./backend and applies the Employee code on top.
# Requires: PHP 8.2+ (with sqlite extension) and Composer.
set -euo pipefail
cd "$(dirname "$0")"

[ -d backend ] || composer create-project laravel/laravel backend

(cd backend && php artisan install:api --no-interaction)
cp -R backend-overlay/. backend/
(cd backend && php artisan migrate:fresh --seed --force && php artisan test)

echo
echo "Done. Start the API with:  cd backend && php artisan serve --host=0.0.0.0"
