# NAT VPS Network Hardening Guide: Building a Robust VLESS+gRPC VPN

This repository documents the technical journey and troubleshooting steps taken to deploy a highly secure, private VPN (VLESS + gRPC + TLS) on a NAT-based VPS (IP Sharing) using the 3x-ui panel. 

## The Challenge
Deploying a VPN on a cheap VPS often involves dealing with Network Address Translation (NAT), restrictive firewalls, and strict Xray-core security updates. This guide covers bypassing UI bugs, manipulating SQLite databases, configuring iptables, and implementing TLS Certificate Pinning.

## 1. Initial Setup & NAT Traversal
*   **Installation**: Installed 3x-ui on Debian using SQLite.
*   **NAT Issue**: The VPS did not have a dedicated public IP. It required manual Port Forwarding on the provider's dashboard to expose the panel port.
*   **Credentials Bug**: Randomly generated credentials failed. Resolved by accessing the CLI (`x-ui`) and manually resetting the username/password and disabling 2FA.

## 2. Bypassing 3x-ui v3.12.0 UI Bug (SQLite Hijack)
*   **The Bug**: The 3x-ui v3.12.0 UI failed to save clients. The "Add Client" button was missing, and JSON injections in the "Advanced" tab were ignored (showing `0 0` clients).
*   **The Fix**: Bypassed the UI entirely by injecting the client (UUID and Email) directly into the SQLite database via CLI.
*   *Check the `scripts` folder for the exact SQLite command used.*

## 3. TLS Implementation & Cloudflare Certificates
*   **Security Requirement**: Xray-core rejects unencrypted VLESS (Security: none) on public IPs.
*   **Certificate**: Generated a 15-year Cloudflare Origin Certificate.
*   **3x-ui Path Bug**: The "Path" mode in 3x-ui failed to read the certificate. Solved by using "Content" mode and pasting the raw `.pem` and `key` text directly into the panel.

## 4. The Boss Fight: Routing & NAT Masquerading
Even when the VPN showed "Connected", there was no internet. The following network hardening was applied:
1.  **IP Forwarding**: Enabled `net.ipv4.ip_forward=1`.
2.  **NAT Masquerading**: Added `iptables` rules to masquerade traffic out of the `eth0` interface.
3.  **MTU Clamping**: Applied `TCPMSS --clamp-mss-to-pmtu` to prevent packet fragmentation on the NAT network.
4.  **Reverse Path Filtering**: Disabled `rp_filter` to prevent the NAT server from dropping return packets.
5.  **Xray Routing**: Forced Xray outbound to use the VPS local IP (`sendThrough`) and changed routing rules from `block` to `allow` for `geoip:private`.

## 5. Port Blocking & Xray Certificate Pinning
*   **Port Block**: The provider silently blocked port `8443`. Switched to `443`, but the provider NAT mapped it to a random public port (`30012`).
*   **allowInsecure Deprecation**: Modern Xray/v2rayNG blocks `allowInsecure`. We extracted the Cloudflare SSL SHA-256 Fingerprint via `openssl` and applied it to `pinnedPeerCertSha256` in the client app.

## Conclusion
Successfully built a fully functional, unlimited, and secure private VPN on a restrictive NAT VPS.
