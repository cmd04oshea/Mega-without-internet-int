#!/data/data/com.termux/files/usr/bin/bash
set -Eeuo pipefail

if [[ -z "${PREFIX:-}" ]]; then
  echo "This helper is for Termux. Install PostgreSQL manually on other Linux systems."
  exit 1
fi

for cmd in initdb pg_ctl psql createuser createdb; do
  if ! command -v "$cmd" >/dev/null 2>&1; then
    echo "Missing $cmd. Run: pkg install postgresql"
    exit 1
  fi
done

PGDATA="${PGDATA:-$PREFIX/var/lib/postgresql}"
PGLOG="${PGLOG:-$PREFIX/var/log/postgresql.log}"
mkdir -p "$PGDATA" "$(dirname "$PGLOG")"

if [[ ! -s "$PGDATA/PG_VERSION" ]]; then
  echo "Initializing PostgreSQL cluster at $PGDATA"
  initdb "$PGDATA"
fi

if ! pg_ctl -D "$PGDATA" status >/dev/null 2>&1; then
  echo "Starting local PostgreSQL..."
  pg_ctl -D "$PGDATA" -l "$PGLOG" start
else
  echo "PostgreSQL is already running."
fi

ensure_database() {
  local role="$1"
  local database="$2"

  if [[ "$(psql -d postgres -Atqc "SELECT 1 FROM pg_roles WHERE rolname='$role'")" != "1" ]]; then
    echo
    echo "Create PostgreSQL login role: $role"
    createuser --pwprompt --no-superuser --no-createdb --no-createrole "$role"
  else
    echo "Role $role already exists; keeping its current password."
  fi

  if [[ "$(psql -d postgres -Atqc "SELECT 1 FROM pg_database WHERE datname='$database'")" != "1" ]]; then
    createdb --owner="$role" "$database"
    echo "Created database $database."
  else
    echo "Database $database already exists; leaving its data untouched."
  fi
}

ensure_database "mega_bot" "mega_bot"
ensure_database "world_war" "world_war"

echo
echo "Done. PostgreSQL data directory: $PGDATA"
echo "MEGA BOT URL: postgresql://mega_bot:YOUR_PASSWORD@127.0.0.1:5432/mega_bot"
echo "WORLD WAR URL: postgresql://world_war:YOUR_PASSWORD@127.0.0.1:5432/world_war"
echo "Replace YOUR_PASSWORD in each project's private .env file. Never commit .env."
