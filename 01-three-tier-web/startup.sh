#!/bin/bash
set -euxo pipefail

apt-get update
apt-get install -y nginx

cat >/var/www/html/index.html <<HTML
<!doctype html>
<html>
  <head><title>GCP Three Tier Web</title></head>
  <body>
    <h1>GCP Three Tier Web</h1>
    <p>Cloud SQL private IP: ${db_host}</p>
    <p>Memorystore private IP: ${redis_host}</p>
  </body>
</html>
HTML

systemctl enable nginx
systemctl restart nginx
