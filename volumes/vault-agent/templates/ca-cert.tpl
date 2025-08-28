{{ with pkiCert "pki_shortttl/issue/demo" "common_name=nginx.demo.local" }}
{{ .Data.CA }}
{{ end }}