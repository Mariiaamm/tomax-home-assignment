### 1. Import incorrectly skips a user whose email belongs to another tenant — P2 (needs confirmation)

**Source:** In `src/importService.js`, the import process checks whether an email already exists without checking its `tenant_id`. The database schema (`001_create_schema.sql`) contains a non-unique index on `(tenant_id, email)`.

**Steps to reproduce:**
1. Use a disposable database with the seed data.
2. Log in as an Acme admin (`X-User-Id: 1`).
3. Upload a CSV containing one user: `noa.shapiro@partner.test`.
4. This email already exists in the database, but belongs to a Globex user.
5. Check the import response and verify whether the user was created under Acme.

**Expected result:**

If email addresses are expected to be unique only within each tenant, the import should allow Acme to create a user with this email. Users belonging to other tenants should not affect Acme's import process.

The repository documentation confirms that users belong to individual tenants, but does not explicitly define whether email uniqueness is global or tenant-specific. This expectation should be confirmed with the product owner.

**Actual result:**

The import process finds the existing Globex user and marks the Acme row as `skipped`, even though no user with this email exists in Acme.

**Impact:**

An admin may be unable to import a valid user simply because the same email address is already used by another tenant. This means that one tenant's data can unexpectedly affect another tenant's import process.

**Database verification:**

I ran the following read-only query to confirm that the email exists only in tenant 2 (Globex):

```sql
SELECT u.id, u.tenant_id, t.name, u.email
FROM users u
JOIN tenants t ON t.id = u.tenant_id
WHERE u.email = 'noa.shapiro@partner.test'
ORDER BY u.tenant_id;
```

After reproducing the issue, run this query to check whether the user was created under Acme (tenant 1):

```sql
SELECT id, tenant_id, email
FROM users
WHERE tenant_id = 1
  AND email = 'noa.shapiro@partner.test';
```

### 2. Import summary incorrectly counts skipped rows as created — P2

**Source:** In `src/importService.js`, the import summary counts every row that was not marked as `failed` as `created`. This means that rows with a `skipped` status are also included in the created count.

**Steps to reproduce:**
1. Use a disposable database.
2. Prepare a CSV file containing two users:
   - One email address that does not exist in the tenant yet.
   - One email address that already belongs to a user in the same tenant.
3. Upload the CSV and wait for the import to finish.
4. Check the API response and compare the summary counters with the individual row statuses.

**Expected result:**

The `summary.created` value should include only rows that were successfully created.

In this example, the summary should report:
- `created: 1`
- `skipped: 1`
- `failed: 0`

**Actual result:**

The skipped row is also included in the `created` count. As a result, the API reports 2 created users, even though only 1 user was actually created.

**Impact:**

The import summary provides incorrect information about the import results. Admins and systems relying on these counters may believe that more users were created than actually exist.

**Database verification:**

Use the `jobId` returned in the API response to check how the imported rows were actually processed:

```sql
SELECT
  COUNT(*) AS total,
  SUM(CASE WHEN status = 'created' THEN 1 ELSE 0 END) AS created_rows,
  SUM(CASE WHEN status = 'skipped' THEN 1 ELSE 0 END) AS skipped_rows,
  SUM(CASE WHEN status = 'failed' THEN 1 ELSE 0 END) AS failed_rows
FROM import_rows
WHERE job_id = :job_id;
```

Compare `created_rows` with `summary.created` from the API response.

Both values should match.

### 3. Regular users can change their own role to admin — P1

**Source:** In `src/app.js`, the PATCH endpoint allows users to update their own records without restricting changes to the `role` field. This allows a regular user to change their role to `admin`.

**Steps to reproduce:**
1. Use a disposable database with the seed data.
2. Authenticate as a regular user with ID `2`.
3. Send the following request:

   **Endpoint:** `PATCH /api/users/2`

   **Headers:**
   - `X-User-Id: 2`
   - `Content-Type: application/json`

   **Request body:**

   ```json
   {
     "role": "admin"
   }
   ```

