# GCP Cost Notes

Major cost drivers:

- GKE nodes and load balancers.
- Cloud SQL regional HA.
- Memorystore Standard HA.
- Dataflow streaming workers.
- BigQuery storage and query volume.
- Cross-region DR resources.

Optimization ideas:

- Use serverless API patterns for spiky or idle workloads.
- Downsize dev Cloud SQL and Redis tiers.
- Add budgets and alert thresholds.
- Partition and cluster BigQuery tables.
- Stop Dataflow jobs in non-prod when not needed.
