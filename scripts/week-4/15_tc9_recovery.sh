#!/usr/bin/env bash
# TC9: Unbound bị dừng đột ngột thì có tự chạy lại không, mất bao lâu (chạy trên dns-fw bằng sudo).
#   sudo bash 15_tc9_recovery.sh         # đo với cấu hình hiện tại
#   sudo bash 15_tc9_recovery.sh --fix   # thêm systemd Restart=on-failure rồi đo lại
set -uo pipefail
if [ "${1:-}" = "--fix" ]; then
  mkdir -p /etc/systemd/system/unbound.service.d
  printf '[Service]\nRestart=on-failure\nRestartSec=2\n' > /etc/systemd/system/unbound.service.d/restart.conf
  systemctl daemon-reload
  echo "Da them /etc/systemd/system/unbound.service.d/restart.conf"
fi
echo "Cau hinh Restart hien tai: $(systemctl show unbound -p Restart --value)"
dig @127.0.0.1 +time=1 +tries=1 amazon.com | grep -o 'status: [A-Z]*'
pid=$(systemctl show unbound -p MainPID --value)
echo "TC9 bat dau $(date -u '+%T') UTC: kill -9 Unbound (PID $pid)"
kill -9 "$pid"; t0=$(date +%s.%N)
for i in $(seq 1 60); do
  sleep 0.5
  if dig @127.0.0.1 +time=1 +tries=1 amazon.com 2>/dev/null | grep -q 'status: NOERROR'; then
    awk -v s="$t0" -v e="$(date +%s.%N)" 'BEGIN{printf "DA KHOI PHUC sau %.1f giay\n", e-s}'
    systemctl status unbound --no-pager | head -3; exit 0
  fi
done
echo "KHONG tu khoi phuc sau 30 giay -> client mat DNS (fail-closed). Chay lai voi --fix."
systemctl start unbound
