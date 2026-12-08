#Useful queries, snippets and other points for demo
##Introdusing
1. Test Plan - design overview with a solid focus on isolation testing 
2. API tests suite
    a. Structure overview 
    b. Auth test cases overview
    c. Running service itself by `npm start`, .venv and tests themselves (accoridng to instructions in CLAUDE.md file)
    d. NOTES.md overview - Choice of Programming Language topic
3. CLAUDE.md overview
4. BUGS.md overview - solid focus on queries in bugs and demo
    a. instant access:
    `npm run db:reset` - reset DB berofe start
    `python -c "import sqlite3; c=sqlite3.connect('db/qa_import.db'); print('\n'.join(str(r) for r in c.execute('SELECT id, email, tenant_id, role FROM users WHERE tenant_id = 1 ORDER BY id;'))); c.close()"` - extract users for TID = 1 for demontration system behaviour
    b. bug demo
5. NOTES.md overview from AI-Assisted Development, further topics, related files and sourses