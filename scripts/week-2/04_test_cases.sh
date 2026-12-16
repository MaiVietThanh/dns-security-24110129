#!/usr/bin/env bash
# Chạy trên EC2 client: TC2, TC4, TC5 và kiểm tra tên miền bình thường.
#   bash 04_test_cases.sh 172.31.x.x
# Kết quả mong đợi ghi bên cạnh; so với log trên dns-fw: sudo grep 'rpz: applied' /var/log/unbound/unbound.log
DNSFW_IP=${1:?"Cach dung: bash 04_test_cases.sh <IP private cua dns-fw>"}
q() { echo; echo "\$ dig $*"; dig "$@" +noall +comments +answer | grep -E 'status|IN'; }
echo "Thoi gian: $(date '+%F %T %Z') | may: $(hostname -I)"

echo "### TC0 - binh thuong: amazon.com -> NOERROR, co IP that"
q amazon.com
echo "### TC0b - allowlist: www.example.net -> NOERROR, co IP (du *.example.net bi chan)"
q www.example.net
echo "### TC2 - blocklist: example.net va a.example.net -> NXDOMAIN"
q example.net
q a.example.net
echo "### TC3 (thu truoc) - threat-feed: example.org A/AAAA -> NOERROR, khong co ban ghi"
q example.org
q example.org AAAA
echo "### TC4 - policy: facebook.com -> IP cua dns-fw ($DNSFW_IP), HTTP ra trang chan"
q facebook.com
curl -s --max-time 5 http://facebook.com/ | grep -o '<h1>.*</h1>'
echo "### TC5 - watchlist: wikipedia.org -> NOERROR, IP that (chi ghi log ALERT)"
q wikipedia.org
echo "### Hoi thang dns-fw (khong qua systemd-resolved)"
q @"$DNSFW_IP" example.net
