#!/usr/bin/env bash
set -o pipefail

export VAULT_ADDR=http://127.0.0.1:8200
export VAULT_TOKEN=$(cat vault-init.json | jq -r '.root_token')

vault auth enable approle

vault write auth/approle/role/my-role \
    token_type=batch \
    secret_id_ttl=10m \
    token_ttl=20m \
    token_max_ttl=30m \
    policies="pki-issue"

vault policy write pki-issue ./policies/pki-issue.hcl

vault secrets enable -path=pki_shortttl pki 
vault secrets tune -max-lease-ttl=72h pki_shortttl
vault write -field=certificate pki_shortttl/root/generate/internal \
  common_name="demo.local" \
  ttl=72h > certs/root_ca.crt
vault write pki_shortttl/roles/demo \
  allowed_domains="demo.local" \
  allow_subdomains=true \
  max_ttl="3m"
 
vault read -field=role_id auth/approle/role/my-role/role-id
vault write -field=secret_id -f auth/approle/role/my-role/secret-id
