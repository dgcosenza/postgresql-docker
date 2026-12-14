# Changelog

All notable changes to `dgcosenza/postgresql` are documented in this file.

Maintained by **Daniel G. Cosenza from FNX Labs**.

## [18.7] - 2026-12-14

### Automated Daily Build
- Verified components: PostgreSQL `18.7`, Base OS `Debian 13.8 (trixie-slim)`.
- Architectures verified: `linux/amd64, linux/arm64` (native smoke tests + Dive efficiency gate).
- Upstream status: refreshed base OS, dependencies, and supply-chain attestations.
- Vulnerability gate: **0 fixable findings of any severity** in Trivy and Grype (SBOM scan) (18 upstream-unfixed).
- Published multi-arch digest (Docker Hub + GHCR + GitLab): `dgcosenza/postgresql@sha256:87b744b2a41df5c73563f79f6d7a3d471d10ca3378fe8e64ac7668714c099274` (Cosign OIDC signed + SPDX/CycloneDX SBOM + SLSA L3 provenance).
