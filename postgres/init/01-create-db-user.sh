
#!/usr/bin/env bash
set -Eeuo pipefail

: "${POSTGRES_DB:?POSTGRES_DB is required}"
: "${POSTGRES_USER:?POSTGRES_USER is required}"
: "${POSTGRES_DB_USER:?POSTGRES_DB_USER is required}"
: "${POSTGRES_DB_PASSWORD:?POSTGRES_DB_PASSWORD is required}"

echo "Initializing Staffwise database user..."

psql \
  --username "$POSTGRES_USER" \
  --dbname "$POSTGRES_DB" \
  --set=ON_ERROR_STOP=1 \
  --set=db_user="$POSTGRES_DB_USER" \
  --set=db_password="$POSTGRES_DB_PASSWORD" \
  <<'SQL'

-- Create application role if it doesn't exist.
SELECT format(
    'CREATE ROLE %I LOGIN PASSWORD %L',
    :'db_user',
    :'db_password'
)
WHERE NOT EXISTS (
    SELECT FROM pg_roles WHERE rolname = :'db_user'
)
\gexec

-- Ensure the password is synchronized on every execution.
SELECT format(
    'ALTER ROLE %I WITH LOGIN PASSWORD %L',
    :'db_user',
    :'db_password'
)
\gexec

-- Allow database connections.
SELECT format(
    'GRANT CONNECT, TEMPORARY ON DATABASE %I TO %I',
    current_database(),
    :'db_user'
)
\gexec

-- Allow full schema management for migrations and seeders.
SELECT format(
    'ALTER SCHEMA public OWNER TO %I',
    :'db_user'
)
\gexec

-- Grant schema access.
SELECT format(
    'GRANT ALL PRIVILEGES ON SCHEMA public TO %I',
    :'db_user'
)
\gexec

-- Existing tables.
SELECT format(
    'GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO %I',
    :'db_user'
)
\gexec

-- Existing sequences.
SELECT format(
    'GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA public TO %I',
    :'db_user'
)
\gexec

-- Existing functions.
SELECT format(
    'GRANT ALL PRIVILEGES ON ALL FUNCTIONS IN SCHEMA public TO %I',
    :'db_user'
)
\gexec

-- Ensure future objects created by the bootstrap user
-- are also accessible to the application user.
SELECT format(
    'ALTER DEFAULT PRIVILEGES FOR ROLE %I IN SCHEMA public
     GRANT ALL PRIVILEGES ON TABLES TO %I',
    current_user,
    :'db_user'
)
\gexec

SELECT format(
    'ALTER DEFAULT PRIVILEGES FOR ROLE %I IN SCHEMA public
     GRANT ALL PRIVILEGES ON SEQUENCES TO %I',
    current_user,
    :'db_user'
)
\gexec

SELECT format(
    'ALTER DEFAULT PRIVILEGES FOR ROLE %I IN SCHEMA public
     GRANT ALL PRIVILEGES ON FUNCTIONS TO %I',
    current_user,
    :'db_user'
)
\gexec

SQL

echo "Staffwise database user initialized successfully."
