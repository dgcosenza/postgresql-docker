#!/usr/bin/env bash
# Smoke test for dgcosenza/postgresql.
#
# Verifies:
# 1. Hardened rootless + read-only + cap_drop ALL execution (uid 999) using
#    Docker Secret file (POSTGRES_PASSWORD_FILE), custom user/db, CRUD query,
#    contrib extension (pgcrypto), and healthcheck.
# 2. Fail-closed refusal when uninitialized without POSTGRES_PASSWORD.
# 3. Negative authentication check with wrong password.
set -euo pipefail

IMAGE="${1:-${IMAGE:-dgcosenza/postgresql:latest}}"
NAME_OK="${NAME_OK:-pg-smoke-ok}"
NAME_NOPW="${NAME_NOPW:-pg-smoke-nopw}"
SECRET_DIR="$(mktemp -d)"

cleanup() {
  docker rm -f "$NAME_OK" "$NAME_NOPW" >/dev/null 2>&1 || true
  rm -rf "$SECRET_DIR"
}
trap cleanup EXIT

SMOKE_PW="smoke-pg-$(date +%s)"
printf '%s' "$SMOKE_PW" > "${SECRET_DIR}/pg_pass"
chmod 0444 "${SECRET_DIR}/pg_pass"

echo "== 1. Hardened rootless + read-only + Docker Secret (_FILE) run (uid 999, cap_drop ALL)"
docker run -d --name "$NAME_OK" \
  --read-only \
  --cap-drop ALL \
  --security-opt no-new-privileges:true \
  --tmpfs /var/lib/postgresql/data:uid=999,gid=999,mode=0700 \
  --tmpfs /var/run/postgresql:uid=999,gid=999,mode=0755 \
  --tmpfs /tmp:noexec,nosuid,size=64m \
  -v "${SECRET_DIR}/pg_pass:/run/secrets/pg_pass:ro" \
  -e POSTGRES_USER=appuser \
  -e POSTGRES_DB=appdb \
  -e POSTGRES_PASSWORD_FILE=/run/secrets/pg_pass \
  "$IMAGE"

for _ in $(seq 1 45); do
  status="$(docker inspect -f '{{if .State.Health}}{{.State.Health.Status}}{{else}}none{{end}}' "$NAME_OK")"
  [ "$status" = "healthy" ] && break
  [ "$status" = "unhealthy" ] && { docker logs "$NAME_OK"; exit 1; }
  sleep 2
done
test "$(docker inspect -f '{{.State.Health.Status}}' "$NAME_OK")" = "healthy"
test "$(docker exec "$NAME_OK" id -u)" = "999"
test "$(docker exec "$NAME_OK" id -g)" = "999"

echo "== 2. Verify TCP scram-sha-256 auth, CRUD, and contrib extension"
docker exec -e PGPASSWORD="$SMOKE_PW" "$NAME_OK" \
  psql -v ON_ERROR_STOP=1 -h 127.0.0.1 -U appuser -d appdb -c \
  "CREATE EXTENSION pgcrypto; CREATE TABLE smoke(id int, val text); INSERT INTO smoke VALUES (1, encode(digest('ok','sha256'),'hex'));"
RES="$(docker exec -e PGPASSWORD="$SMOKE_PW" "$NAME_OK" \
  psql -v ON_ERROR_STOP=1 -h 127.0.0.1 -U appuser -d appdb -tAc "SELECT count(*) FROM smoke;" | tr -d '[:space:]')"
echo "Row count: ${RES}"
test "$RES" = "1"

echo "== 3. Negative test: wrong password over TCP must fail"
if docker exec -e PGPASSWORD=wrong-password "$NAME_OK" \
  psql -h 127.0.0.1 -U appuser -d appdb -tAc "SELECT 1;" >/dev/null 2>&1; then
  echo "ERROR: authentication succeeded with wrong password" >&2
  exit 1
fi

echo "== 4. Negative test: fail-closed when POSTGRES_PASSWORD is missing"
if docker run --rm --name "$NAME_NOPW" \
  --read-only --cap-drop ALL \
  --tmpfs /var/lib/postgresql/data:uid=999,gid=999,mode=0700 \
  --tmpfs /var/run/postgresql:uid=999,gid=999,mode=0755 \
  --tmpfs /tmp:noexec,nosuid,size=16m \
  "$IMAGE" >/dev/null 2>&1; then
  echo "ERROR: container started without POSTGRES_PASSWORD" >&2
  exit 1
fi

echo "== 5. Version check"
docker exec "$NAME_OK" postgres --version

echo "Smoke test passed."
