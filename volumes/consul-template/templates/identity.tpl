{{ with secret "pki_ca_teamA/issue/web-app" "common_name=web01.app.internal" "ttl=24h" }}
{{ .Data.certificate }}
{{ .Data.issuing_ca }}
{{ .Data.private_key }}
{{ end }}
