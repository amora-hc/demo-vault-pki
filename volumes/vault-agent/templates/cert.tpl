{{ with pkiCert "pki_shortttl/issue/demo" "common_name=nginx.demo.local"  }}
{{ .Data.Key }}
{{ .Data.Cert }}
{{ .Data.CA }}
{{ end }}