package terraform.guardrails

deny[msg] {
  resource := input.resource_changes[_]
  resource.type == "google_sql_database_instance"
  resource.change.after.settings[0].ip_configuration[0].ipv4_enabled == true
  msg := sprintf("Cloud SQL public IPv4 must be disabled: %s", [resource.address])
}

deny[msg] {
  resource := input.resource_changes[_]
  resource.type == "google_storage_bucket"
  resource.change.after.public_access_prevention != "enforced"
  msg := sprintf("Cloud Storage public access prevention must be enforced: %s", [resource.address])
}

deny[msg] {
  resource := input.resource_changes[_]
  labels := object.get(resource.change.after, "labels", {})
  not labels["environment"]
  msg := sprintf("Resource is missing environment label: %s", [resource.address])
}
