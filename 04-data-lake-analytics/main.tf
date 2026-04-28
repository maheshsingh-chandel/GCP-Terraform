locals {
  name = "${var.project_name}-${var.environment}"
  labels = {
    project     = var.project_name
    environment = var.environment
    managed_by  = "terraform"
  }
}

resource "random_id" "suffix" {
  byte_length = 4
}

resource "google_kms_key_ring" "lake" {
  name     = replace(local.name, "-", "_")
  location = var.region
}

resource "google_kms_crypto_key" "lake" {
  name            = "lake"
  key_ring        = google_kms_key_ring.lake.id
  rotation_period = "7776000s"
}

resource "google_storage_bucket" "raw" {
  name                        = "${var.project_id}-${local.name}-raw-${random_id.suffix.hex}"
  location                    = var.region
  uniform_bucket_level_access = true
  public_access_prevention    = "enforced"
  labels                      = local.labels

  versioning {
    enabled = true
  }

  encryption {
    default_kms_key_name = google_kms_crypto_key.lake.id
  }
}

resource "google_storage_bucket" "curated" {
  name                        = "${var.project_id}-${local.name}-curated-${random_id.suffix.hex}"
  location                    = var.region
  uniform_bucket_level_access = true
  public_access_prevention    = "enforced"
  labels                      = local.labels

  versioning {
    enabled = true
  }

  encryption {
    default_kms_key_name = google_kms_crypto_key.lake.id
  }
}

resource "google_storage_bucket" "dataflow" {
  name                        = "${var.project_id}-${local.name}-dataflow-${random_id.suffix.hex}"
  location                    = var.region
  uniform_bucket_level_access = true
  public_access_prevention    = "enforced"
  labels                      = local.labels

  encryption {
    default_kms_key_name = google_kms_crypto_key.lake.id
  }
}

resource "google_pubsub_topic" "events" {
  name         = "${local.name}-events"
  kms_key_name = google_kms_crypto_key.lake.id
}

resource "google_bigquery_dataset" "lake" {
  dataset_id                 = replace(local.name, "-", "_")
  location                   = var.region
  delete_contents_on_destroy = false
  labels                     = local.labels
}

resource "google_bigquery_table" "events" {
  dataset_id          = google_bigquery_dataset.lake.dataset_id
  table_id            = "events"
  deletion_protection = true

  time_partitioning {
    type  = "DAY"
    field = "event_timestamp"
  }

  schema = jsonencode([
    { name = "event_id", type = "STRING", mode = "REQUIRED" },
    { name = "event_type", type = "STRING", mode = "NULLABLE" },
    { name = "event_timestamp", type = "TIMESTAMP", mode = "REQUIRED" },
    { name = "payload", type = "JSON", mode = "NULLABLE" }
  ])
}

resource "google_service_account" "dataflow" {
  account_id   = "${local.name}-df"
  display_name = "Dataflow lake pipeline"
}

resource "google_project_iam_member" "dataflow_worker" {
  project = var.project_id
  role    = "roles/dataflow.worker"
  member  = "serviceAccount:${google_service_account.dataflow.email}"
}

resource "google_project_iam_member" "dataflow_pubsub" {
  project = var.project_id
  role    = "roles/pubsub.subscriber"
  member  = "serviceAccount:${google_service_account.dataflow.email}"
}

resource "google_storage_bucket_iam_member" "dataflow_raw" {
  bucket = google_storage_bucket.raw.name
  role   = "roles/storage.objectAdmin"
  member = "serviceAccount:${google_service_account.dataflow.email}"
}

resource "google_storage_bucket_iam_member" "dataflow_temp" {
  bucket = google_storage_bucket.dataflow.name
  role   = "roles/storage.objectAdmin"
  member = "serviceAccount:${google_service_account.dataflow.email}"
}

resource "google_dataflow_job" "pubsub_to_gcs" {
  name                  = "${local.name}-pubsub-to-gcs"
  region                = var.region
  template_gcs_path     = var.dataflow_template_path
  temp_gcs_location     = "gs://${google_storage_bucket.dataflow.name}/temp"
  service_account_email = google_service_account.dataflow.email

  parameters = {
    inputSubscription    = google_pubsub_subscription.events.id
    outputDirectory      = "gs://${google_storage_bucket.raw.name}/events/"
    outputFilenamePrefix = "events"
  }

  depends_on = [
    google_project_iam_member.dataflow_worker,
    google_project_iam_member.dataflow_pubsub,
    google_storage_bucket_iam_member.dataflow_raw,
    google_storage_bucket_iam_member.dataflow_temp
  ]
}

resource "google_pubsub_subscription" "events" {
  name  = "${local.name}-dataflow"
  topic = google_pubsub_topic.events.name
}
