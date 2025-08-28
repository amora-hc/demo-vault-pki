#!/usr/bin/env bash
set -o pipefail

export VAULT_ADDR=http://127.0.0.1:8200
export VAULT_TOKEN=$(cat vault-init.json | jq -r '.root_token')

# Setup Server Intermediate CA
vault secrets enable -path=pki_server_int pki
vault secrets tune -max-lease-ttl=5m pki_server_int
# Generate CSR
vault write -format=json pki_server_int/intermediate/generate/internal \
  common_name="server.vault.com" | jq -r '.data.csr' > certs/server_int.csr
# Sign CSR with Root CA
vault write -format=json pki/root/sign-intermediate csr=@certs/server_int.csr \
  format=pem_bundle \
  ttl="43800h" | jq -r '.data.certificate' > certs/server_int.crt
# Set signed certificate
vault write pki_server_int/intermediate/set-signed \
  certificate=@certs/server_int.crt
sleep 3

# Setup Client Intermediate CA
vault secrets enable -path=pki_client_int pki
vault secrets tune -max-lease-ttl=43800h pki_client_int
sleep 3
# Generate CSR
vault write -format=json pki_client_int/intermediate/generate/internal \
  common_name="client.vault.com" | jq -r '.data.csr' > certs/client_int.csr
# Sign CSR with Root CA
vault write -format=json pki/root/sign-intermediate csr=@certs/client_int.csr \
  format=pem_bundle \
  ttl="43800h" | jq -r '.data.certificate' > certs/client_int.crt
# Set signed certificate
vault write pki_client_int/intermediate/set-signed \
  certificate=@certs/client_int.crt
sleep 3