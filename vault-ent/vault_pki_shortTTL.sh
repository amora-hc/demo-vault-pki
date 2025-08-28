#!/bin/sh

set -xe

vault secrets enable -path=pki_root_short pki
vault secrets tune -max-lease-ttl=87600h pki_root_short

# Ensure the target directory exists
mkdir -p /tmp/certs || true

vault write -field=certificate pki_root_short/root/generate/internal \
    common_name="Short-Lived Root" ttl=87600h > /tmp/certs/short_root.crt

vault secrets enable -path=pki_short pki
vault secrets tune -max-lease-ttl=5m pki_short

vault write -field=csr pki_short/intermediate/generate/internal \
    common_name="Short-Lived Intermediate" \
    ttl=87600h > /tmp/certs/short_int.csr

vault write -field=certificate pki_root_short/root/sign-intermediate \
    csr=@/tmp/certs/short_int.csr \
    format=pem_bundle \
    ttl=87600h \
    max_ttl=5m > /tmp/certs/short_int.crt

vault write pki_short/intermediate/set-signed certificate=@/tmp/certs/short_int.crt

vault write pki_short/roles/nginx \
  allowed_domains="server.vault.com" \
  allow_subdomains=true \
  max_ttl="5m"

vault write pki_short/issue/nginx \
  common_name=nginx.server.vault.com \
  ttl=5m
