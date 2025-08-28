{{ with secret "pki_server_int/issue/server" "common_name=server.local" "ttl=60s" }}
{{ .Data.private_key }}
{{ end }}
