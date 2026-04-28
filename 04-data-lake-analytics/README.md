# GCP Data Lake and Analytics

Deploys Pub/Sub ingestion, encrypted Cloud Storage raw and curated zones, a Dataflow streaming job scaffold, and BigQuery analytics tables suitable for Looker Studio dashboards.

Production notes:

- Override `dataflow_template_path` with the exact Google-provided or custom Flex Template used by your pipeline.
- Add Dataplex/Data Catalog governance if your organization uses formal lake zones and policies.
- BigQuery table deletion protection is enabled.
