output "cluster_name" {
  description = "GKE cluster name."
  value       = google_container_cluster.this.name
}

output "artifact_repositories" {
  description = "Artifact Registry repositories."
  value       = { for name, repo in google_artifact_registry_repository.service : name => repo.name }
}

output "events_topic" {
  description = "Domain events Pub/Sub topic."
  value       = google_pubsub_topic.events.name
}
