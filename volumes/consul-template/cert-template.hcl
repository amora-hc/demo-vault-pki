template {
  source      = "/templates/{{identity}}.tpl"
  destination = "/tmp/certs/{{identity}}.pem"

  command     = "/scripts/upload-to-akv.sh {{identity}} /tmp/certs/{{identity}}.pem"
  exec_timeout = "10s"

  perms = "0600"
}
