locals {
  name = "${var.project_name}-${var.environment}"
}

resource "random_id" "suffix" {
  byte_length = 4
}

resource "random_password" "db" {
  length  = 24
  special = true
}

resource "google_compute_network" "this" {
  name                    = local.name
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "primary" {
  name          = "${local.name}-primary"
  region        = var.primary_region
  network       = google_compute_network.this.id
  ip_cidr_range = "10.50.0.0/20"
}

resource "google_compute_subnetwork" "secondary" {
  provider      = google.secondary
  name          = "${local.name}-secondary"
  region        = var.secondary_region
  network       = google_compute_network.this.id
  ip_cidr_range = "10.60.0.0/20"
}

resource "google_compute_firewall" "health_checks" {
  name    = "${local.name}-health-checks"
  network = google_compute_network.this.name

  allow {
    protocol = "tcp"
    ports    = ["80"]
  }

  source_ranges = ["130.211.0.0/22", "35.191.0.0/16"]
  target_tags   = [local.name]
}

resource "google_compute_instance_template" "primary" {
  name_prefix  = "${local.name}-primary-"
  machine_type = "e2-medium"
  tags         = [local.name]

  disk {
    source_image = "projects/debian-cloud/global/images/family/debian-12"
    auto_delete  = true
    boot         = true
  }

  network_interface {
    subnetwork = google_compute_subnetwork.primary.id
  }

  metadata_startup_script = templatefile("${path.module}/startup.sh", {
    region = var.primary_region
    role   = "primary"
  })

  lifecycle {
    create_before_destroy = true
  }
}

resource "google_compute_instance_template" "secondary" {
  provider     = google.secondary
  name_prefix  = "${local.name}-secondary-"
  machine_type = "e2-medium"
  tags         = [local.name]

  disk {
    source_image = "projects/debian-cloud/global/images/family/debian-12"
    auto_delete  = true
    boot         = true
  }

  network_interface {
    subnetwork = google_compute_subnetwork.secondary.id
  }

  metadata_startup_script = templatefile("${path.module}/startup.sh", {
    region = var.secondary_region
    role   = "standby"
  })

  lifecycle {
    create_before_destroy = true
  }
}

resource "google_compute_health_check" "http" {
  name = local.name

  http_health_check {
    port = 80
  }
}

resource "google_compute_region_instance_group_manager" "primary" {
  name               = "${local.name}-primary"
  region             = var.primary_region
  base_instance_name = "${local.name}-primary"
  target_size        = 2

  version {
    instance_template = google_compute_instance_template.primary.id
  }

  named_port {
    name = "http"
    port = 80
  }
}

resource "google_compute_region_instance_group_manager" "secondary" {
  provider           = google.secondary
  name               = "${local.name}-secondary"
  region             = var.secondary_region
  base_instance_name = "${local.name}-secondary"
  target_size        = 1

  version {
    instance_template = google_compute_instance_template.secondary.id
  }

  named_port {
    name = "http"
    port = 80
  }
}

resource "google_compute_backend_service" "global" {
  name                  = local.name
  protocol              = "HTTP"
  port_name             = "http"
  load_balancing_scheme = "EXTERNAL_MANAGED"
  health_checks         = [google_compute_health_check.http.id]

  backend {
    group           = google_compute_region_instance_group_manager.primary.instance_group
    balancing_mode  = "UTILIZATION"
    capacity_scaler = 1.0
  }

  backend {
    group           = google_compute_region_instance_group_manager.secondary.instance_group
    balancing_mode  = "UTILIZATION"
    capacity_scaler = 0.0
  }
}

resource "google_compute_url_map" "this" {
  name            = local.name
  default_service = google_compute_backend_service.global.id
}

resource "google_compute_target_http_proxy" "this" {
  name    = local.name
  url_map = google_compute_url_map.this.id
}

resource "google_compute_global_forwarding_rule" "http" {
  name                  = local.name
  target                = google_compute_target_http_proxy.this.id
  port_range            = "80"
  load_balancing_scheme = "EXTERNAL_MANAGED"
}

resource "google_dns_record_set" "app" {
  count        = var.dns_zone_name != "" && var.dns_name != "" ? 1 : 0
  managed_zone = var.dns_zone_name
  name         = "${var.dns_name}."
  type         = "A"
  ttl          = 60
  rrdatas      = [google_compute_global_forwarding_rule.http.ip_address]
}

resource "google_compute_global_address" "private_services" {
  name          = "${local.name}-private-services"
  purpose       = "VPC_PEERING"
  address_type  = "INTERNAL"
  prefix_length = 16
  network       = google_compute_network.this.id
}

resource "google_service_networking_connection" "private_services" {
  network                 = google_compute_network.this.id
  service                 = "servicenetworking.googleapis.com"
  reserved_peering_ranges = [google_compute_global_address.private_services.name]
}

resource "google_sql_database_instance" "primary" {
  name                = "${local.name}-primary"
  database_version    = "MYSQL_8_0"
  region              = var.primary_region
  deletion_protection = true

  settings {
    tier              = "db-custom-2-7680"
    availability_type = "REGIONAL"

    backup_configuration {
      enabled            = true
      binary_log_enabled = true
    }

    ip_configuration {
      ipv4_enabled    = false
      private_network = google_compute_network.this.id
    }
  }

  root_password = random_password.db.result
  depends_on    = [google_service_networking_connection.private_services]
}

resource "google_sql_database_instance" "replica" {
  provider             = google.secondary
  name                 = "${local.name}-replica"
  database_version     = "MYSQL_8_0"
  region               = var.secondary_region
  deletion_protection  = true
  master_instance_name = google_sql_database_instance.primary.name

  replica_configuration {
    failover_target = false
  }

  settings {
    tier = "db-custom-2-7680"

    ip_configuration {
      ipv4_enabled    = false
      private_network = google_compute_network.this.id
    }
  }
}

resource "google_storage_bucket" "primary" {
  name                        = "${var.project_id}-${local.name}-primary-${random_id.suffix.hex}"
  location                    = var.primary_region
  uniform_bucket_level_access = true
  public_access_prevention    = "enforced"

  versioning {
    enabled = true
  }
}

resource "google_storage_bucket" "replica" {
  provider                    = google.secondary
  name                        = "${var.project_id}-${local.name}-replica-${random_id.suffix.hex}"
  location                    = var.secondary_region
  uniform_bucket_level_access = true
  public_access_prevention    = "enforced"

  versioning {
    enabled = true
  }
}
