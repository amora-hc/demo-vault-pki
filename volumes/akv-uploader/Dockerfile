FROM debian:bookworm-slim

# Install dependencies for Azure CLI and tools
RUN apt-get update && apt-get install -y \
    curl \
    apt-transport-https \
    lsb-release \
    gnupg \
    openssl \
    bash \
    inotify-tools \
  && rm -rf /var/lib/apt/lists/*

# Add Microsoft package signing key and repo
RUN curl -sL https://packages.microsoft.com/keys/microsoft.asc | gpg --dearmor > microsoft.gpg && \
    install -o root -g root -m 644 microsoft.gpg /usr/share/keyrings/ && \
    echo "deb [arch=amd64 signed-by=/usr/share/keyrings/microsoft.gpg] https://packages.microsoft.com/repos/azure-cli/ $(lsb_release -cs) main" > /etc/apt/sources.list.d/azure-cli.list && \
    rm microsoft.gpg

# Install Azure CLI
RUN apt-get update && apt-get install -y azure-cli && rm -rf /var/lib/apt/lists/*

COPY upload-cert.sh /usr/local/bin/upload-cert.sh
RUN chmod +x /usr/local/bin/upload-cert.sh

CMD ["sh", "-c", "while true; do inotifywait -e create,moved_to,close_write /certs && sleep 3 && /usr/local/bin/upload-cert.sh; done"]

