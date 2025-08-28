#!/bin/sh

set -xe

vault write -f sys/activation-flags/secrets-sync/activate

vault write sys/sync/destinations/azure-kv/akv \
    key_vault_uri="https://vaultkeyvault20250811.vault.azure.net/" \
    client_id="$client_id" \
    client_secret="$client_secret" \
    tenant_id="$tenant_id"

vault write sys/sync/destinations/azure-kv/akv/associations/set \
    mount='kv' \
    secret_name='data/certs/nginx'
