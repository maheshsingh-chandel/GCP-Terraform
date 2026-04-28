output "load_balancer_ip" {
  description = "Global HTTP load balancer IP."
  value       = google_compute_global_forwarding_rule.http.ip_address
}

output "cloud_sql_private_ip" {
  description = "Cloud SQL private IP."
  value       = google_sql_database_instance.this.private_ip_address
}

output "redis_host" {
  description = "Memorystore Redis host."
  value       = google_redis_instance.this.host
}
