#!/bin/sh

set -xe

vault auth enable kubernetes

vault write auth/kubernetes/config \
  kubernetes_host="https://$KUBERNETES_PORT_443_TCP_ADDR:443"

vault write auth/kubernetes/role/nginx-role \
  bound_service_account_names=nginx-service-account \
  bound_service_account_namespaces=default \
  policies=nginx-policy \
  ttl=1h


vault policy write nginx-policy - <<EOF
path "kv/data/certs/*" {
  capabilities = ["create", "update"]
}
path "pki_short/issue/nginx" {
  capabilities = ["update"]
}
path "auth/token/lookup-self" {
  capabilities = ["read"]
}
EOF

vault secrets enable -version=2 -path=kv kv
