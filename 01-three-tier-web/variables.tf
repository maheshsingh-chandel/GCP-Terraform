variable "project_id" {
  description = "GCP project ID."
  type        = string
}

variable "region" {
  description = "Primary GCP region."
  type        = string
  default     = "us-central1"
}

variable "zones" {
  description = "Zones used by the managed instance group."
  type        = list(string)
  default     = ["us-central1-a", "us-central1-b"]
}

variable "project_name" {
  description = "Resource name prefix."
  type        = string
  default     = "three-tier-web"
}

variable "environment" {
  description = "Environment name."
  type        = string
  default     = "prod"
}

variable "database_user" {
  description = "Cloud SQL application user."
  type        = string
  default     = "appuser"
}
