# Specification: Employee Management App

## 1. Goal
Show all employees. Employees who are **active** AND have completed **more than 5 years** with the organization are **highlighted green**. Users can also add, edit, delete, search and filter employees.

## 2. Stack
| Layer | Choice |
|---|---|
| Backend | PHP 8.2+ / Laravel 11+ REST API (FormRequest validation, API Resources) |
| Database | SQLite (zero setup; swap via `.env`) |
| Frontend | Flutter / Material 3 (Android, iOS, Web, Desktop), light + dark theme |

## 3. Data model — `employees`
| Column | Type | Notes |
|---|---|---|
| id | bigint PK | |
| name | string(100) | required |
| email | string(150) | required, valid, unique |
| department | string(80) | required |
| designation | string(80) | required |
| joining_date | date | required, `Y-m-d`, not in the future |
| is_active | boolean | default true |
| created_at / updated_at | timestamps | |

## 4. Business rule (single source of truth: backend)
```
highlight = is_active == true AND joining_date < (today - 5 years)
```
- **Decision:** "more than 5 years" is strict. Joined exactly 5 years ago today → not highlighted; 5 years and 1 day ago → highlighted.
- Inactive employees are never highlighted, regardless of tenure.
- The API returns `highlight` (bool), `years_of_service` (whole years) and `tenure` (readable label such as `5 yrs 1 day`), so the client contains no business logic.

## 5. API
| Method | Path | Result |
|---|---|---|
| GET | `/api/employees` | `200` `{data:[Employee]}` ordered by name |
| GET | `/api/employees/{id}` | `200` `{data:Employee}` / `404` |
| POST | `/api/employees` | `201` `{data:Employee}` / `422` validation errors |
| PUT/PATCH | `/api/employees/{id}` | `200` `{data:Employee}` / `422` / `404` |
| DELETE | `/api/employees/{id}` | `204` / `404` |

Employee JSON:
```json
{ "id": 1, "name": "Asha Rao", "email": "asha.rao@example.com",
  "department": "Engineering", "designation": "Senior Engineer",
  "joining_date": "2018-12-17", "is_active": true,
  "years_of_service": 8, "tenure": "8 yrs", "highlight": true }
```
Validation errors follow Laravel's format: `{"message": "...", "errors": {"email": ["..."]}}`.
On update, an employee may keep their own email (uniqueness ignores the record itself).

## 6. Flutter UI
- **Dashboard:** stat tiles (Total / Active / 5+ yrs green), search box (name, email, department, designation), filter chips (All / Active / Inactive / 5+ years).
- **Employee card:** avatar initials, name, designation · department, email, joining date + tenure, Active/Inactive pill. Highlighted cards have a green background, green border, green avatar and a "5+ years" badge.
- **Add / Edit form:** validated fields, date picker (no future dates), active switch; server-side field errors (e.g. duplicate email) shown under the field.
- **Delete:** confirmation dialog, then removal and snackbar.
- States: loading, error + Retry, empty, no-search-results, pull-to-refresh. Responsive (content max-width 820). Follows OS light/dark mode.
- API base URL configurable: `--dart-define=API_BASE_URL=http://host:8000` (defaults: `10.0.2.2:8000` on Android emulator, `localhost:8000` elsewhere).

## 7. Acceptance criteria
1. Seeded data contains: active >5y (green), exactly 5y (not green), 5y+1d (green), inactive >5y (not green), recent joiners (not green).
2. Backend feature tests cover the rule boundaries, CRUD, validation errors, unique email.
3. Flutter tests cover JSON parsing, green highlight, stats, search/filter, error/empty states, delete confirmation, add-form validation and create.

## 8. Out of scope
Authentication/authorization, pagination, file uploads.
