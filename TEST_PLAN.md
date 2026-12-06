# Test Plan — Bulk User Import Service

## 1. Scope

### In Scope

- API authentication and role-based authorization.
- Multi-tenant data isolation and access control.
- CSV upload, parsing, and input validation.
- User creation, duplicate handling, and role assignment.
- Partial import behavior and row-level results.
- Import job history and summary accuracy.
- Welcome email record generation.
- Database consistency and transaction handling.
- API error handling and input security.

### Out of Scope

- Actual email delivery (a fake mailer is used).
- External integrations.
- Full performance and load testing.
- Extensive UI testing.

## 2. Main Risks

1. Priority: **Critical**; Risk: Unauthorized role changes or privilege escalation; Impact: Unauthorized administrative access
2. Priority: **Critical**; Risk: Cross-tenant data exposure or modification; Impact: Security and data isolation breach
3. Priority: **High**; Risk: SQL injection through API input; Impact: Unauthorized data access or modification
4. Priority: **High**; Risk: Incorrect CSV parsing or validation; Impact:  Invalid or corrupted user records
5. Priority: **High**; Risk: Incorrect duplicate handling; Impact: Data integrity issues or skipped valid users
6. Priority: **High**; Risk: Incorrect partial import handling; Impact: Valid records may be lost
7. Priority: **High**; Risk: Inconsistent database state after failed imports; Impact: Data integrity issues
8. Priority: Medium; Risk: Incorrect import summary counts; Impact: Misleading import results
9. Priority: Medium; Risk: Missing welcome email records; Impact: Onboarding failures

## 3. Automation Strategy

**Approach:** API-level integration testing using Python and pytest, with direct database validation where appropriate.

**Automated coverage prioritization:**

### Authentication and Authorization
- Missing, invalid, and unknown `X-User-Id` values.
- Access restrictions for non-admin users.
- Attempts by regular users to modify their own role.
- Attempts by admins to modify users belonging to another tenant.
- Authorization behavior across all protected endpoints.

### Multi-Tenancy and Data Isolation
- Users can access only data belonging to their tenant.
- Import jobs and import details are tenant-scoped.
- User creation assigns the uploader's tenant.
- Duplicate email behavior across different tenants.
- Search input cannot bypass tenant restrictions or manipulate SQL queries.

### CSV Validation and Parsing
- Missing or invalid email addresses.
- Unsupported roles and default role assignment.
- Empty optional fields.
- Missing or malformed CSV headers.
- Quoted values, commas, special characters, and UTF-8 BOM.
- Empty files and malformed CSV content.
- Duplicate records within the same file.

### Import Processing and Data Integrity
- Successful user creation.
- Existing email handling and duplicate detection.
- Row-level success, skipped, and failed results.
- Processing continues after individual row failures.
- Accurate created, skipped, and failed summary counts.
- Correct import job status and row numbering.
- Database consistency after unexpected failures and transaction rollback (DB trigger is required).
- Welcome email records are created only for successfully imported users.

### API and Database Behavior
- Expected HTTP status codes and error responses.
- Import history and row-level details.
- Role and tenant consistency in database records.
- Referential integrity and foreign key behavior.

## 4. Test Prioritization

Testing will follow a risk-based approach:

1. **Critical:** Authorization, privilege escalation, and tenant isolation.
2. **High:** CSV validation, user creation, duplicate handling, and transaction integrity.
3. **Medium:** Import summaries, history, welcome email records, and API error handling.
4. **Low:** Optional UI behavior and broader performance testing.