4. Check the API response to see whether the role update was successful.
5. Try accessing the admin-only endpoint by sending `POST /api/imports` as user `2`.

**Expected result:**

A regular user should not be allowed to change their own role or grant themselves administrative privileges.

Changes to the `role` field should only be allowed for authorized admins, as described in the API documentation.

**Actual result:**

The PATCH request succeeds and changes user 2's role to `admin`.

After the role change, the same user can successfully pass the admin permission check when accessing `POST /api/imports`.

**Impact:**

Any authenticated regular user can promote themselves to admin without authorization. This creates a serious access control vulnerability and allows users to perform administrative operations that should be restricted to authorized admins.

**Database verification:**

Run the following read-only query after reproducing the issue to confirm whether the user's role was changed:

```sql
SELECT id, tenant_id, email, role
FROM users
WHERE id = 2;
```

The user's role should remain unchanged after an unauthorized PATCH request.

### 4. Admins can change user roles across tenants — P1

**Source:** In `src/app.js`, the PATCH endpoint looks up the target user by ID without checking whether the user belongs to the same tenant as the requesting admin. Although the target user's `tenant_id` is retrieved, it is not included in the authorization check.

**Steps to reproduce:**
1. Use a disposable database with the seed data.
2. Authenticate as an Acme admin (`X-User-Id: 1`).
3. Send the following request:

   **Endpoint:** `PATCH /api/users/8`

   **Headers:**
   - `X-User-Id: 1`
   - `Content-Type: application/json`

   **Request body:**

   ```json
   {
     "role": "admin"
   }
   ```

4. Check the API response.
5. Verify whether the Globex user's role was changed.

**Expected result:**

An admin should only be allowed to manage users within their own tenant.

An Acme admin should not be able to view or modify user roles belonging to Globex or any other tenant.

**Actual result:**

The request succeeds, allowing an Acme admin to change the role of a Globex user.

**Impact:**

An admin can modify users belonging to other tenants without authorization, including granting them administrative privileges. This breaks tenant isolation and creates a serious access control vulnerability.

**Database verification:**

Run the following read-only query after reproducing the issue to check whether the Globex user's role was changed:

```sql
SELECT id, tenant_id, email, role
FROM users
WHERE id = 8;
```

The user's role should remain unchanged after an unauthorized cross-tenant request.


### 5. User search uses raw input in SQL queries — P1

**Source:** In `src/app.js`, the search value provided by the user is inserted directly into the SQL query instead of being passed as a separate parameter.

**Steps to reproduce:**

1. Use an isolated test environment.
2. Send a `GET /api/users?search=...` request with search input containing SQL syntax.
3. Check whether the application treats the input as regular search text.
4. Verify that the results are still limited to the requesting user's tenant.

**Expected result:**

The application should treat search input as regular text, not as part of an SQL command. Search results should only include users from the requesting user's tenant.

**Actual result:**

The application builds the SQL query by inserting the user's input directly into it. This creates a potential SQL injection vulnerability.

**Impact:**

A malicious user may be able to manipulate the search query, potentially access data outside their tenant, or cause database errors. The unsafe SQL construction was confirmed in the source code, but no injection attempt was executed.


### 6. Invalid JSON request returns HTTP 500 instead of 400 — P2

**Source:** In `src/app.js`, the PATCH endpoint parses the incoming JSON body. However, the global error handler returns `500 Internal Server Error` for all errors, including invalid JSON.

**Steps to reproduce:**

1. Authenticate as a user.
2. Send a `PATCH /api/users/2` request.
3. Set the header `Content-Type: application/json`.
4. Send an incorrectly formatted JSON body.
5. Check the API response.

**Expected result:**

The API should recognize that the request contains invalid JSON and return `400 Bad Request`, indicating that the problem is with the client's input.

**Actual result:**

The API returns `500 Internal Server Error`, treating an invalid request as a server-side failure.

**Impact:**

This makes it harder for clients to understand and handle errors correctly. It can also create misleading server-error logs and complicate monitoring.
