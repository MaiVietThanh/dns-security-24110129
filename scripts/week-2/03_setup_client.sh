#!/usr/bin/env bash
# Trỏ DNS của EC2 client về dns-fw (chạy bằng root trên client):
#   sudo bash 03_setup_client.sh 172.31.x.x
set -euo pipefail
DNSFW_IP=${1:?"Cach dung: sudo bash 03_setup_client.sh <IP private cua dns-fw>"}
dnf install -y bind-utils >/dev/null
mkdir -p /etc/systemd/resolved.conf.d
cat > /etc/systemd/resolved.conf.d/dnsfw.conf <<CONF
[Resolve]
DNS=$DNSFW_IP
# "~." = mọi tên miền đều hỏi DNS ở trên, không dùng DNS do DHCP cấp
Domains=~.
CONF
systemctl restart systemd-resolved
resolvectl status | sed -n '1,12p'
