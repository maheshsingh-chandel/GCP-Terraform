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

resource "google_storage_bucket" "source" {
  name                        = "${var.project_id}-${local.name}-source-${random_id.suffix.hex}"
  location                    = var.region
  uniform_bucket_level_access = true
  public_access_prevention    = "enforced"
  labels                      = local.labels
}

data "archive_file" "function" {
  type        = "zip"
  source_dir  = "${path.module}/function"
  output_path = "${path.module}/build/function.zip"
}

resource "google_storage_bucket_object" "function" {
  name   = "function-${data.archive_file.function.output_md5}.zip"
  bucket = google_storage_bucket.source.name
  source = data.archive_file.function.output_path
}

resource "google_firestore_database" "this" {
  name        = "(default)"
  location_id = var.region
  type        = "FIRESTORE_NATIVE"
}

resource "google_service_account" "function" {
  account_id   = "${local.name}-fn"
  display_name = "Serverless API function"
}

resource "google_project_iam_member" "function_firestore" {
  project = var.project_id
  role    = "roles/datastore.user"
  member  = "serviceAccount:${google_service_account.function.email}"
}

resource "google_cloudfunctions2_function" "api" {
  name     = local.name
  location = var.region
  labels   = local.labels

  build_config {
    runtime     = "nodejs20"
    entry_point = "handler"

    source {
      storage_source {
        bucket = google_storage_bucket.source.name
        object = google_storage_bucket_object.function.name
      }
    }
  }

  service_config {
    max_instance_count    = 20
    min_instance_count    = 0
    available_memory      = "256M"
    timeout_seconds       = 30
    service_account_email = google_service_account.function.email

    environment_variables = {
      PROJECT_ID = var.project_id
    }
  }

  depends_on = [google_project_iam_member.function_firestore]
}

resource "google_service_account" "gateway" {
  account_id   = "${local.name}-gw"
  display_name = "API Gateway invoker"
}

resource "google_cloud_run_service_iam_member" "gateway_invoker" {
  location = var.region
  service  = google_cloudfunctions2_function.api.service_config[0].service
  role     = "roles/run.invoker"
  member   = "serviceAccount:${google_service_account.gateway.email}"
}

resource "google_api_gateway_api" "this" {
  provider = google-beta
  api_id   = replace(local.name, "-", "")
}

provider "google-beta" {
  project = var.project_id
  region  = var.region
}

resource "google_api_gateway_api_config" "this" {
  provider      = google-beta
  api           = google_api_gateway_api.this.api_id
  api_config_id = "${replace(local.name, "-", "")}-config"

  openapi_documents {
    document {
      path = "openapi.yaml"
      contents = base64encode(templatefile("${path.module}/openapi.yaml", {
        title        = local.name
        function_url = google_cloudfunctions2_function.api.service_config[0].uri
      }))
    }
  }

  gateway_config {
    backend_config {
      google_service_account = google_service_account.gateway.email
    }
  }

  lifecycle {
    create_before_destroy = true
  }
}

resource "google_api_gateway_gateway" "this" {
  provider   = google-beta
  gateway_id = replace(local.name, "-", "")
  api_config = google_api_gateway_api_config.this.id
  region     = var.region
}
