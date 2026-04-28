# GCP Remote State

Create a dedicated state bucket, enable versioning, and restrict access to CI/CD and platform administrators.

```hcl
terraform {
  backend "gcs" {
    bucket = "REPLACE_WITH_STATE_BUCKET"
    prefix = "gcp/STACK_NAME"
  }
}
```

Recommended bucket controls:

- Uniform bucket-level access.
- Public access prevention.
- Object versioning.
- CMEK if required by policy.
