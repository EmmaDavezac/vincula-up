#!/usr/bin/env bash

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
CERT_DIR="${1:-$REPO_ROOT/nginx/certs}"
mkdir -p "$CERT_DIR"
chmod 700 "$CERT_DIR"

required_files=(ca.key ca.crt server.key server.crt)
existing_files=0
complete=true
for file in "${required_files[@]}"; do
  if [[ -f "$CERT_DIR/$file" ]]; then
    ((existing_files += 1))
  else
    complete=false
  fi
done

if [[ "$complete" == true ]]; then
  echo "Ya existen certificados TLS en $CERT_DIR; no se modificaron."
  exit 0
fi

if [[ "$existing_files" -gt 0 ]]; then
  echo "ERROR: hay certificados parciales en $CERT_DIR. Respaldalos o eliminá los archivos TLS antes de regenerar." >&2
  exit 1
fi

umask 077
openssl genrsa -out "$CERT_DIR/ca.key" 3072
openssl req -x509 -new -nodes -key "$CERT_DIR/ca.key" -sha256 -days 825 \
  -out "$CERT_DIR/ca.crt" -subj "/CN=VinculaUP-CA" \
  -addext "basicConstraints=critical,CA:TRUE" \
  -addext "keyUsage=critical,keyCertSign,cRLSign"

openssl genrsa -out "$CERT_DIR/server.key" 3072
openssl req -new -key "$CERT_DIR/server.key" -out "$CERT_DIR/server.csr" \
  -subj "/CN=vincula-up.local/O=VinculaUP Dev/C=AR"
openssl x509 -req -in "$CERT_DIR/server.csr" -CA "$CERT_DIR/ca.crt" \
  -CAkey "$CERT_DIR/ca.key" -CAcreateserial -out "$CERT_DIR/server.crt" \
  -days 825 -sha256 \
  -extfile <(printf 'subjectAltName=DNS:vincula-up.local,DNS:localhost,IP:127.0.0.1\nbasicConstraints=CA:FALSE\nkeyUsage=digitalSignature,keyEncipherment\nextendedKeyUsage=serverAuth\n')

chmod 600 "$CERT_DIR/ca.key" "$CERT_DIR/server.key"
chmod 644 "$CERT_DIR/ca.crt" "$CERT_DIR/server.crt" "$CERT_DIR/server.csr" "$CERT_DIR/ca.srl"
echo "Certificados TLS locales generados en $CERT_DIR. La CA no fue importada."