locals {
  name     = "${var.project_name}-${var.environment}"
  services = toset(["orders", "users", "payments"])
}

resource "google_compute_network" "this" {
  name                    = local.name
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "gke" {
  name          = local.name
  region        = var.region
  network       = google_compute_network.this.id
  ip_cidr_range = "10.30.0.0/20"

  secondary_ip_range {
    range_name    = "pods"
    ip_cidr_range = "10.31.0.0/16"
  }

  secondary_ip_range {
    range_name    = "services"
    ip_cidr_range = "10.32.0.0/20"
  }
}

resource "google_compute_router" "this" {
  name    = local.name
  region  = var.region
  network = google_compute_network.this.id
}

resource "google_compute_router_nat" "this" {
  name                               = local.name
  router                             = google_compute_router.this.name
  region                             = var.region
  nat_ip_allocate_option             = "AUTO_ONLY"
  source_subnetwork_ip_ranges_to_nat = "ALL_SUBNETWORKS_ALL_IP_RANGES"
}

resource "google_service_account" "nodes" {
  account_id   = "${local.name}-nodes"
  display_name = "GKE node service account"
}

resource "google_container_cluster" "this" {
  name     = local.name
  location = var.region

  network    = google_compute_network.this.id
  subnetwork = google_compute_subnetwork.gke.id

  remove_default_node_pool = true
  initial_node_count       = 1
  deletion_protection      = true

  ip_allocation_policy {
    cluster_secondary_range_name  = "pods"
    services_secondary_range_name = "services"
  }

  private_cluster_config {
    enable_private_nodes    = true
    enable_private_endpoint = false
    master_ipv4_cidr_block  = "172.16.0.0/28"
  }

  release_channel {
    channel = "REGULAR"
  }

  workload_identity_config {
    workload_pool = "${var.project_id}.svc.id.goog"
  }

  logging_service    = "logging.googleapis.com/kubernetes"
  monitoring_service = "monitoring.googleapis.com/kubernetes"
}

resource "google_container_node_pool" "default" {
  name     = "default"
  location = var.region
  cluster  = google_container_cluster.this.name

  autoscaling {
    min_node_count = 2
    max_node_count = 6
  }

  node_config {
    machine_type    = "e2-standard-2"
    service_account = google_service_account.nodes.email
    oauth_scopes    = ["https://www.googleapis.com/auth/cloud-platform"]

    shielded_instance_config {
      enable_secure_boot          = true
      enable_integrity_monitoring = true
    }
  }
}

resource "google_artifact_registry_repository" "service" {
  for_each      = local.services
  location      = var.region
  repository_id = each.key
  format        = "DOCKER"
  description   = "Container images for ${each.key}"
}

resource "google_pubsub_topic" "events" {
  name = "${local.name}-domain-events"
}

resource "google_pubsub_subscription" "service" {
  for_each = local.services
  name     = "${local.name}-${each.key}-events"
  topic    = google_pubsub_topic.events.name

  ack_deadline_seconds       = 30
  message_retention_duration = "604800s"

  dead_letter_policy {
    dead_letter_topic     = google_pubsub_topic.dlq[each.key].id
    max_delivery_attempts = 5
  }
}

resource "google_pubsub_topic" "dlq" {
  for_each = local.services
  name     = "${local.name}-${each.key}-dlq"
}

resource "google_firestore_database" "service" {
  for_each    = local.services
  name        = each.key
  location_id = var.region
  type        = "FIRESTORE_NATIVE"
}
