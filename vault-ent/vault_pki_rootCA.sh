#!/bin/sh

set -xe

# Enable and Configure PKI Engine for Root CA
vault secrets enable pki
vault secrets tune -max-lease-ttl=87600h pki
sleep 3

# Ensure the target directory exists
mkdir -p /tmp/certs || true

# Generate root CA certificate
vault write -field=certificate pki/root/generate/internal \
  common_name="MyOrg Root CA" \
  ttl=87600h > /tmp/certs/root_ca.crt
sleep 3

# Configure URLs
vault write pki/config/urls \
  issuing_certificates="http://vault.vault.svc.cluster.local:8200/v1/pki/ca" \
  crl_distribution_points="http://vault.vault.svc.cluster.local:8200/v1/pki/crl"
sleep 3
