#!/bin/bash

KEY_VAULT_NAME="VaultKeyVault"
CERT_NAME="vault-issued-cert"

CERT_FILE="/certs/server.crt"
KEY_FILE="/certs/server.key"

# Combine cert and key into a PFX (PKCS#12) file (Azure Key Vault expects PFX)
openssl pkcs12 -export -out /tmp/cert.pfx -inkey "$KEY_FILE" -in "$CERT_FILE" -passout pass:""

# Import the PFX cert into Azure Key Vault
az keyvault certificate import --vault-name "$KEY_VAULT_NAME" --name "$CERT_NAME" --file /tmp/cert.pfx
