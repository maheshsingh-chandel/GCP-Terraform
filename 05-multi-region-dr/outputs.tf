output "global_load_balancer_ip" {
  description = "Global external load balancer IP."
  value       = google_compute_global_forwarding_rule.http.ip_address
}

output "primary_sql_connection_name" {
  description = "Primary Cloud SQL connection name."
  value       = google_sql_database_instance.primary.connection_name
}

output "replica_sql_connection_name" {
  description = "Cross-region Cloud SQL replica connection name."
  value       = google_sql_database_instance.replica.connection_name
}

output "primary_bucket" {
  description = "Primary regional bucket."
  value       = google_storage_bucket.primary.name
}

output "replica_bucket" {
  description = "Secondary regional bucket."
  value       = google_storage_bucket.replica.name
}
