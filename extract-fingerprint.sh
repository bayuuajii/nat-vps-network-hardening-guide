#!/bin/bash
# Extract SHA-256 Fingerprint from Cloudflare Origin Certificate
# This is used for pinnedPeerCertSha256 in v2rayNG/Xray

CERT_PATH="/root/cert/vpn/fullchain.pem"

if [ ! -f "$CERT_PATH" ]; then
    echo "Error: Certificate not found at $CERT_PATH"
    echo "Please create the file and paste your Cloudflare Origin Certificate inside."
    exit 1
fi

echo "Extracting SHA-256 Fingerprint..."
openssl x509 -in "$CERT_PATH" -noout -fingerprint -sha256 | sed 's/^.*=//'

echo "Copy the output above and paste it into 'pinnedPeerCertSha256' in your v2rayNG app."
