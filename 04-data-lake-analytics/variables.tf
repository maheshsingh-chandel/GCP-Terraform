variable "project_id" {
  description = "GCP project ID."
  type        = string
}

variable "region" {
  description = "GCP region."
  type        = string
  default     = "us-central1"
}

variable "project_name" {
  description = "Resource name prefix."
  type        = string
  default     = "data-lake-analytics"
}

variable "environment" {
  description = "Environment name."
  type        = string
  default     = "prod"
}

variable "dataflow_template_path" {
  description = "Dataflow template for Pub/Sub to GCS. Override with a vetted Google-provided or custom template."
  type        = string
  default     = "gs://dataflow-templates/latest/Cloud_PubSub_to_GCS_Text"
}
