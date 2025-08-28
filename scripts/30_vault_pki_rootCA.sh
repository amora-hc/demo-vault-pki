#!/usr/bin/env bash
set -o pipefail

export VAULT_ADDR=http://127.0.0.1:8200
export VAULT_TOKEN=$(cat vault-init.json | jq -r '.root_token')

# Enable and Configure PKI Engine for Root CA
vault secrets enable pki
vault secrets tune -max-lease-ttl=87600h pki
sleep 3
vault write -field=certificate pki/root/generate/internal \
  common_name="MyOrg Root CA" \
  ttl=87600h > certs/root_ca.crt
sleep 3

# Configure URLs
vault write pki/config/urls \
  issuing_certificates="http://vault:8200/v1/pki/ca" \
  crl_distribution_points="http://vault:8200/v1/pki/crl"
sleep 3
