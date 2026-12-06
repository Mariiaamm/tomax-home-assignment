# Bulk User Import

A small service that lets a tenant admin create many users at once by uploading a CSV file. Each new user gets a welcome email. The service is multi-tenant: every user belongs to one tenant (company).

## Requirements

- Node.js 22.13 or later (uses the built-in `node:sqlite` module)
- Python 3 (only for the database migration script)

## Run it

```bash
npm install
python db/migrate.py          # create db/qa_import.db with sample data
npm start                     # http://localhost:3000
```

On Windows, if `python` isn't found, use `py`.

### Start over with clean data

```bash
npm run db:reset
```

This drops every table and re-applies the migrations, so the database is back to the sample data and IDs start again from the seed values. You don't need to stop the server or the `sqlite-web` container first. It also creates the database if it doesn't exist, so it can replace `python db/migrate.py`. It respects `DB_PATH`, which is useful for a separate test database.

Settings (environment variables): `PORT` (default `3000`), `DB_PATH` (default `db/qa_import.db`).

Optional: `docker compose -f db/docker-compose.yml up -d` starts a SQLite browser on http://localhost:8085 and a MySQL copy of the schema on port 3307. See the comments in that file.

## Authentication

There is no login. Every `/api` request must send an `X-User-Id` header with the ID of an existing user. The service uses that user's tenant and role.

Sample data:

| User ID | Email | Tenant | Role |
| --- | --- | --- | --- |
| 1 | admin@acme.test | Acme (1) | admin |
| 2 | dana.levi@acme.test | Acme (1) | user |
| 6 | admin@globex.test | Globex (2) | admin |
| 8 | maya.katz@globex.test | Globex (2) | user |

Tenant 3 (Initech) has no users.

## CSV format

```csv
email,first_name,last_name,role
rina.golan@acme.test,Rina,Golan,user
```

- `email` is required. The other columns are optional.
- `role` is `admin` or `user`. Empty means `user`.
- Users are created in the uploading admin's tenant.
- A row is **skipped** if a user with that email already exists. A row **fails** if the email is missing or invalid, or the role is unknown. Other rows in the file are still imported.

Sample files in `samples/`:

- `users_sample.csv`: two valid rows.
- `users_mixed.csv`: a realistic mix of valid rows, optional fields left empty, a quoted value with a comma, and rows that should be skipped or fail.

## API

| Method | Path | Description |
| --- | --- | --- |
| GET | `/api/health` | Health check (no header needed) |
| GET | `/api/me` | The current user |
| GET | `/api/users` | Users in the current user's tenant. Optional `?search=` filters by email, first name or last name |
| PATCH | `/api/users/:id` | Change a user's role (admins only, users in their own tenant). JSON body `{ "role": "admin" \| "user" }` |
| POST | `/api/imports` | Upload a CSV (admins only). `multipart/form-data`, field `file` |
| GET | `/api/imports` | Import jobs for the current tenant |
| GET | `/api/imports/:id` | One import job with its summary and rows |

Example:

```bash
curl -H "X-User-Id: 1" -F "file=@samples/users_sample.csv" http://localhost:3000/api/imports
```

Response (`201`):

```json
{
  "jobId": 6,
  "status": "completed",
  "summary": { "total": 2, "created": 2, "skipped": 0, "failed": 0 },
  "rows": [
    { "rowNum": 1, "email": "rina.golan@acme.test", "status": "created", "error": null },
    { "rowNum": 2, "email": "tom.adler@acme.test", "status": "created", "error": null }
  ]
}
```

Errors return a JSON body `{ "error": "..." }` with status `400` (bad file), `401` (missing or unknown user), `403` (not an admin) or `404` (not found).

## Web UI

Open http://localhost:3000. Enter a user ID, choose a CSV file and click **Upload**. The page shows the summary and each row's result, and can list the users in your tenant.

## Database

Tables: `tenants`, `users`, `import_jobs`, `import_rows`, `welcome_emails`. The fake mailer writes to `welcome_emails` instead of sending email. The schema is in `db/migrations/`.
