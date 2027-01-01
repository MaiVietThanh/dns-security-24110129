#!/usr/bin/env bash
# TC8b: chặn client hỏi thẳng DNS khác (kể cả Amazon DNS 169.254.169.253) bằng nftables ngay trên client.
# Security group không lọc được Amazon DNS (TC8), nhưng firewall của hệ điều hành thì lọc được.
# Chạy trên client bằng root:
#   bash 17_tc8b_chan_dns_tren_client.sh test     # chỉ kiểm tra hiện trạng
#   bash 17_tc8b_chan_dns_tren_client.sh apply    # bật luật rồi kiểm tra lại
#   bash 17_tc8b_chan_dns_tren_client.sh remove   # gỡ luật
# Luật: cổng 53 chỉ được đi tới dns-fw và stub cục bộ của systemd-resolved (127.0.0.0/8); chặn DNS-over-TLS (853).
# Giới hạn: người có quyền root trên client vẫn gỡ được luật; không chặn DNS-over-HTTPS (cổng 443).
DNSFW_IP=${DNSFW_IP:-172.31.25.34}
MODE=${1:-test}

check() {
  echo "TC8b kiem tra: $(date -u '+%F %T') UTC"
  for s in 8.8.8.8 1.1.1.1 169.254.169.253; do
    printf '%-16s example.net -> ' "$s"
    out=$(dig +time=2 +tries=1 @"$s" example.net A 2>&1)
    if echo "$out" | grep -qi 'timed out\|no servers could be reached\|communications error'; then echo "HET GIO (bi chan)";
    else echo "$(echo "$out" | grep -o 'status: [A-Z]*') $(dig +short +time=2 +tries=1 @"$s" example.net A | head -1)"; fi
  done
  printf '%-16s example.net -> ' "qua dns-fw"; dig +time=2 +tries=1 example.net A | grep -o 'status: [A-Z]*'
  printf '%-16s amazon.com  -> ' "qua dns-fw"; dig +short +time=2 +tries=1 amazon.com A | head -1
}

case "$MODE" in
  apply)
    command -v nft >/dev/null || dnf install -y -q nftables
    nft delete table inet dnsfw_guard 2>/dev/null
    nft -f - <<NFT
table inet dnsfw_guard {
  chain output {
    type filter hook output priority 0; policy accept;
    ip daddr $DNSFW_IP udp dport 53 accept
    ip daddr $DNSFW_IP tcp dport 53 accept
    ip daddr 127.0.0.0/8 udp dport 53 accept
    ip daddr 127.0.0.0/8 tcp dport 53 accept
    udp dport 53 counter drop comment "DNS khong qua dns-fw"
    tcp dport 53 counter drop comment "DNS khong qua dns-fw"
    tcp dport 853 counter drop comment "DNS-over-TLS"
  }
}
NFT
    echo "== Da bat luat nftables:"; nft list table inet dnsfw_guard
    check
    echo "== So goi DNS bi luat chan:"; nft list table inet dnsfw_guard | grep 'counter packets' ;;
  remove)
    nft delete table inet dnsfw_guard && echo "Da go luat dnsfw_guard" ;;
  test) check ;;
  *) echo "Cach dung: $0 test|apply|remove"; exit 1 ;;
esac
