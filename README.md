# Nobl9 Customer Success Dashboard POC

Local proof of concept using Docker, Go, Postgres, and Grafana.

This POC intentionally uses **fake data**. Postgres is a local stand-in for Snowflake. The real production flow would replace Postgres with Snowflake tables or views.

## Architecture

```text
Go collector + seeded fake data -> Postgres -> Grafana dashboard
```

## Run

```bash
cd nobl9-cs-dashboard-poc
docker compose down -v
docker compose build --no-cache
docker compose up
```

Open Grafana:

```text
http://localhost:3000
admin / admin
```

Dashboard path:

```text
Dashboards -> Nobl9 POC -> Nobl9 Customer Success Dashboard POC
```

## Check data from terminal

Open a second terminal in the project folder:

```bash
docker compose ps

docker exec -it nobl9-cs-postgres psql -U nobl9 -d cs_dashboard -c "SELECT COUNT(*) FROM organizations;"
docker exec -it nobl9-cs-postgres psql -U nobl9 -d cs_dashboard -c "SELECT COUNT(*) FROM resource_usage_current;"
docker exec -it nobl9-cs-postgres psql -U nobl9 -d cs_dashboard -c "SELECT COUNT(*) FROM customer_resource_usage_snapshots;"
```

Expected: organizations = 7, current usage = 7, snapshots > 100.

## Services

- Grafana: http://localhost:3000
- Collector health: http://localhost:8080/healthz
- Postgres: localhost:5432

Postgres credentials:

```text
Database: cs_dashboard
User: nobl9
Password: nobl9
```

## What this proves

- Customer Success dashboard can be built in Grafana.
- Usage metrics can be queried from a SQL database.
- Current usage and historical snapshots should be modeled separately.
- Organization filter works for customer-specific views.
- Later, Postgres can be replaced by Snowflake with similar SQL queries.
