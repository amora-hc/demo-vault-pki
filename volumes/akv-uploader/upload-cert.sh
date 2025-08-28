#!/bin/bash
set -e

# Environment variables from docker-compose env section
KEY_VAULT_NAME=${KEY_VAULT_NAME:-"VaultKeyVault"}
CERT_NAME=${CERT_NAME:-"vault-issued-cert"}

CERT_BUNDLE="/certs/cert-bundle.crt"
PFX_FILE="/tmp/cert.pfx"

# Authenticate using Azure CLI service principal
az login --service-principal -u "$AZURE_CLIENT_ID" -p "$AZURE_CLIENT_SECRET" --tenant "$AZURE_TENANT_ID" > /dev/null

awk '
  /-----BEGIN RSA PRIVATE KEY-----/ {flag=1} 
  flag {print} 
  /-----END RSA PRIVATE KEY-----/ {flag=0}
' $CERT_BUNDLE > /tmp/server.key

awk '
  c==0 && /-----BEGIN CERTIFICATE-----/ {flag=1} 
  flag {print} 
  /-----END CERTIFICATE-----/ {flag=0; c++}
' $CERT_BUNDLE > /tmp/server.crt

# Combine cert and key into PFX
openssl pkcs12 -export -out "$PFX_FILE" -inkey /tmp/server.key -in /tmp/server.crt -passout pass:""

# Import into Azure Key Vault
az keyvault certificate import --vault-name "$KEY_VAULT_NAME" --name "$CERT_NAME" --file "$PFX_FILE"

echo "Certificate uploaded to Azure Key Vault: $CERT_NAME"

rm /tmp/server.key /tmp/server.key /tmp/cert.pfx