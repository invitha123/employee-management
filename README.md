# Employee Management (Laravel + Flutter)

Lists all employees and **highlights in green the active employees with more than 5 years of service**.
Also supports adding, editing, deleting, searching and filtering. See [SPEC.md](SPEC.md) — the specification this was built from.

```
employee-management/
├── SPEC.md                specification (written first, drove the code)
├── backend-overlay/       Laravel code: migration, model, request, resource, controller, routes, seeder, tests
├── setup-backend.ps1/.sh  creates a fresh Laravel app in ./backend and applies the overlay
└── app/                   Flutter app
```

## Prerequisites
PHP 8.2+ (with `pdo_sqlite`, `sqlite3`, `mbstring`, `openssl`, `fileinfo`, `zip`), Composer, Flutter SDK.

## 1. Run the backend
```powershell
# Windows
.\setup-backend.ps1
cd backend
php artisan serve --host=0.0.0.0
```
```bash
# macOS / Linux
./setup-backend.sh
cd backend && php artisan serve --host=0.0.0.0
```
The script installs Laravel, enables API routes, copies the overlay, migrates + seeds SQLite and runs the tests.
Check: <http://localhost:8000/api/employees>

## 2. Run the Flutter app
```bash
cd app
flutter pub get
flutter run -d chrome                       # web / desktop: API at http://localhost:8000
flutter run                                 # Android emulator: API at http://10.0.2.2:8000
flutter run --dart-define=API_BASE_URL=http://<LAN-IP>:8000   # physical device
```

## 3. Tests
```bash
cd backend && php artisan test     # rule boundaries, CRUD, validation, unique email
cd app && flutter test             # parsing, highlight, stats, search/filter, delete, add form
```

## API
`GET/POST /api/employees` · `GET/PUT/DELETE /api/employees/{id}` — see SPEC.md §5.

## Design notes
- **Rule lives in the backend** (`Employee::isHighlighted()`); the API returns `highlight` so the Flutter client stays dumb and the rule can change in one place.
- "More than 5 years" is strict: `joining_date < today − 5 years`. Exactly 5 years is not highlighted; the card shows the precise tenure (e.g. `5 yrs 1 day`) so this is visible.
- Validation lives in one `EmployeeRequest` shared by create and update; the Flutter form shows server errors (e.g. duplicate email) under the field.
- Flutter depends on an `EmployeeRepository` interface, so UI tests use a fake and need no server.

## AI usage
Built with Claude Code using a spec-first flow: SPEC.md → Laravel API + tests → Flutter UI + tests.
Tests caught real bugs in AI-written code (e.g. `setState` returning a Future), which were fixed before submission.
