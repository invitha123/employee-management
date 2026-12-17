# AI-Native Development Workflow

Tool used: **Claude Code** (AI coding agent). Approach: **specification-driven** — the spec came first and every layer was built and tested against it.

## Process
| Step | What I asked the AI | What I checked / decided myself |
|---|---|---|
| 1. Spec | Turn the assignment into `SPEC.md`: data model, business rule, API contract, UI states, acceptance criteria | Chose SQLite for zero-setup; decided "more than 5 years" is **strict** (`joining_date < today − 5 years`) and documented it |
| 2. Backend | Laravel migration, model, controller, route, seeder, feature tests | Put the rule in the backend (`Employee::isHighlighted()`) so the Flutter client has no business logic; seeded boundary cases (exactly 5y, 5y+1d, inactive, new joiner) |
| 3. Flutter MVP | Model, HTTP service, list screen with green highlight | Used an `EmployeeRepository` interface so UI tests need no server |
| 4. Extension | CRUD, validation, search/filter, stats, dark mode | Shared `EmployeeRequest` for create + update (unique email ignores the record itself); server validation errors shown under the form field |
| 5. Verification | Run PHP and Flutter tests, run the app, click through a manual checklist | Tested every checklist item by hand in Chrome |

## Where AI got it wrong (caught by tests/review)
- `setState(() => _future = next)` returned a Future, which Flutter forbids. A widget test (retry after error) failed and exposed it; fixed with a block body.
- The first seed/README made Priya (exactly 5 yrs) and Vikram (5 yrs + 1 day) both display "5 yrs" while only one was green. I had the backend add a precise `tenure` label ("5 yrs 1 day") so the rule is visible.
- A test finder used the wrong generic type for the popup menu; switched to a tooltip finder.

## Understanding the code (key points)
- **Data flow:** Flutter → HTTP `GET/POST/PUT/DELETE /api/employees` → `EmployeeController` → `Employee` model → SQLite.
- **Highlight rule:** `Employee::isHighlighted()` = `is_active && joining_date < today − 5 years`. Change the threshold in that one method (plus seeder/tests).
- **Validation:** `EmployeeRequest` returns 422 with `errors{field:[msg]}`; `ApiException.fieldErrors` carries these to the form.
- **Testability:** UI depends on `EmployeeRepository`, not on `http`, so tests inject a `FakeRepo`.

## Out of scope (deliberately)
Authentication, pagination, audit log. These would be next steps.
