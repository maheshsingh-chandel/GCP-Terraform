# GCP Serverless API

Deploys API Gateway, Cloud Functions 2nd gen, and Firestore Native mode.

Production notes:

- Add IAM/authentication policies before exposing privileged endpoints.
- The function scales to zero and uses Firestore as the serverless database.
- API Gateway invokes the function through a dedicated service account.
