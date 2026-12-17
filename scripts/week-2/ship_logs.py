#!/usr/bin/env python3
"""Chuyển log Unbound sang JSON (tên trường giống Route 53 Resolver query log) và đẩy lên S3.

Chạy trên EC2 dns-fw bằng root, cron 5 phút/lần:
    sudo python3 /usr/local/bin/ship_logs.py            # đọc phần log mới, ghi S3
    sudo python3 /usr/local/bin/ship_logs.py --dry-run  # chỉ in 3 bản ghi đầu, không ghi S3, không lưu vị trí
Chỉ dùng thư viện chuẩn của Python; ghi S3 bằng lệnh `aws s3 cp` (quyền của LabRole).

Hai loại dòng log được đọc (định dạng đã kiểm tra với Unbound 1.19, ngày 13/12/2026):
  reply: 172.31.5.6 example.net. A IN NXDOMAIN 0.000000 1 40
  info: rpz: applied [blocklist] example.net. rpz-nxdomain 172.31.5.6@41532 example.net. A IN
"""
import argparse, datetime as dt, gzip, json, os, re, socket, subprocess, sys, tempfile, urllib.request

LOG = "/var/log/unbound/unbound.log"
STATE = "/var/lib/dnsfw/ship_logs.state"          # lưu inode + vị trí đã đọc
BUCKET = os.environ.get("BUCKET", "dnsfw-24110129-logs")
PREFIX = "querylogs"

# zone RPZ -> hành động tương ứng của DNS Firewall
ACTION = {"allowlist": "ALLOW", "blocklist": "BLOCK", "threat-feed": "BLOCK",
          "policy": "BLOCK", "watchlist": "ALERT"}

HEAD = re.compile(r"^(?P<ts>\w{3} +\d+ \d\d:\d\d:\d\d) \S+ (?P<rest>.*)$")
REPLY = re.compile(r"^reply: (?P<ip>\S+) (?P<qname>\S+) (?P<qtype>\S+) (?P<qclass>\S+) "
                   r"(?P<rcode>\S+) (?P<rtime>[\d.]+) (?P<cached>\d) (?P<size>\d+)$")
RPZ = re.compile(r"^info: rpz: applied \[(?P<zone>[^\]]+)\] (?P<trigger>\S+) (?P<action>\S+) "
                 r"(?P<ip>[^@ ]+)@(?P<port>\d+) (?P<qname>\S+) (?P<qtype>\S+) (?P<qclass>\S+)$")


def imds(path):
    """Đọc metadata EC2 (IMDSv2). Không chạy trên EC2 thì trả None."""
    try:
        tok = urllib.request.urlopen(urllib.request.Request(
            "http://169.254.169.254/latest/api/token", method="PUT",
            headers={"X-aws-ec2-metadata-token-ttl-seconds": "60"}), timeout=2).read().decode()
        return urllib.request.urlopen(urllib.request.Request(
            "http://169.254.169.254/latest/" + path,
            headers={"X-aws-ec2-metadata-token": tok}), timeout=2).read().decode()
    except Exception:
        return None


def metadata():
    doc = json.loads(imds("dynamic/instance-identity/document") or "{}")
    mac = imds("meta-data/mac")
    vpc = imds(f"meta-data/network/interfaces/macs/{mac}/vpc-id") if mac else None
    return {"account_id": doc.get("accountId"), "region": doc.get("region", "us-east-1"), "vpc_id": vpc}


def to_iso(ts, now):
    """'Dec 13 15:27:45' (giờ UTC của máy, không có năm) -> '2026-12-13T15:27:45Z'."""
    t = dt.datetime.strptime(f"{now.year} {ts}", "%Y %b %d %H:%M:%S")
    if t > now + dt.timedelta(days=1):              # log tháng 12 đọc vào tháng 1 năm sau
        t = t.replace(year=now.year - 1)
    return t.strftime("%Y-%m-%dT%H:%M:%SZ")


def parse(line, meta, now):
    m = HEAD.match(line.rstrip("\n"))
    if not m:
        return None
    rest = m["rest"]
    rec = {"version": "1.1", **meta, "query_timestamp": to_iso(m["ts"], now)}
    r = REPLY.match(rest)
    if r:
        rec.update(query_name=r["qname"], query_type=r["qtype"], query_class=r["qclass"],
                   rcode=r["rcode"], srcaddr=r["ip"], srcport=None, transport=None,
                   firewall_rule_action=None, firewall_domain_list_id=None,
                   event="reply", rpz_action=None, source="unbound")
        return rec
    r = RPZ.match(rest)
    if r:
        rec.update(query_name=r["qname"], query_type=r["qtype"], query_class=r["qclass"],
                   rcode=None, srcaddr=r["ip"], srcport=r["port"], transport=None,
                   firewall_rule_action=ACTION.get(r["zone"], "UNKNOWN"),
                   firewall_domain_list_id=r["zone"], event="rpz_applied",
                   rpz_action=r["action"].replace("rpz-", ""), source="unbound")
        return rec
    return None


def read_new(path, state_path):
    st = os.stat(path)
    inode, pos = 0, 0
    if os.path.exists(state_path):
        inode, pos = map(int, open(state_path).read().split())
    if inode != st.st_ino or pos > st.st_size:      # file mới hoặc đã bị xoay vòng
        pos = 0
    with open(path, "r", errors="replace") as f:
        f.seek(pos)
        data = f.read()
    # chỉ lấy đến dòng hoàn chỉnh cuối cùng
    end = data.rfind("\n") + 1
    return data[:end].splitlines(), (st.st_ino, pos + len(data[:end].encode("utf-8", "replace")))


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--log", default=LOG)
    ap.add_argument("--state", default=STATE)
    ap.add_argument("--dry-run", action="store_true")
    a = ap.parse_args()

    now = dt.datetime.now(dt.timezone.utc).replace(tzinfo=None)
    meta = metadata()
    lines, newstate = read_new(a.log, a.state)
    by_day = {}
    for ln in lines:
        rec = parse(ln, meta, now)
        if rec:
            by_day.setdefault(rec["query_timestamp"][:10], []).append(rec)
    total = sum(len(v) for v in by_day.values())
    print(f"{len(lines)} dong log moi -> {total} ban ghi JSON")

    if a.dry_run:
        for recs in by_day.values():
            for r in recs[:3]:
                print(json.dumps(r, ensure_ascii=False))
        return

    host = socket.gethostname().split(".")[0]
    stamp = now.strftime("%Y%m%dT%H%M%SZ")
    for day, recs in by_day.items():
        with tempfile.NamedTemporaryFile(suffix=".json.gz", delete=False) as tmp:
            with gzip.open(tmp, "wt", encoding="utf-8") as gz:
                for r in recs:
                    gz.write(json.dumps(r, ensure_ascii=False) + "\n")
        key = f"s3://{BUCKET}/{PREFIX}/dt={day}/{host}-{stamp}.json.gz"
        subprocess.run(["aws", "s3", "cp", tmp.name, key, "--only-show-errors"], check=True)
        os.unlink(tmp.name)
        print(f"  {len(recs)} ban ghi -> {key}")

    os.makedirs(os.path.dirname(a.state), exist_ok=True)   # chỉ lưu vị trí khi đã ghi S3 xong
    with open(a.state, "w") as f:
        f.write(f"{newstate[0]} {newstate[1]}")


if __name__ == "__main__":
    sys.exit(main())
