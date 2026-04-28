# GCP Architecture Diagrams

## Three-Tier Web

```mermaid
flowchart LR
  user["Users"] --> cdn["Cloud CDN"]
  cdn --> glb["Global HTTP Load Balancer"]
  glb --> mig["Regional Managed Instance Group"]
  mig --> redis["Memorystore Redis"]
  mig --> sql["Cloud SQL MySQL"]
```

## Serverless API

```mermaid
flowchart LR
  client["Client"] --> gateway["API Gateway"]
  gateway --> fn["Cloud Functions 2nd gen"]
  fn --> firestore["Firestore"]
```

## Microservices on GKE

```mermaid
flowchart LR
  ingress["Ingress"] --> gke["GKE services"]
  gke --> ar["Artifact Registry"]
  gke --> fs["Firestore per service"]
  gke --> pubsub["Pub/Sub events"]
```

## Data Lake / Analytics

```mermaid
flowchart LR
  producers["Producers"] --> pubsub["Pub/Sub"]
  pubsub --> dataflow["Dataflow"]
  dataflow --> raw["GCS raw"]
  raw --> curated["GCS curated"]
  curated --> bq["BigQuery"]
  bq --> looker["Looker Studio"]
```

## Multi-Region DR

```mermaid
flowchart LR
  users["Users"] --> glb["Global Load Balancer"]
  glb --> primary["Primary MIG"]
  glb -. failover .-> standby["Standby MIG"]
  primary --> sql["Cloud SQL primary"]
  sql --> replica["Cloud SQL cross-region replica"]
```
