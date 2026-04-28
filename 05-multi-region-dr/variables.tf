variable "project_id" {
  description = "GCP project ID."
  type        = string
}

variable "primary_region" {
  description = "Primary GCP region."
  type        = string
  default     = "us-central1"
}

variable "secondary_region" {
  description = "Secondary GCP region."
  type        = string
  default     = "us-east1"
}

variable "project_name" {
  description = "Resource name prefix."
  type        = string
  default     = "multi-region-dr"
}

variable "environment" {
  description = "Environment name."
  type        = string
  default     = "prod"
}

variable "dns_zone_name" {
  description = "Optional existing Cloud DNS managed zone name."
  type        = string
  default     = ""
}

variable "dns_name" {
  description = "Optional DNS record name, such as app.example.com."
  type        = string
  default     = ""
}
