#!/bin/sh

set -xe

# Setup Server Intermediate CA
vault secrets enable -path=pki_server_int pki
vault secrets tune -max-lease-ttl=43800h pki_server_int
echo "Create certificate request for intermediate CA..."
sleep 2
# Generate CSR
vault write -field=csr pki_server_int/intermediate/generate/internal \
  common_name="server.vault.com" > /tmp/certs/server_int.csr
# Sign CSR with Root CA
echo "Signing intermediate CA certificate request for CN=server.vault.com..."
sleep 2
vault write -field=certificate pki/root/sign-intermediate csr=@/tmp/certs/server_int.csr \
  format=pem_bundle \
  ttl="43800h" > /tmp/certs/server_int.crt
# Set signed certificate
vault write pki_server_int/intermediate/set-signed \
  certificate=@/tmp/certs/server_int.crt
sleep 3

# Setup Client Intermediate CA
vault secrets enable -path=pki_client_int pki
vault secrets tune -max-lease-ttl=43800h pki_client_int
sleep 3
echo "Create certificate request for intermediate CA..."
sleep 2
# Generate CSR
vault write -field=csr pki_client_int/intermediate/generate/internal \
  common_name="client.vault.com" > /tmp/certs/client_int.csr
# Sign CSR with Root CA
echo "Signing intermediate CA certificate request for CN=client.vault.com..."
sleep 2
vault write -field=certificate pki/root/sign-intermediate csr=@/tmp/certs/client_int.csr \
  format=pem_bundle \
  ttl="43800h" > /tmp/certs/client_int.crt
# Set signed certificate
vault write pki_client_int/intermediate/set-signed \
  certificate=@/tmp/certs/client_int.crt
sleep 3