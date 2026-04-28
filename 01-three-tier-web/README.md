# GCP Three-Tier Web

Deploys Cloud CDN with global HTTP load balancing, a regional managed instance group, private Cloud SQL for MySQL, and Memorystore Redis.

Production notes:

- Add HTTPS certificates and DNS for public use.
- Cloud SQL deletion protection and regional HA are enabled.
- Instances have no external IPs and use Cloud NAT for outbound access.
