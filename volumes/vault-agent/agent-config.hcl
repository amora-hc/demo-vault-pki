auto_auth {
  method "approle" {
    mount_path = "auth/approle"
    config = {
      role_id_file_path = "/vault/agent/role_id"
      secret_id_file_path = "/vault/agent/secret_id"
      remove_secret_id_file_after_reading = false
    }
  }
  sink "file" {
    config = {
      path = "/vault/agent/token"
    }
  }
}

cache {
  use_auto_auth_token = true
}

listener "tcp" {
  address     = "127.0.0.1:8100"
  tls_disable = true
}

template {
  source      = "/vault/agent/templates/cert.tpl"
  destination = "/certs/cert-bundle.crt"
  error_on_missing_key = false
}

template {
  source      = "/vault/agent/templates/server-cert.tpl"
  destination = "/certs/server.crt"
  error_on_missing_key = false
}

template {
  source      = "/vault/agent/templates/server-key.tpl"
  destination = "/certs/server.key"
  error_on_missing_key = false
}

template {
  source      = "/vault/agent/templates/ca-cert.tpl"
  destination = "/certs/ca.crt"
  error_on_missing_key = false
}