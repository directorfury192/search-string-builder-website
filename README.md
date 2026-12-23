# Search String Builder

A standalone, community-maintained literature-search builder by Dr. Arielle Miller.

**Code hosting:** Forgejo (or GitHub). **Application hosting:** your server. **Storage:** PostgreSQL in Docker; SQLite for optional local development. SQLite is also SQL, not JSON.

Visitors can generate and download searches without signing in. Accounts unlock private saved searches and profile contributions. Contributors propose updates; reviewers approve them. Open registration is off by default. The owner creates early contributor accounts, and can enable public registration later.

## What is included

- Responsive server-rendered interface with keyboard labels and optional JavaScript copy buttons.
- Query generation for Scopus, Web of Science Core Collection, EBSCO Academic Search Complete, and IEEE Xplore.
- One to five concepts; alternatives within concepts; exact terms; phrases; explicit wildcards; exclusions; year limits; field selection; subject filters.
- Same structured concepts compiled to several database syntaxes at once.
- SQL-backed profile revisions, source URLs, examples, subject choices, accounts, concepts, terms, saved filters, and frozen outputs. No JSON database columns or JSON files are used as application storage. `package.json` is only optional development-tool metadata.
- Moderated profile proposals, revision history, stale-update protection, and retained prior versions.
- Django accounts, CSRF protection, ORM queries, escaped output, and username-based login lockout.
- Docker Compose with PostgreSQL, Gunicorn, optional Caddy HTTPS, and persistent volumes.
- SQL migrations, application tests, a PostgreSQL Forgejo CI workflow, and a backup script.

## Important scope

This release formats searches; it does not run database searches, return counts, or call an AI service. No API key is needed. It does not parse arbitrary pasted queries from another database. To translate, enter the concepts once and select multiple target databases.

Profile **field settings, documentation, subject options, examples, and source links** can be updated through the contribution workflow. Wording in a profile does not execute as code. Operators, date syntax, phrase behavior, and other syntax-family rules live in `builder/compiler.py`. An entirely new syntax family, such as PubMed, needs a new adapter and tests. A new named profile may reuse an existing syntax family only when its syntax truly matches.

The bundled database references come from the original Search String Builder plugin and IEEE guidance. They are bootstrap references, not independently live-tested vendor certifications. Test queries in the actual database. The website uses explicit opt-in English and peer-review limits for EBSCO, rather than silently applying the plugin's defaults. It never invents synonyms or controlled headings. Quoted phrases can suppress automatic variant expansion; enter desired phrase variants yourself.

## 1. Run locally with Docker

Install Docker Engine and the Compose plugin on your Linux server or Docker Desktop on your computer.

1. Extract this project into a directory named `search-string-builder`.
2. Open a terminal in that directory.
3. Copy the settings template:

```bash
cp .env.example .env
```

4. Generate two different secrets. Run this command twice, copying the output into the `SECRET_KEY` and `POSTGRES_PASSWORD` lines in `.env`:

```bash
python3 -c 'import secrets; print(secrets.token_urlsafe(48))'
```

Keep `.env` private. It is excluded from Git and Docker build context. `POSTGRES_PASSWORD` cannot be blank. Do not change an existing database's password only in `.env`; update the PostgreSQL role too.

5. Build and start:

```bash
docker compose up --build -d
```

6. Create your administrator:

```bash
docker compose exec web python manage.py createsuperuser
```

7. Open **http://localhost:8000**. Admin is at **http://localhost:8000/admin/**.

This starts a local-only HTTP configuration with `DEBUG=1`. The application port binds to your machine's loopback address. SQL data lives in the `postgres_data` Docker volume and survives application restarts and container replacement. The seed command runs on startup but never overwrites existing profiles.

To stop without deleting records:

```bash
docker compose down
```

**Do not add `--volumes` or `-v` unless you intend to delete the database.**

## 2. Publish on your own server with HTTPS

You need a Linux server, a domain, and ports 80 and 443 available. Forgejo is the source-code host, not the application process or database.

1. Point the domain's DNS A/AAAA records to the server. Remove an incorrect AAAA record if you are not serving IPv6.
2. Put the project and `.env` on that server.
3. Edit `.env`:

