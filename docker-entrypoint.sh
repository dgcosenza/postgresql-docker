#!/usr/bin/env bash
# Hardened drop-in entrypoint for dgcosenza/postgresql (compatible with official postgres:18).
# Runs non-root by default (USER postgres, uid 999). Supports Docker Secrets (*_FILE),
# scram-sha-256 default authentication, /docker-entrypoint-initdb.d/*.{sh,sql,sql.gz},
# and rootless --read-only operation.
set -Eeuo pipefail

file_env() {
  local var="$1"
  local fileVar="${var}_FILE"
  local def="${2:-}"
  if [ "${!var:-}" ] && [ "${!fileVar:-}" ]; then
    echo >&2 "ERROR: both $var and $fileVar are set (but are exclusive)"
    exit 1
  fi
  local val="$def"
  if [ "${!var:-}" ]; then
    val="${!var}"
  elif [ "${!fileVar:-}" ]; then
    val="$(< "${!fileVar}")"
  fi
  export "$var"="$val"
  unset "$fileVar"
}

# Prepend postgres if first arg is an option
if [ "${1#-}" != "$1" ]; then
  set -- postgres "$@"
fi

# Privilege drop if explicitly started as root (e.g. --user 0 to fix bind-mount permissions)
if [ "$1" = 'postgres' ] && [ "$(id -u)" = '0' ] && [ -z "${SKIP_DROP_PRIVS:-}" ]; then
  PGDATA="${PGDATA:-/var/lib/postgresql/data}"
  if [ -z "${SKIP_FIX_PERMS:-}" ]; then
    mkdir -p "$PGDATA" /var/run/postgresql
    chmod 0700 "$PGDATA" || true
    chmod 2775 /var/run/postgresql || true
    chown -R postgres:postgres "$PGDATA" /var/run/postgresql || true
  fi
  exec /usr/bin/setpriv --reuid=postgres --regid=postgres --clear-groups --no-new-privs -- "$0" "$@"
fi

if [ "$1" = 'postgres' ]; then
  PGDATA="${PGDATA:-/var/lib/postgresql/data}"
  export PGDATA

  file_env 'POSTGRES_USER' 'postgres'
  file_env 'POSTGRES_DB' "$POSTGRES_USER"
  file_env 'POSTGRES_PASSWORD'
  file_env 'POSTGRES_INITDB_ARGS'
  file_env 'POSTGRES_HOST_AUTH_METHOD'

  if [ ! -s "$PGDATA/PG_VERSION" ]; then
    auth_method="${POSTGRES_HOST_AUTH_METHOD:-scram-sha-256}"
    if [ -z "$POSTGRES_PASSWORD" ] && [ "$auth_method" != 'trust' ]; then
      cat >&2 <<'EOF'
ERROR: Database is uninitialized and superuser password is not specified.
       You must specify POSTGRES_PASSWORD (or POSTGRES_PASSWORD_FILE) to a non-empty value,
       or explicitly set POSTGRES_HOST_AUTH_METHOD=trust for ephemeral testing only.
EOF
      exit 1
    fi

    mkdir -p "$PGDATA"
    chmod 0700 "$PGDATA" 2>/dev/null || true

    initdb_extra=()
    if [ -n "${POSTGRES_INITDB_ARGS:-}" ]; then
      # shellcheck disable=SC2206
      initdb_extra=( $POSTGRES_INITDB_ARGS )
    fi

    pwfile=""
    cleanup_pw() {
      [ -n "${pwfile:-}" ] && rm -f "$pwfile"
    }
    trap cleanup_pw EXIT

    if [ -n "$POSTGRES_PASSWORD" ]; then
      pwfile="$(mktemp /tmp/pgpass.XXXXXX)"
      chmod 0600 "$pwfile"
      printf '%s\n' "$POSTGRES_PASSWORD" > "$pwfile"
      initdb --username="$POSTGRES_USER" --pwfile="$pwfile" \
        --auth-host="$auth_method" --auth-local=trust \
        --encoding=UTF8 "${initdb_extra[@]}" -D "$PGDATA"
      rm -f "$pwfile"
      pwfile=""
    else
      initdb --username="$POSTGRES_USER" \
        --auth-host="$auth_method" --auth-local=trust \
        --encoding=UTF8 "${initdb_extra[@]}" -D "$PGDATA"
    fi

    # Enable network listening inside container and configure host auth
    sed -ri "s!^#?(listen_addresses)\s*=\s*\S+.*!\1 = '*'!" "$PGDATA/postgresql.conf"
    if ! grep -qE "^host all all all " "$PGDATA/pg_hba.conf"; then
      printf '\nhost all all all %s\n' "$auth_method" >> "$PGDATA/pg_hba.conf"
    fi

    # Start temporary local-only server to create POSTGRES_DB and run initdb.d scripts
    PGUSER="$POSTGRES_USER" pg_ctl -D "$PGDATA" \
      -o "-c listen_addresses='' -c unix_socket_directories=/var/run/postgresql" \
      -w start

    if [ "$POSTGRES_DB" != 'postgres' ]; then
      psql -v ON_ERROR_STOP=1 -h /var/run/postgresql --username "$POSTGRES_USER" --dbname postgres \
        --set=dbname="$POSTGRES_DB" <<-'EOSQL'
        SELECT format('CREATE DATABASE %I', :'dbname')
        WHERE NOT EXISTS (SELECT FROM pg_database WHERE datname = :'dbname')\gexec
EOSQL
    fi

    if [ -d /docker-entrypoint-initdb.d ]; then
      for f in /docker-entrypoint-initdb.d/*; do
        [ -e "$f" ] || continue
        case "$f" in
          *.sh)
            if [ -x "$f" ]; then
              echo "$0: running $f"
              "$f"
            else
              echo "$0: sourcing $f"
              # shellcheck source=/dev/null
              . "$f"
            fi
            ;;
          *.sql)
            echo "$0: running $f"
            psql -v ON_ERROR_STOP=1 -h /var/run/postgresql --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" -f "$f"
            ;;
          *.sql.gz)
            echo "$0: running $f"
            gunzip -c "$f" | psql -v ON_ERROR_STOP=1 -h /var/run/postgresql --username "$POSTGRES_USER" --dbname "$POSTGRES_DB"
            ;;
          *)
            echo "$0: ignoring $f"
            ;;
        esac
      done
    fi

    PGUSER="$POSTGRES_USER" pg_ctl -D "$PGDATA" -m fast -w stop
    trap - EXIT
    echo "PostgreSQL init process complete; ready for start up."
  fi

  unset POSTGRES_PASSWORD
  exec postgres -c unix_socket_directories=/var/run/postgresql "${@:2}"
fi

exec "$@"
