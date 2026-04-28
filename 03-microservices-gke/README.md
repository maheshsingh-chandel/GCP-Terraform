# GCP Microservices on GKE

Deploys a private-node GKE cluster, Artifact Registry repositories for `orders`, `users`, and `payments`, Firestore databases per service, and Pub/Sub topic/subscription infrastructure with dead-letter topics.

Production notes:

- Workload Identity is enabled for pod-level GCP access.
- Application manifests and image build pipelines are intentionally left to service teams.
- Restrict the public control-plane endpoint for hardened environments.
