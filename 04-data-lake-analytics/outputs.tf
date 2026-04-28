output "raw_bucket" {
  description = "Raw data bucket."
  value       = google_storage_bucket.raw.name
}

output "curated_bucket" {
  description = "Curated data bucket."
  value       = google_storage_bucket.curated.name
}

output "dataflow_bucket" {
  description = "Dataflow temporary bucket."
  value       = google_storage_bucket.dataflow.name
}

output "events_topic" {
  description = "Pub/Sub event topic."
  value       = google_pubsub_topic.events.name
}

output "bigquery_dataset" {
  description = "BigQuery dataset for analytics."
  value       = google_bigquery_dataset.lake.dataset_id
}

output "looker_studio_hint" {
  description = "Connect Looker Studio to this BigQuery dataset for dashboards."
  value       = google_bigquery_dataset.lake.dataset_id
}
