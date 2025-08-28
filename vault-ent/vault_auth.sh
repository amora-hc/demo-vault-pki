#!/bin/sh

set -xe

vault auth enable kubernetes

vault write auth/kubernetes/config \
  kubernetes_host="https://$KUBERNETES_PORT_443_TCP_ADDR:443"

vault policy write nginx-policy - <<EOF
path "pki_short/issue/nginx" {
  capabilities = ["update"]
}
EOF

vault write auth/kubernetes/role/nginx-role \
  bound_service_account_names=nginx-service-account \
  bound_service_account_namespaces=default \
  policies=nginx-policy \
  ttl=1h
  