| Setting | Public-server value |
| --- | --- |
| `DEBUG` | `0` |
| `DOMAIN` | Your domain, without `https://` |
| `ALLOWED_HOSTS` | Your domain followed by `,localhost,127.0.0.1` |
| `CSRF_TRUSTED_ORIGINS` | `https://` followed by your domain |
| `TRUST_PROXY` | `1` |
| `ALLOW_REGISTRATION` | `0` initially |
| `SECRET_KEY` / `POSTGRES_PASSWORD` | The private values you generated |

4. Run:

```bash
docker compose --profile public up --build -d
```

Caddy requests HTTPS certificates and redirects HTTP to HTTPS. The PostgreSQL service has no published port. The web application is reachable only through Caddy and the server's loopback address. Enable `TRUST_PROXY=1` only with this controlled proxy arrangement: Caddy overwrites `X-Forwarded-Proto`.

5. Create your administrator if you have not already:

```bash
docker compose exec web python manage.py createsuperuser
```

6. Run deployment checks:

```bash
docker compose exec web python manage.py check --deploy
```

The initial HSTS period is one hour; Django may warn that HSTS include-subdomains and preload are not enabled. They are deliberately not enabled because they affect other subdomains. Review the remaining reported findings before opening the site broadly.

If you already run a reverse proxy for Forgejo, route the new domain to `127.0.0.1:8000` with HTTPS and an overwritten `X-Forwarded-Proto: https` header. Use `docker compose up --build -d` without the optional Caddy service so the proxies do not compete for ports 80/443. Supply the security headers from `deploy/Caddyfile` in your existing proxy.

## 3. Accounts: the recommended model

- **Visitor:** build, copy, download, inspect published profiles.
- **Contributor:** visitor features, private saved searches, proposals.
- **Reviewer:** staff account with the `builder.change_profilerevision` permission; approve/reject proposals.
- **Owner:** superuser; manage contributor accounts and operations.

To create an early contributor, sign into `/admin/`, open Users, and add a user. Do not give contributors staff or superuser rights. Set an email address there if email password recovery is wanted.

For a reviewer, also enable Staff status and grant the ProfileRevision change permission. The site review queue is `/review/`.

Open signup later by setting `ALLOW_REGISTRATION=1` and recreating the web service:

```bash
docker compose up -d --force-recreate web
```

Open signup does not require an email address or email verification in this release. Before a broad public launch, plan signup abuse protection and account recovery appropriate to your audience. Profile publication is still moderated, and each user can have at most ten pending proposals. Login failures lock a username for fifteen minutes after five attempts; this is account protection, not a global traffic limiter. A public deployment can additionally use an edge rate limiter.

To unlock a legitimate account manually:

```bash
docker compose exec web python manage.py axes_reset
```

The command clears all login lockouts. Public signup is optional: ordinary research use never requires an account.

## 4. How a contribution becomes durable shared information

1. Contributor signs in and opens a database profile.
2. They choose **Propose an update** and edit the proposed rules/field settings.
3. They supply official URLs and two examples they have run successfully.
4. The proposal is saved to SQL immediately, with its author and base revision.
5. A reviewer compares it with the old version and checks sources and examples.
6. Approval atomically switches the profile's active revision. Rejection preserves the proposal and review note without publishing it.
7. A proposal based on an outdated revision cannot overwrite a newer approved revision.
8. Existing saved searches retain their original output and revision reference.

Reviewers can edit pending proposal subject choices in Django Admin, or contributors can supply them as `kind|value|label` lines. Published revisions are read-only through the provided admin interface. To correct an approved profile, propose another revision. To revert to older guidance, propose its content as a new revision.

An official-looking URL is not proof that a proposal is correct. The app does not fetch submitted URLs or run submitted examples; the reviewer checks them. This avoids executing uploaded code or making automatic server requests to arbitrary URLs.

## 5. Back up the database

From the project directory:

```bash
sh deploy/backup.sh
```

The dump includes private accounts and research records. Copy it to a protected off-server location and choose a retention policy. A Docker volume is persistence, not a backup. Do not commit dumps to Forgejo.

Test a backup by restoring into a **new, empty database**, never over the live one. Replace the filename below with your actual dump filename:

```bash
docker compose exec db sh -c 'createdb -U "$POSTGRES_USER" searchbuilder_restore_test'
docker compose exec -T db sh -c 'pg_restore -U "$POSTGRES_USER" -d searchbuilder_restore_test --no-owner --no-acl' < backups/YOUR_BACKUP_FILE.dump
```

