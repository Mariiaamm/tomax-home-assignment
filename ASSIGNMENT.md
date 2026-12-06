# Home Assignment: QA the Bulk User Import Service

**Estimated effort:** 3–4 hours
**Time to submit:** 5 days

This repo contains a small service that lets a company admin create many users at once by uploading a CSV file. See `README.md` for how to run it, the API and the data model.

**Use Claude Code as your main tool.** We want to see how you work with it. Using AI is expected, not a shortcut.

## Your tasks

1. **Test plan** (max 1 page, `TEST_PLAN.md`): scope, main risks, and what you'd automate and why.
2. **Automated test suite** at the API level, in **JavaScript or Python, your choice**. For example Playwright API testing, Jest + supertest, or pytest.
   The service and our team's stack are Node.js. Explain your choice in `NOTES.md`.
   One Playwright test for the web UI is optional, if you have time.
3. **`CLAUDE.md`** for this repo that would help the next person, or the next AI session, test it well.
4. **Bug reports** in `BUGS.md` for anything you find: steps to reproduce, expected vs. actual, impact and severity.
   For each bug, include the **SQL query** you used to confirm its effect in the database.
5. **`NOTES.md`**: where Claude Code helped, where it was wrong, and how you verified its output.
   Include 2–3 of your key prompts, or export the session.

## Submitting

Send a Git repo (or a zip that includes the `.git` folder). Commit as you go. We read the history.

## After you submit

We'll book a 30-minute call. You'll walk us through your repo, explain one of your tests, and make a small change to it live, **without AI**.

Good luck, and feel free to ask if anything about the setup is unclear.
