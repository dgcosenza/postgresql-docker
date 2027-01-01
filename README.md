# PostgreSQL for Debian 13 (trixie-slim)

[![Daily CI](https://github.com/dgcosenza/postgresql-docker/actions/workflows/daily.yml/badge.svg)](https://github.com/dgcosenza/postgresql-docker/actions/workflows/daily.yml)
[![OpenSSF Scorecard Workflow](https://github.com/dgcosenza/postgresql-docker/actions/workflows/scorecard.yml/badge.svg)](https://github.com/dgcosenza/postgresql-docker/actions/workflows/scorecard.yml)
[![Gitleaks Secret Scan](https://github.com/dgcosenza/postgresql-docker/actions/workflows/gitleaks.yml/badge.svg)](https://github.com/dgcosenza/postgresql-docker/actions/workflows/gitleaks.yml)
[![Public Content Check](https://github.com/dgcosenza/postgresql-docker/actions/workflows/public-check.yml/badge.svg)](https://github.com/dgcosenza/postgresql-docker/actions/workflows/public-check.yml)
[![Static Security](https://github.com/dgcosenza/postgresql-docker/actions/workflows/static-security.yml/badge.svg)](https://github.com/dgcosenza/postgresql-docker/actions/workflows/static-security.yml)
[![OpenSSF Scorecard](https://api.scorecard.dev/projects/github.com/dgcosenza/postgresql-docker/badge)](https://scorecard.dev/viewer/?uri=github.com/dgcosenza/postgresql-docker)
[![OpenSSF Best Practices](https://www.bestpractices.dev/projects/18133/badge)](https://www.bestpractices.dev/projects/18133)

[![Trivy + Grype CVEs](https://img.shields.io/endpoint?url=https%3A%2F%2Fdgcosenza.github.io%2Fbadges%2Fpostgresql%2Fcves.json&logo=trivy&logoColor=white)](https://github.com/dgcosenza/postgresql-docker/security/code-scanning)
[![Supply Chain: Cosign + SLSA L3 + SBOM](https://img.shields.io/endpoint?url=https%3A%2F%2Fdgcosenza.github.io%2Fbadges%2Fpostgresql%2Fsupply-chain.json)](https://github.com/dgcosenza/postgresql-docker/attestations)
[![Rootless Runtime](https://img.shields.io/endpoint?url=https%3A%2F%2Fdgcosenza.github.io%2Fbadges%2Fpostgresql%2Frootless.json&logo=linux&logoColor=white)](https://github.com/dgcosenza/postgresql-docker/blob/main/Dockerfile)
[![SBOM: SPDX + CycloneDX](https://img.shields.io/badge/SBOM-SPDX%20%2B%20CycloneDX-0A7BBB?logo=spdx&logoColor=white)](https://github.com/dgcosenza/postgresql-docker/releases/latest)
[![Base OS](https://img.shields.io/badge/base-Debian%2013%20(trixie--slim)-A81D33?logo=debian&logoColor=white)](https://github.com/dgcosenza/postgresql-docker/blob/main/Dockerfile)
[![Architectures](https://img.shields.io/badge/arch-amd64%20%7C%20arm64-007ec6?logo=linux&logoColor=white)](https://github.com/dgcosenza/postgresql-docker#supported-architectures)
[![Healthcheck: CI Verified](https://img.shields.io/badge/healthcheck-CI%20verified-brightgreen?logo=docker&logoColor=white)](https://github.com/dgcosenza/postgresql-docker#healthcheck)
[![Renovate Enabled](https://img.shields.io/badge/renovate-enabled-1A1F6C?logo=renovate&logoColor=white)](https://github.com/dgcosenza/postgresql-docker/blob/main/renovate.json)
[![Dependabot Enabled](https://img.shields.io/badge/dependabot-enabled-025E8C?logo=dependabot&logoColor=white)](https://github.com/dgcosenza/postgresql-docker/blob/main/.github/dependabot.yml)
[![Daily Rebuilds](https://img.shields.io/badge/rebuilds-daily-2088FF?logo=githubactions&logoColor=white)](https://github.com/dgcosenza/postgresql-docker/actions/workflows/daily.yml)

[![Latest Release](https://img.shields.io/github/v/release/dgcosenza/postgresql-docker?label=version&logo=github)](https://github.com/dgcosenza/postgresql-docker/releases/latest)
[![Release Date](https://img.shields.io/github/release-date/dgcosenza/postgresql-docker?label=released&logo=github)](https://github.com/dgcosenza/postgresql-docker/releases/latest)
[![Last Commit](https://img.shields.io/github/last-commit/dgcosenza/postgresql-docker?logo=github)](https://github.com/dgcosenza/postgresql-docker/commits/main)
[![Docker Pulls](https://img.shields.io/docker/pulls/dgcosenza/postgresql?logo=docker&logoColor=white)](https://hub.docker.com/r/dgcosenza/postgresql)
[![Docker Image Size](https://img.shields.io/docker/image-size/dgcosenza/postgresql/latest?logo=docker&logoColor=white)](https://hub.docker.com/r/dgcosenza/postgresql)
[![Registries: Docker Hub + GHCR + GitLab](https://img.shields.io/badge/registries-Docker%20Hub%20%2B%20GHCR%20%2B%20GitLab-2496ED?logo=docker&logoColor=white)](https://github.com/dgcosenza/postgresql-docker/pkgs/container/postgresql)
[![Packaging License: MIT](https://img.shields.io/badge/packaging-MIT-blue?logo=opensourceinitiative&logoColor=white)](https://github.com/dgcosenza/postgresql-docker/blob/main/LICENSE)
[![Upstream License](https://img.shields.io/badge/upstream-PostgreSQL-green?logo=opensourceinitiative&logoColor=white)](https://www.postgresql.org/about/licence/)
[![GitHub Issues](https://img.shields.io/github/issues/dgcosenza/postgresql-docker?logo=github)](https://github.com/dgcosenza/postgresql-docker/issues)
[![FNX Labs Catalog](https://img.shields.io/badge/catalog-FNX%20Labs-0b1020?logo=githubpages&logoColor=white)](https://dgcosenza.github.io/)
[![Retention Policy](https://img.shields.io/endpoint?url=https%3A%2F%2Fdgcosenza.github.io%2Fbadges%2Fcatalog%2Fretention.json)](https://dgcosenza.github.io/#retention-policy)

> **What it is for (Databases & Caches):** Enterprise-grade relational SQL database server (PostgreSQL 18) compiled from source with ICU collation, OpenSSL, LZ4, Zstd, and contrib extensions.

A source-built, multi-arch, rootless **Debian 13 (`trixie-slim`)** container image of [PostgreSQL 18](https://www.postgresql.org/) compiled with OpenSSL, ICU, LZ4, Zstd, XML/XSLT, e2fs UUID, and full `contrib` extensions. Maintained by **Daniel G. Cosenza from FNX Labs**.

- **Docker Hub:** [`dgcosenza/postgresql`](https://hub.docker.com/r/dgcosenza/postgresql)
- **GitHub Container Registry (GHCR):** [`ghcr.io/dgcosenza/postgresql`](https://github.com/dgcosenza/postgresql-docker/pkgs/container/postgresql) (identical signed multi-arch digest)
- **GitLab Container Registry:** [`registry.gitlab.com/dgcosenza/containers/postgresql`](https://gitlab.com/dgcosenza/containers/container_registry) (identical signed digest)
- **Source Repository:** [`dgcosenza/postgresql-docker`](https://github.com/dgcosenza/postgresql-docker)
- **Upstream Application:** [`postgres/postgres`](https://www.postgresql.org/) (`PostgreSQL`)

---

## Overview

`dgcosenza/postgresql` compiles official SHA-256-verified PostgreSQL 18 source releases on **Debian 13 (`trixie-slim`)** for both `linux/amd64` and `linux/arm64`:

- **Drop-in compatible with `postgres:18`:** Supports `POSTGRES_PASSWORD_FILE` (Docker Secrets), `POSTGRES_USER`, `POSTGRES_DB`, `POSTGRES_INITDB_ARGS`, `scram-sha-256` default authentication, and `/docker-entrypoint-initdb.d/*.{sh,sql,sql.gz}` - while running **non-root (`USER postgres`, uid 999)** under `tini`.
- **Rootless & read-only rootfs ready:** Verified natively on both architectures under `--read-only --cap-drop ALL --security-opt no-new-privileges:true`.
- **Hardened supply chain:** Zero fixable CVEs (Trivy + Grype on SPDX SBOM), Dive `>= 95%`, keyless Cosign OIDC signatures, SPDX + CycloneDX SBOMs, SLSA Build L3 provenance, and identical multi-registry digests.

---

## Current Versions

<!-- versions:start -->
| Component | Resolved Version |
| --- | --- |
| PostgreSQL | `18.7` |
| Base OS | `Debian 13.8 (trixie-slim)` |
| Architectures | `linux/amd64, linux/arm64` |
| Compressed size (per arch) | `amd64: 65.1 MB, arm64: 65.4 MB` |
| Last verified build (UTC) | `2027-01-01` |
| Published multi-arch digest | `dgcosenza/postgresql@sha256:9ef038df2378e01c817fbaf8fe70a69d708516ff7d6d5d77a0f31ca53f0e9c12` |
| GHCR mirror | `ghcr.io/dgcosenza/postgresql@sha256:9ef038df2378e01c817fbaf8fe70a69d708516ff7d6d5d77a0f31ca53f0e9c12` |
| GitLab mirror | `registry.gitlab.com/dgcosenza/containers/postgresql@sha256:9ef038df2378e01c817fbaf8fe70a69d708516ff7d6d5d77a0f31ca53f0e9c12` |
| Supply chain | Cosign OIDC signed + SPDX & CycloneDX SBOM attestations + SLSA Build L3 provenance |
| Security gate (Trivy + Grype on SBOM) | **0 fixable findings of any severity** (24 upstream-unfixed) |

Currently tracked upstream-unfixed findings (no fix released): `CVE-2025-69720`, `CVE-2026-119373`, `CVE-2026-119374`, `CVE-2026-119379`, `CVE-2026-119586`, `CVE-2026-146838`, `CVE-2026-154739`, `CVE-2026-154740`, `CVE-2026-159452`, `CVE-2026-16742` (+14 more in CI artifacts).
<!-- versions:end -->

---

## Supported Tags & Tag Policy

Identical OCI digests are published to **Docker Hub** (`dgcosenza/postgresql`), **GHCR** (`ghcr.io/dgcosenza/postgresql`), and **GitLab Container Registry** (`registry.gitlab.com/dgcosenza/containers/postgresql`), accompanied by an automated signed [GitHub Release](https://github.com/dgcosenza/postgresql-docker/releases):

| Tag | Policy | Description |
| --- | --- | --- |
| `<version>-<YYYYMMDD>` (e.g. `18.7-20261214`) | **Immutable** | Date-stamped daily rebuild pinning the PostgreSQL release and UTC build date. |
| `sha-<short>` | **Immutable** | Packaging repository Git commit tag. |
| `<version>` (e.g. `18.7`) | Moving | Latest verified Debian 13 security rebuild of that PostgreSQL release. |
| `18` | Moving | Latest verified PostgreSQL 18.x stable build. |
| `latest` | Moving | Latest verified build tracking the newest official PostgreSQL 18 release. |

**Retention policy:** Floating/series tags (`latest`, version series) and GitHub Releases are kept indefinitely; current + 2 prior upstream versions are protected; daily `*-YYYYMMDD` snapshots are retained for **30 days** (min 14) and `sha-*` tags for **14 days** (min 7), pruned weekly on Sundays - see the [FNX Labs Retention & Cleanup Policy](https://dgcosenza.github.io/#retention-policy).

**Production pinning:** Pin by immutable digest:

```yaml
image: dgcosenza/postgresql:18.7@sha256:<digest>
# or via GitHub Container Registry (identical digest):
image: ghcr.io/dgcosenza/postgresql:18.7@sha256:<digest>
# or via GitLab Container Registry (identical digest):
image: registry.gitlab.com/dgcosenza/containers/postgresql:18.7@sha256:<digest>
```

---

## Supported Architectures

| Architecture | Status | Verification |
| --- | --- | --- |
| `linux/amd64` | **Published & natively tested** | Source-compiled with contrib extensions, smoke-tested (`--read-only --cap-drop ALL`), Dive-gated, Syft/Trivy/Grype-scanned, and Cosign-signed on native x86_64 runners. |
| `linux/arm64` | **Published & natively tested** | Source-compiled with contrib extensions, smoke-tested (`--read-only --cap-drop ALL`), Dive-gated, Syft/Trivy/Grype-scanned, and Cosign-signed on native ARM64 runners. |

---

## Quick Start

```bash
printf 'change-me-strong-password' > /tmp/pg_pass
docker run -d --name postgresql \
  --restart unless-stopped \
  --read-only \
  --cap-drop ALL \
  --security-opt no-new-privileges:true \
  --tmpfs /var/run/postgresql:uid=999,gid=999,mode=0755 \
  --tmpfs /tmp:noexec,nosuid,size=64m \
  -v pg_data:/var/lib/postgresql/data \
  -v /tmp/pg_pass:/run/secrets/pg_pass:ro \
  -e POSTGRES_USER=appuser \
  -e POSTGRES_DB=appdb \
  -e POSTGRES_PASSWORD_FILE=/run/secrets/pg_pass \
  dgcosenza/postgresql:latest
```

### Hardened Docker Compose

See [`docker-compose.example.yml`](https://github.com/dgcosenza/postgresql-docker/blob/main/docker-compose.example.yml) for a hardened compose configuration.

---

## Configuration

### Ports & Volumes

| Resource | Details | Purpose |
| --- | --- | --- |
| `5432/tcp` | Internal network | PostgreSQL wire protocol |
| `/var/lib/postgresql/data` | Owner `postgres:postgres` (`999:999`), mode `0700` | Persistent PostgreSQL cluster data directory (`PGDATA`) |
| `/docker-entrypoint-initdb.d` | Read-only mount | Optional first-boot `.sh`, `.sql`, and `.sql.gz` initialization scripts |

### Environment Variables

| Variable | Default | Description |
| --- | --- | --- |
| `POSTGRES_PASSWORD` / `POSTGRES_PASSWORD_FILE` | *(required)* | Superuser password (fail-closed if unset on uninitialized cluster) |
| `POSTGRES_USER` / `POSTGRES_USER_FILE` | `postgres` | Superuser role name |
| `POSTGRES_DB` / `POSTGRES_DB_FILE` | `$POSTGRES_USER` | Default database created on first boot |
| `POSTGRES_HOST_AUTH_METHOD` | `scram-sha-256` | Host authentication method written to `pg_hba.conf` |
| `POSTGRES_INITDB_ARGS` | *(unset)* | Extra arguments passed to `initdb` |
| `PGDATA` | `/var/lib/postgresql/data` | PostgreSQL cluster directory |

---

## Healthcheck

```dockerfile
HEALTHCHECK --interval=30s --timeout=5s --start-period=30s --retries=3 \
    CMD ["sh", "-c", "pg_isready -U \"${{POSTGRES_USER:-postgres}}\" -d \"${{POSTGRES_DB:-${{POSTGRES_USER:-postgres}}}}\" -h 127.0.0.1 -p 5432"]
```

---

## Supply-Chain Verification

Every published digest across Docker Hub, GHCR, and GitLab Container Registry is keyless-signed with **Sigstore Cosign** (GitHub OIDC), attested with **SPDX** and **CycloneDX** SBOMs, and backed by **SLSA Build L3** provenance (`actions/attest-build-provenance`).

```bash
cosign verify \
  --certificate-identity-regexp="^https://github\.com/dgcosenza/postgresql-docker/\.github/workflows/daily\.yml@refs/heads/main$" \
  --certificate-oidc-issuer="https://token.actions.githubusercontent.com" \
  ghcr.io/dgcosenza/postgresql:latest

gh attestation verify oci://ghcr.io/dgcosenza/postgresql:latest --owner dgcosenza
```

---

## Security

- **Preflight gates:** Every push and PR runs **Hadolint** (warning+), **ShellCheck**, **Zizmor**, **Gitleaks**, and **public-content/attribution/license** checks.
- **Zero fixable CVEs:** Every architecture must pass **Trivy** (`--ignore-unfixed`, all severities) and **Grype** on the Syft SPDX SBOM (`--only-fixed --fail-on negligible`) with **0 fixable findings**, plus a strict **Dive** efficiency gate (`>= 95%`, `<= 5%` wasted).
- **Cryptographic parity:** Pushed GHCR manifest `rootfs.diff_ids` are verified against the exact locally scanned image before signing and tag promotion.
- See [`SECURITY.md`](https://github.com/dgcosenza/postgresql-docker/blob/main/SECURITY.md) for vulnerability reporting.

---

## Build Locally

```bash
git clone https://github.com/dgcosenza/postgresql-docker.git
cd postgresql-docker

docker buildx build \
  --platform linux/amd64 \
  --load \
  --build-arg IMAGE_CREATED="$(date -u +%Y-%m-%dT%H:%M:%SZ)" \
  --build-arg IMAGE_REVISION="$(git rev-parse HEAD)" \
  -t dgcosenza/postgresql:local \
  .

./tests/smoke.sh dgcosenza/postgresql:local
```

---

## License

- **Packaging, Dockerfile, scripts, and CI workflows:** [MIT License](https://github.com/dgcosenza/postgresql-docker/blob/main/LICENSE) - copyright **Daniel G. Cosenza from FNX Labs**.
- **Upstream application (PostgreSQL):** `PostgreSQL` - see [`THIRD-PARTY-NOTICES.md`](https://github.com/dgcosenza/postgresql-docker/blob/main/THIRD-PARTY-NOTICES.md) and [upstream license](https://www.postgresql.org/about/licence/).
