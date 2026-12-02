#!/bin/sh
# Keep default LAN IP 192.168.1.1 and standard DHCP range
# Enable BBR by default via sysctl
mkdir -p files/etc/sysctl.d
cat << 'EOF' > files/etc/sysctl.d/99-bbr.conf
net.core.default_qdisc=fq_codel
net.ipv4.tcp_congestion_control=bbr
EOF
