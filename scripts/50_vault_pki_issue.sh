#!/usr/bin/env bash
set -o pipefail

export VAULT_ADDR=http://127.0.0.1:8200
export VAULT_TOKEN=$(cat vault-init.json | jq -r '.root_token')

# Create role for Server certificate issuance
echo "Creating PKI server CA role..."
sleep 2
vault write pki_server_int/roles/server \
  allowed_domains="server.vault.com" \
  allow_subdomains=true \
  max_ttl="72h"
sleep 2
# Generate certificate
echo "Generating certificate for CN=app.server.vault.com..."
sleep 2
vault write pki_server_int/issue/server \
  common_name=app.server.vault.com
sleep 2

# Create role for Client certificate issuance
echo "Creating PKI client CA role..."
sleep 2
vault write pki_client_int/roles/client \
  allowed_domains="client.vault.com" \
  allow_subdomains=true \
  max_ttl="72h"
sleep 2
# Generate certificate
echo "Generating certificate for CN=app.client.vault.com..."
sleep 2
vault write pki_client_int/issue/client \
  common_name=app.client.vault.com
sleep 2
