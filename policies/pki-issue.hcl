# policies/pki-issue.hcl
path "pki_shortttl/issue/*" {
  capabilities = ["read","create", "update"]
}

path "pki_shortttl/cert/ca" {
  capabilities = ["read", "list"]
}

path "pki_shortttl/ca_chain" {
  capabilities = ["read"]
}

path "pki_shortttl/crl" {
  capabilities = ["read"]
}

# For Vault UI or Vault Agent internal mount info requests
path "sys/internal/ui/mounts/pki_shortttl/issue/*" {
  capabilities = ["read", "list"]
}

path "sys/internal/ui/mounts/pki_shortttl/*" {
  capabilities = ["read", "list"]
}