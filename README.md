# GCP Terraform Reference Architectures

Each folder is an independent Terraform project. Set `project_id` and authenticate with a principal that can create project-level resources.

Enable required APIs first if your organization does not allow Terraform to enable them automatically:

- Compute Engine
- Cloud SQL Admin
- Cloud Memorystore
- Cloud Functions
- Cloud Run
- API Gateway
- Firestore
- Kubernetes Engine
- Artifact Registry
- Pub/Sub
- Cloud Storage
- Dataflow
- BigQuery
- Cloud DNS

## Production Engineering Add-ons

- GitHub Actions Terraform CI in `.github/workflows/terraform-ci.yml`.
- TFLint, Checkov, and OPA/Rego guardrail examples.
- Architecture diagrams, security notes, cost notes, observability guidance, and runbooks in `docs/`.
- Per-stack `terraform.tfvars.example` files.
- PowerShell task runner at `scripts/tf.ps1`.
