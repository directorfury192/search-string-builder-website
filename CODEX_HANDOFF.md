# Continuing in Codex

You can use this project in a repository-connected Codex session. Push the extracted project to your own Forgejo repository first, then open that checkout in Codex or point a coding session to the local clone. No dependence on ChatGPT plugins, the Sites service, or an OpenAI API key exists at runtime.

Suggested next request:

> Inspect this repository and its README. Help me deploy its Docker Compose stack to my server. Preserve PostgreSQL data and the reviewed profile workflow. Run the tests first, check my domain and proxy arrangement, and do not expose DEBUG mode publicly.

## Completed

- Django application with four bounded syntax adapters.
- Relational SQL models and migrations; no JSONField.
- Guest query generation and text downloads.
- Optional accounts, private saved searches, deletion, password recovery with configured SMTP.
- Reviewed contributions, two-example attestation, source URLs, immutable published revision UI, optimistic concurrency and SQL row locking on approval.
- Docker/PostgreSQL/Caddy configuration, backups, Forgejo source and CI instructions.
- 24 application tests passed on SQLite in Python 3.12 / Django 5.2.20.
- Browser verified Scopus and Web of Science generation and copy-to-clipboard.

## Verification still needed on the owner's infrastructure

- Docker image build and PostgreSQL execution (Docker/PostgreSQL executables were unavailable in the creation environment).
- Compose startup, PostgreSQL backups and a restore into a new empty database.
- Forgejo runner configuration and its PostgreSQL CI job.
- Real domain, HTTPS certificates, SMTP credentials, and optional open-registration abuse controls.
- Live query testing in each database. No result counts were collected or vendor certification claimed.

## Design decisions to preserve

- PostgreSQL is the authoritative shared storage after installation; seed Markdown files are import-only.
- Every approved update creates a new revision. Pending changes do not affect live results.
- Saved outputs retain exact queries and revision references.
- Do not execute uploaded Markdown, Python, SQL, or arbitrary templates as search-generation code.
- New database names may reuse existing syntax families; genuinely new syntax needs an adapter and regression tests.
- No automatic concept/synonym suggestions or AI API calls.
- Accounts are invitation-only initially; visitors can build freely.

## Useful extension tasks

1. Add a verified PubMed adapter and MeSH workflow after collecting authoritative rules and tested examples.
2. Add per-database controlled headings to a single build; currently EBSCO and IEEE share entered headings if both are selected, so differing vocabularies require separate builds.
3. Add a deterministic parser for converting pasted searches; current translation uses shared concepts entered in the form.
4. Add richer machine-readable reviewed rules if additional syntax behavior should be editable without code; keep rule evaluation declarative and bounded.
5. Decide account email verification, contributor terms, and a distribution license before broad public contribution.
