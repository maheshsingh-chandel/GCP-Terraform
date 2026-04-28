# GCP Security Notes

- Use Workload Identity Federation for GitHub Actions instead of JSON keys.
- Keep Cloud SQL private through private service networking.
- Use dedicated service accounts per workload.
- Restrict GKE control-plane access in hardened environments.
- Keep Cloud Storage public access prevention enabled.
- Use Cloud Audit Logs and SCC findings as operational inputs.
- Use Secret Manager for runtime secrets and never commit `terraform.tfvars`.

## Policy-as-Code

The `policies/terraform.rego` file contains starter OPA rules for Terraform plan validation.

```powershell
terraform plan -out tfplan
terraform show -json tfplan > tfplan.json
conftest test tfplan.json -p policies
```
