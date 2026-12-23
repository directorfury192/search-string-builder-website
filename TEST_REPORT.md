# Verification report

Prepared 2026-12-22.

## Passed

- 24 Django tests on SQLite SQL, Python 3.12.16, Django 5.2.20.
- Query regression cases: Scopus exact braces, inclusive year conversion and exclusions; Web of Science topic translation; EBSCO fields, headings and explicit limits; IEEE field repetition and post-query year instructions.
- Wildcard restrictions, input validation, foreign-profile subject rejection, configurable SQL field names, and operator-stopword phrases.
- Anonymous generation/download without saved records, account-only persistence, cross-account access denial, and frozen saved outputs.
- Moderator permissions, two-tested-example requirement, rejection of already reviewed or stale updates, and preservation of submitted base revisions.
- CSRF enforcement, account lockout despite changing User-Agents, production health checks and HTTPS redirects.
- Idempotent seed import and absence of JSON database columns in application models.
- Migration drift check: no changes detected.
- JavaScript syntax checks and shell script syntax checks.
- Browser: populated Scopus and Web of Science concepts and 2015–2026 limits; generated both expected queries; copy button reported success.
- Production-mode Django deployment check with a temporary strong secret: only the deliberate HSTS include-subdomains/preload warnings remained. Those settings are not enabled because they affect domain-wide behavior.

A generic Axes warning about omitting IP-based lockout is intentionally silenced: this implementation stores no visitor IP and locks by username. The relevant cross-User-Agent lockout behavior is tested. It does not substitute for public edge traffic rate limiting.

## Not executed here

Docker build, PostgreSQL integration, Forgejo CI execution, public HTTPS deployment, SMTP delivery, and database backup/restore. The environment did not have Docker or a PostgreSQL server executable. PostgreSQL is configured in Compose and in the supplied CI job, but that configuration is not represented as tested.

No live bibliographic database queries were run. Initial references and examples are clearly distinguished from independently verified live syntax.
