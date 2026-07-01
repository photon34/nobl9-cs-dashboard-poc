# Architecture Notes

## Local proof of concept

```text
+------------------+       +------------------+       +------------------+
| Go collector     | ----> | Postgres          | ----> | Grafana          |
| simulated source |       | local analytics   |       | local dashboard  |
+------------------+       +------------------+       +------------------+
```

The collector is intentionally simple. It proves that the dashboard needs two types of tables:

1. **Current usage table** for the latest Customer Success usage cards.
2. **Snapshot table** for growth and trend charts.

## Production version

```text
+-----------------------------+
| slobd read replica / source |
+--------------+--------------+
               |
               v
+-----------------------------+
| Snowflake raw/staging       |
+--------------+--------------+
               |
               v
+-----------------------------+
| Snowflake modeled views     |
| current usage + snapshots   |
+--------------+--------------+
               |
               v
+-----------------------------+
| Grafana Snowflake datasource|
+--------------+--------------+
               |
               v
+-----------------------------+
| Customer Success dashboard  |
+-----------------------------+
```

## Why snapshots matter

If `resource_usage` only contains the latest state, Grafana can show current usage but cannot show historical growth. To show rate of growth, SLO Unit consumption trends, or 7/30 day changes, the data model needs a recurring snapshot table.

Recommended grain:

```text
snapshot_date + organization_id
```

For higher precision, use:

```text
snapshot_time + organization_id
```

## Dashboard sections

1. Executive summary: total SLO Units, SLOs, organizations, contract utilization.
2. Trends: SLO Units over time, contract utilization over time.
3. Organization breakdown: top organizations and current usage table.
4. Product usage: integrations used and feature activity.
5. Operations: collector/data freshness.
