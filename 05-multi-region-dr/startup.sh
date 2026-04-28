#!/bin/bash
set -euxo pipefail

apt-get update
apt-get install -y nginx

cat >/var/www/html/index.html <<HTML
<!doctype html>
<html>
  <head><title>GCP Multi-region DR</title></head>
  <body>
    <h1>GCP Multi-region DR</h1>
    <p>Region: ${region}</p>
    <p>Role: ${role}</p>
  </body>
</html>
HTML

systemctl enable nginx
systemctl restart nginx
