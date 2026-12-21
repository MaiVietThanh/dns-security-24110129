#!/usr/bin/env python3
"""Sinh file threat-feed.rpz từ danh sách URLhaus (dạng hostfile) và danh sách bổ sung.

    python3 gen_threat_feed.py --hostfile urlhaus.txt --extra threat-extra.txt \
        --allow allowlist.rpz --out threat-feed.rpz

- Lấy tên miền ở cột 2 của hostfile ("127.0.0.1  evil.example"), hoặc mỗi dòng 1 tên miền.
- Bỏ địa chỉ IP, tên không hợp lệ, trùng lặp.
- Bỏ tên nằm trong allowlist (trùng hẳn, hoặc là tên con của mục "*.x" / "x" trong allowlist).
- Mỗi tên miền ghi 1 dòng "ten CNAME *." = trả NOERROR không bản ghi (NODATA), giống DNS Firewall BLOCK NODATA.
Chỉ dùng thư viện chuẩn của Python.
"""
import argparse, datetime as dt, ipaddress, re, sys

LABEL = re.compile(r"^(?!-)[a-z0-9-]{1,63}(?<!-)$")


def valid(name):
    if len(name) > 253 or "." not in name:
        return False
    try:
        ipaddress.ip_address(name)
        return False
    except ValueError:
        pass
    return all(LABEL.match(p) for p in name.split("."))


def read_names(path):
    names = []
    if not path:
        return names
    for line in open(path, encoding="utf-8", errors="replace"):
        line = line.split("#", 1)[0].strip()
        if not line:
            continue
        parts = line.split()
        name = parts[1] if len(parts) >= 2 else parts[0]
        names.append(name.lower().rstrip("."))
    return names


def read_allow(path):
    allow = set()
    if not path:
        return allow
    for line in open(path, encoding="utf-8"):
        line = line.split(";", 1)[0].strip()
        if not line or line[0] in "$@" or " SOA " in f" {line} " or " NS " in f" {line} ":
            continue
        name = line.split()[0].lower().rstrip(".")
        allow.add(name[2:] if name.startswith("*.") else name)
    return allow


def allowed(name, allow):
    parts = name.split(".")
    return any(".".join(parts[i:]) in allow for i in range(len(parts)))


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--hostfile")
    ap.add_argument("--extra")
    ap.add_argument("--allow")
    ap.add_argument("--out", required=True)
    ap.add_argument("--max", type=int, default=50000, help="giới hạn số tên để Unbound không tốn RAM")
    a = ap.parse_args()

    feed, extra = read_names(a.hostfile), read_names(a.extra)
    allow = read_allow(a.allow)
    seen, out, bad, skipped = set(), [], 0, 0
    for name in extra + feed:                       # danh sách bổ sung được ưu tiên giữ khi chạm giới hạn
        if name in seen:
            continue
        seen.add(name)
        if not valid(name):
            bad += 1
            continue
        if allowed(name, allow):
            skipped += 1
            continue
        out.append(name)
    out = out[: a.max]

    serial = dt.datetime.now(dt.timezone.utc).strftime("%Y%m%d%H")
    with open(a.out, "w") as f:
        f.write(f"; threat-feed.rpz - sinh tu dong luc {dt.datetime.now(dt.timezone.utc):%Y-%m-%d %H:%M} UTC\n")
        f.write("; Nguon: URLhaus hostfile + lists/threat-extra.txt. Hanh dong: CNAME *. = NODATA\n")
        f.write("$TTL 300\n")
        f.write(f"@ SOA localhost. root.localhost. {serial} 3600 600 86400 300\n")
        f.write("  NS  localhost.\n")
        for name in out:
            f.write(f"{name} CNAME *.\n")
    print(f"URLhaus: {len(feed)} ten, bo sung: {len(extra)} ten, khong hop le/IP: {bad}, "
          f"trung allowlist: {skipped}, ghi ra: {len(out)} ten (serial {serial})")
    return 0 if out else 1


if __name__ == "__main__":
    sys.exit(main())
