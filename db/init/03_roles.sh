#!/bin/sh
# Create the role the agents connect as. It can read Chinook and nothing else:
# no writes, no DDL, and every statement is cancelled after 5 seconds.
set -eu

psql -v ON_ERROR_STOP=1 -U "$POSTGRES_USER" -d chinook \
  -v agent_password="$READONLY_AGENT_PASSWORD" <<'SQL'
CREATE ROLE readonly_agent LOGIN PASSWORD :'agent_password';

REVOKE ALL ON DATABASE chinook FROM PUBLIC;
REVOKE CONNECT ON DATABASE postgres FROM PUBLIC;
GRANT CONNECT ON DATABASE chinook TO readonly_agent;
GRANT USAGE ON SCHEMA public TO readonly_agent;
GRANT SELECT ON ALL TABLES IN SCHEMA public TO readonly_agent;

ALTER ROLE readonly_agent SET default_transaction_read_only = on;
ALTER ROLE readonly_agent SET statement_timeout = '5s';
SQL
