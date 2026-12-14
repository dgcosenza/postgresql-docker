# Security policy

Maintainer: Daniel G. Cosenza from FNX Labs.

## Supported versions

Only the `latest` and newest `<version>` tags are supported. The image is rebuilt daily from `debian:trixie-slim` with a full `apt-get upgrade` and the latest verified upstream PostgreSQL release.

## Reporting a vulnerability

Open a private security advisory at
<https://github.com/dgcosenza/postgresql-docker/security/advisories/new>. Please do not open a public issue for an undisclosed vulnerability.

## What this repository covers

This repository owns the packaging layer: the Dockerfile, entrypoint, healthcheck, smoke tests, CI workflow, and published tags. Vulnerabilities in PostgreSQL itself should also be reported upstream via <https://www.postgresql.org/support/security/>.

## Scanning and gates

* **Trivy:** the build fails on any fixable vulnerability of **any severity** across OS packages and libraries. Full reports are attached as 90-day artifacts and SARIF results are uploaded to GitHub code scanning.
* **Grype:** runs as a blocking gate (`--only-fixed --fail-on negligible`, all severities) against the Syft SPDX SBOM, with reports archived for 90 days.
* **SBOM & Provenance:** SPDX and CycloneDX SBOMs are generated with Syft, attested with keyless Cosign OIDC, and backed by SLSA Build Level 3 provenance.
* **Least-privilege runtime:** runs as `postgres` (`999:999`) by default, with `setpriv` privilege-drop fallback if started as root to repair mounted `$PGDATA` ownership.

## Hardening recommendations

* Pin production deployments by `@sha256:<digest>`.
* Supply credentials via Docker Secrets (`POSTGRES_PASSWORD_FILE`) instead of plain environment variables.
* Run with `read_only: true`, `cap_drop: [ALL]`, `security_opt: [no-new-privileges:true]`, and `scram-sha-256` authentication (enabled by default).
