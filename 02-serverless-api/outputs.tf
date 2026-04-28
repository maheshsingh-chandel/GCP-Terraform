output "api_gateway_url" {
  description = "API Gateway default hostname."
  value       = google_api_gateway_gateway.this.default_hostname
}

output "function_uri" {
  description = "Underlying Cloud Function URI."
  value       = google_cloudfunctions2_function.api.service_config[0].uri
}
