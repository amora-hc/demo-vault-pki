terraform {
  required_providers {
    vault = {
      source  = "hashicorp/vault"
      version = "~> 4.4.0"
    }
  }
}

provider "vault" {
  address = "http://vault:8200"
  token   = var.vault_token
}

variable "vault_token" {
  type      = string
  sensitive = true
}

########################
# ROOT CA
########################

resource "vault_mount" "pki_root" {
  path        = "pki"
  type        = "pki"
  max_lease_ttl_seconds = 87600 * 3600
}

resource "vault_pki_secret_backend_root_cert" "root_ca" {
  backend     = vault_mount.pki_root.path
  type        = "internal"
  common_name = "MyOrg Root CA"
  ttl         = "87600h"
}

resource "vault_pki_secret_backend_config_urls" "root_urls" {
  backend = vault_mount.pki_root.path
  issuing_certificates    = ["http://vault:8200/v1/pki/ca"]
  crl_distribution_points = ["http://vault:8200/v1/pki/crl"]
}

########################
# SERVER INTERMEDIATE CA
########################

resource "vault_mount" "pki_server_int" {
  path        = "pki_server_int"
  type        = "pki"
  max_lease_ttl_seconds = 43800 * 3600
}

resource "vault_pki_secret_backend_intermediate_cert_request" "server_int_csr" {
  backend     = vault_mount.pki_server_int.path
  type        = "internal"
  common_name = "server.vault.com"
}

resource "vault_pki_secret_backend_root_sign_intermediate" "server_int_signed" {
  backend     = vault_mount.pki_root.path
  csr         = vault_pki_secret_backend_intermediate_cert_request.server_int_csr.csr
  common_name = "server.vault.com"
  ttl         = "43800h"
  format      = "pem_bundle"
}

resource "vault_pki_secret_backend_intermediate_set_signed" "server_int_cert" {
  backend     = vault_mount.pki_server_int.path
  certificate = vault_pki_secret_backend_root_sign_intermediate.server_int_signed.certificate
}

resource "vault_pki_secret_backend_config_urls" "server_int_urls" {
  backend = vault_mount.pki_server_int.path
  issuing_certificates    = ["http://vault:8200/v1/pki_server_int/ca"]
  crl_distribution_points = ["http://vault:8200/v1/pki_server_int/crl"]
}

resource "vault_pki_secret_backend_role" "server_role" {
  backend          = vault_mount.pki_server_int.path
  name             = "server"
  allowed_domains  = ["server.vault.com"]
  allow_subdomains = true
  max_ttl          = "72h"
}

########################
# CLIENT INTERMEDIATE CA
########################

resource "vault_mount" "pki_client_int" {
  path        = "pki_client_int"
  type        = "pki"
  max_lease_ttl_seconds = 43800 * 3600
}

resource "vault_pki_secret_backend_intermediate_cert_request" "client_int_csr" {
  backend     = vault_mount.pki_client_int.path
  type        = "internal"
  common_name = "client.vault.com"
}

resource "vault_pki_secret_backend_root_sign_intermediate" "client_int_signed" {
  backend     = vault_mount.pki_root.path
  csr         = vault_pki_secret_backend_intermediate_cert_request.client_int_csr.csr
  common_name = "client.vault.com"
  ttl         = "43800h"
  format      = "pem_bundle"
}

resource "vault_pki_secret_backend_intermediate_set_signed" "client_int_cert" {
  backend     = vault_mount.pki_client_int.path
  certificate = vault_pki_secret_backend_root_sign_intermediate.client_int_signed.certificate
}

resource "vault_pki_secret_backend_config_urls" "client_int_urls" {
  backend = vault_mount.pki_client_int.path
  issuing_certificates    = ["http://vault:8200/v1/pki_client_int/ca"]
  crl_distribution_points = ["http://vault:8200/v1/pki_client_int/crl"]
}

resource "vault_pki_secret_backend_role" "client_role" {
  backend          = vault_mount.pki_client_int.path
  name             = "client"
  allowed_domains  = ["client.vault.com"]
  allow_subdomains = true
  max_ttl          = "72h"
}

########################
# Output certs to files
########################

resource "local_file" "root_ca_crt" {
  filename = "${path.module}/certs/root_ca.crt"
  content  = vault_pki_secret_backend_root_cert.root_ca.certificate
}

resource "local_file" "server_int_crt" {
  filename = "${path.module}/certs/server_int.crt"
  content  = vault_pki_secret_backend_root_sign_intermediate.server_int_signed.certificate
}

resource "local_file" "client_int_crt" {
  filename = "${path.module}/certs/client_int.crt"
  content  = vault_pki_secret_backend_root_sign_intermediate.client_int_signed.certificate
}
