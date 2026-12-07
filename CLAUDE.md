## Project Overview

This repository contains a backend service for bulk user import and user management.

The project includes:
- REST API endpoints for user management and bulk CSV imports.
- Tenant-scoped user operations and role management.
- Import history and import details.
- SQLite database integration.
- Simulated authentication using the `X-User-Id` request header.
- A fake welcome email service.

## Tech Stack

- **Runtime:** Node.js 22.13+
- **Database:** SQLite
- **Database migrations:** Python
- **Testing:** pytest

## Running Tests

All tests must be executed from the project root using the project's virtual environment (`.venv`) and dependencies defined in `requirements.txt`.

### 1. Create and activate the virtual environment

```bash
python -m venv .venv
```

**Windows (PowerShell):**
```powershell
.venv\Scripts\Activate.ps1
```

**Linux / macOS:**
```bash
source .venv/bin/activate
```

### 2. Install dependencies

With the virtual environment activated, install the required dependencies:

```bash
python -m pip install -r requirements.txt
```

### 3. Run the complete test suite

From the project root, execute:

```bash
python -m pytest
```

Use the project's `.venv` environment for all test execution. Do not install test dependencies globally or use a different environment.

Before adding or modifying tests, inspect the existing test structure and follow its conventions, including test organization, logging, naming, and assertion style.

## QA Guidelines

Use `TEST_PLAN.md` as the primary reference for testing scope, priorities, and identified risks.

Prioritize:
- Positive and negative scenarios.
- Boundary and edge cases.
- Input validation and error handling.
- Authentication and authorization.
- Tenant isolation and data consistency.
- Database state validation where relevant.

### Test Quality Principles

- Validate HTTP status codes and response bodies.
- Verify actual application behavior, not just successful HTTP responses.
- Validate database state when relevant to the scenario.
- Use descriptive test names and docstrings explaining what each test verifies.
- Include meaningful logs to simplify debugging.
- Avoid duplicate tests and unnecessary complexity.
- Never weaken assertions simply to make tests pass.

## Instructions for AI Assistants

These instructions apply to any AI coding assistant working in this repository.

### 1. Understand Before Changing

- Inspect the application architecture, API endpoints, database structure, and existing tests before proposing changes.
- Review `TEST_PLAN.md` and relevant project documentation.
- Understand existing implementation and conventions before suggesting new test cases.
- Do not make assumptions about expected behavior without checking the implementation and requirements.

**Important: Do not create, modify, or delete any repository files without explicit approval from the user.**

First, inspect the relevant files, explain the proposed changes, and wait for approval before implementing them.

### 2. Follow the Test Plan

- Use `TEST_PLAN.md` as the starting point for testing priorities.
- Keep new tests aligned with the documented scope and risks.
- Clearly identify coverage gaps and explain their relevance.

### 3. Expand Coverage

Look for missing:
- Positive scenarios.
- Negative scenarios.
- Boundary conditions.
- Invalid inputs.
- Error-handling scenarios.
- Authorization and tenant-isolation cases.

### 4. Protect Existing Behavior

- Never weaken existing assertions to make tests pass.
- Never modify application code simply to accommodate a failing test.
- Investigate failures and identify their root cause before proposing a fix.
- Preserve existing functionality unless a change is explicitly requested.

### 5. Validate Actual Outcomes

- Check response status codes and response bodies.
- Verify database state where relevant.
- Consider side effects and data consistency.
- Ensure that tests validate observable behavior rather than implementation details alone.

### 6. Keep Tests Maintainable

- Avoid unnecessary duplication.
- Use clear and descriptive test names.
- Include meaningful docstrings and logs.
- Follow existing project conventions.
- Prefer simple, readable, and deterministic tests.

## Working Approach

For each testing task:

1. Inspect the relevant implementation and existing tests.
2. Identify the behavior or risk that needs coverage.
3. Propose the test scenarios and explain their purpose.
4. Wait for user approval before changing any files.
5. Implement only the approved changes.
6. Run the relevant tests and review the results.
7. Summarize what changed, what was tested, and any remaining gaps.

**Primary objective:** Build a reliable, maintainable test suite that validates real application behavior and protects against regressions.