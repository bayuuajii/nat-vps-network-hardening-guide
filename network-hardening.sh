#!/bin/bash
# NAT VPS Network Hardening Script
# Run this as root (sudo su)

# 1. Enable IP Forwarding
sysctl -w net.ipv4.ip_forward=1
sysctl -w net.ipv6.conf.all.forwarding=1
echo "net.ipv4.ip_forward = 1" >> /etc/sysctl.conf
echo "net.ipv6.conf.all.forwarding = 1" >> /etc/sysctl.conf

# 2. Disable Reverse Path Filtering (Crucial for NAT)
sysctl -w net.ipv4.conf.all.rp_filter=0
sysctl -w net.ipv4.conf.default.rp_filter=0
sysctl -w net.ipv4.conf.eth0.rp_filter=0

# 3. Setup NAT Masquerading (Replace eth0 if your interface is different)
iptables -t nat -A POSTROUTING -o eth0 -j MASQUERADE

# 4. MTU Clamping to prevent packet fragmentation
iptables -t mangle -A FORWARD -p tcp --tcp-flags SYN,RST SYN -j TCPMSS --clamp-mss-to-pmtu

# 5. Allow Forwarding
iptables -P FORWARD ACCEPT

# 6. Save iptables rules
apt install iptables-persistent -y
netfilter-persistent save

echo "Network hardening applied successfully. Restarting x-ui..."
x-ui restart
