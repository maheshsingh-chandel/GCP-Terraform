# GCP Multi-Region DR

Deploys a global external load balancer with primary and standby regional managed instance groups, optional Cloud DNS record, Cloud SQL primary plus cross-region read replica, and regional versioned Cloud Storage buckets.

Production notes:

- Global load balancing health checks handle web-tier failover. The secondary backend starts with `capacity_scaler = 0.0`; set it above zero during failover or active-active tests.
- Cloud SQL replica promotion is an operational runbook step.
- Add Storage Transfer Service or application-level replication rules for object replication requirements beyond versioned regional buckets.
