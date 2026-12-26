# HR CONTROL 2.0 — Maximum Enterprise Prototype

Responsive Web/PWA front-end prototype for a multi-branch retail workforce platform.

## Demo access
- Username: `admin`
- Password: `admin123`

## Run
Open `index.html` for local functional testing. For PWA features and GitHub Pages, publish the folder contents to the repository root and enable Pages over HTTPS.

## Working demo modules
- Executive dashboard and branch summary
- Employee directory: search, branch filter, add, edit, archive
- Branch directory: add and edit
- Attendance: create, edit and sample daily records
- Shift templates: create and view branch staffing requirements
- Leave requests: approve and reject
- Workflow rules: enable/disable demo rules
- Performance reviews: add KPI score
- Document expiry register
- Rule-based HR risk indicators
- HR analytics, audit log, JSON export/import, demo reset

## Important prototype boundary
This is a client-side demonstration. The login is a hard-coded demo gate, data is stored in the current browser's `localStorage`, and it does not provide real authentication, authorization, multi-user synchronization, secure audit storage, automated server workflows, or a production database. Do not enter real employee personal data, salary data, identity documents, or confidential business information. The demo credentials are public by design and must never be used in production.

## Architecture target
- Frontend: responsive Web + installable PWA
- Backend: modular REST API (recommended implementation: NestJS/TypeScript)
- Database: PostgreSQL with organization/tenant isolation and row-level security
- Auth: secure server sessions, MFA, password hashing, rate limits, role and branch-scoped authorization
- Modules: HR Core, Branch/Department, Attendance, Scheduling, Leave Workflow, Performance, Documents, Risk Engine, Analytics, Audit
- Operations: encrypted backups, restore drills, monitoring, structured logs, CI tests and staged deployments

## Project structure
- `index.html`, `styles.css`, `app.js` — front-end prototype
- `manifest.webmanifest`, `sw.js`, `assets/icon.svg` — PWA shell
- `database/schema.sql` — PostgreSQL target schema draft
- `api/openapi.yaml` — REST API contract draft

## Production rollout sequence
1. Implement backend identity, organizations, memberships and server-side RBAC.
2. Provision PostgreSQL; add tenant-scoped queries/RLS and migrations.
3. Move employee, attendance, leave and document data from local demo storage to API.
4. Add approval engine, scheduler, notification queue and immutable audit trail.
5. Add security tests, load tests, privacy/legal review for Uzbekistan, backup/restore tests and pilot rollout.

A UI prototype is not a production HR system. Validate labor rules and payroll policies with qualified local specialists before operational use.