Inspect the restored tables with `psql` and compare record counts before considering a production recovery. The restore-test database uses extra disk space. Keep the `.env` secrets and domain configuration backed up separately.

Django Axes failure logs also accumulate. Periodically prune expired login records according to your retention policy:

```bash
docker compose exec web python manage.py axes_reset_logs --age 30
```

## 6. Put the source in Forgejo

Create an **empty** repository through your Forgejo website. Do not initialize it with a README. Then run these in the extracted project directory:

```bash
git init -b main
git add .
git commit -m "Initial SQL-backed Search String Builder"
read -r -p 'Paste your Forgejo repository SSH URL: ' REPOSITORY_URL
git remote add origin "$REPOSITORY_URL"
git push -u origin main
```

Authenticate with your existing SSH key. These steps work with a GitHub SSH remote as well. GitHub Pages alone cannot run this Django/PostgreSQL stack.

The `.forgejo/workflows/test.yml` workflow assumes an enabled Forgejo Actions runner with a `docker` label and Docker service-container support. It runs tests against PostgreSQL. Rename the runner label to match your runner, if necessary. The CI container includes Node.js for checkout and installs Debian’s Python for the application tests; local development was tested with Python 3.12. It does not deploy or store server credentials. Review external action versions according to your repository policy.

For subsequent server updates, first make a backup, pull your reviewed commit, then rebuild:

```bash
sh deploy/backup.sh
git pull --ff-only
docker compose --profile public up --build -d
```

Omit `--profile public` if you use your own reverse proxy. Database migrations run at startup; this single-instance deployment should be updated by one operator at a time.

## 7. Local Python development (optional)

Python 3.12 is the tested interpreter. In the extracted project directory:

```bash
python3 -m venv .venv
. .venv/bin/activate
pip install -r requirements.lock
export DEBUG=1
python manage.py migrate
python manage.py seed_profiles
python manage.py createsuperuser
python manage.py runserver
```

This uses a local SQLite SQL database when `POSTGRES_HOST` is unset. Shell environment values are read by Django; the `.env` file is supplied automatically only through Docker Compose. Do not use Django's development server publicly.

Run tests:

```bash
DEBUG=1 python manage.py test --noinput
DEBUG=1 python manage.py makemigrations --check --dry-run
```

Inside Docker, use `docker compose exec web python manage.py test --noinput` to test against PostgreSQL. The configured database role must be allowed to create a temporary test database; the supplied local PostgreSQL role has that ability.

The optional `package.json` exists only for managed browser previews. Its dev command requires a local `.venv`, enables debugging, and accepts development hostnames. It is not the production launcher.

## 8. Where the important logic lives

| File | Purpose |
| --- | --- |
| `builder/models.py` | Relational SQL schema |
| `builder/compiler.py` | Deterministic query adapters and input checks |
| `builder/forms.py` | Search and contribution validation |
| `builder/services.py` | Transactional approval, rejection, stale revision checks |
| `builder/views.py` | Guest building, downloads, private records, proposals |
| `builder/tests.py` | Functional and permission tests |
| `builder/management/commands/seed_profiles.py` | Initial reference import; never overwrites profiles |
| `docs/profiles/` | Original profile documents used only for initial seeding |
| `templates/` / `static/` | Page structure, styling, optional copy behavior |
| `compose.yml` / `deploy/` | Server operation, HTTPS, backup |

After installation, the SQL database is authoritative. Editing a bundled Markdown seed does not update an installed profile. Use a reviewed revision instead.

## Ownership and distribution

The project is delivered for Dr. Miller's use. No public open-source license is assigned by this package. Choose a license and contribution terms before accepting broad external code contributions. Database provider names identify supported search syntaxes; this site is not affiliated with those providers.

## Framework and hosting references

- Django deployment checklist: https://docs.djangoproject.com/en/5.2/howto/deployment/checklist/
- Django supported releases: https://www.djangoproject.com/download/
- Forgejo service containers: https://forgejo.org/docs/latest/user/actions/advanced-features/
- Forgejo runner labels and runtime requirements: https://forgejo.org/docs/latest/admin/actions/configuration/
