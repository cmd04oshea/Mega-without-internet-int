# Local PostgreSQL on Android / Termux

MEGA BOT already uses PostgreSQL through `asyncpg`. On startup,
`Database.connect()` creates missing tables and applies the lightweight
schema upgrades in `mega_bot/database.py`. You do not need Railway for a
single-device setup.

## 1. Install PostgreSQL in Termux

```bash
pkg update
pkg install postgresql
```

## 2. Initialize the local PostgreSQL server and databases

From the repository root, run:

```bash
bash scripts/setup_termux_postgres.sh
```

The script creates two separate local databases for the two bots:
- user/database `mega_bot` / database `mega_bot`
- user/database `world_war` / database `world_war`

It asks you to set a password for each database user. Use letters and numbers
only so the password can be placed in a PostgreSQL URL without URL-encoding.
Keep both passwords private.

PostgreSQL data is stored under Termux's private app storage at
`$PREFIX/var/lib/postgresql`. It is not stored in this Git repository and
will remain there when the bot or Termux session is closed. Do not delete this
directory.

## 3. Configure MEGA BOT

```bash
cp .env.example .env
nano .env
```

Set:
- `BOT_TOKEN`: your Bale bot token
- `DATABASE_URL`: `postgresql://mega_bot:YOUR_PASSWORD@127.0.0.1:5432/mega_bot`

Use the password you created for the `mega_bot` database user. Do not commit
`.env` or send its contents in chat.

## 4. Start PostgreSQL and the bot

Whenever PostgreSQL is not already running:

```bash
pg_ctl -D "$PREFIX/var/lib/postgresql" -l "$PREFIX/var/log/postgresql.log" start
```

Then install the Python requirements and start the bot:

```bash
pip install -r requirements.txt
python main.py
```

The database is local to this device: `127.0.0.1` is not reachable from other
devices. The PostgreSQL cluster, not the cloned source folder, stores the
actual user, group, settings, moderation, and game data.

## Existing Railway data

This setup creates an empty local database. It does not download or delete
existing Railway data. Importing an existing database requires a separate
PostgreSQL dump/restore operation.
