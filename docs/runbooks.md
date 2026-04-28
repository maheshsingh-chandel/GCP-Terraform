# GCP Runbooks

## DR Failover

1. Confirm primary region failure.
2. Promote the Cloud SQL read replica if write traffic must move.
3. Increase standby backend capacity scaler or MIG size.
4. Validate the global load balancer routes to healthy backends.
5. Run application smoke tests and monitor error rate.

## Restore Cloud SQL

1. Select point-in-time recovery target.
2. Restore to a new Cloud SQL instance.
3. Validate data and application compatibility.
4. Cut over application configuration.

## Pub/Sub Backlog

1. Check oldest unacked message age.
2. Scale subscribers or Dataflow workers.
3. Inspect dead-letter topic.
4. Replay after fixing consumer defects.
