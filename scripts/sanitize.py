#!/usr/bin/env python3
"""Pseudonymise les identifiants dans exports-raw/ et ecrit le resultat dans exports/.

Usage : python3 scripts/sanitize.py            (traite tout le depot)
Les GUID, e-mails et IPv4 publiques sont remplaces de facon coherente
(un meme identifiant garde le meme pseudonyme dans tous les fichiers).
"""
import ipaddress
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
GUID = re.compile(r"\b[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}\b")
EMAIL = re.compile(r"\b[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}\b")
IPV4 = re.compile(r"\b(?:\d{1,3}\.){3}\d{1,3}\b")
EXTS = {".json", ".md", ".txt", ".kql", ".yml", ".yaml", ".csv", ".tf"}

guids, emails, ips = {}, {}, {}


def sub_guid(m):
    g = m.group(0).lower()
    if g.startswith("00000000-0000-0000-0000-"):
        return g
    return guids.setdefault(g, "00000000-0000-0000-0000-%012d" % (len(guids) + 1))


def sub_email(m):
    e = m.group(0).lower()
    if e.endswith("@example.com"):
        return e
    return emails.setdefault(e, "user%d@example.com" % (len(emails) + 1))


def sub_ip(m):
    s = m.group(0)
    try:
        ip = ipaddress.ip_address(s)
    except ValueError:
        return s
    if ip.is_private or ip.is_loopback or ip.is_link_local or ip.is_unspecified or ip.is_reserved:
        return s
    if s.startswith(("203.0.113.", "198.51.100.", "192.0.2.")):
        return s
    return ips.setdefault(s, "203.0.113.%d" % (len(ips) % 254 + 1))


def clean(text):
    text = GUID.sub(sub_guid, text)
    text = EMAIL.sub(sub_email, text)
    return IPV4.sub(sub_ip, text)


def main():
    count = 0
    for dirpath, dirs, files in os.walk(ROOT):
        if "/.git" in dirpath or "/exports/" in dirpath + "/":
            continue
        if os.path.basename(dirpath) != "exports-raw" and "exports-raw" not in dirpath.split(os.sep):
            continue
        for f in files:
            if os.path.splitext(f)[1].lower() not in EXTS:
                continue
            src = os.path.join(dirpath, f)
            rel = os.path.relpath(src, os.path.join(ROOT, "exports-raw"))
            # exports-raw/<dossier-etape>/<fichier> -> <dossier-etape>/exports/<fichier>
            parts = rel.split(os.sep)
            dst = os.path.join(ROOT, parts[0], "exports", *parts[1:])
            os.makedirs(os.path.dirname(dst), exist_ok=True)
            with open(src, encoding="utf-8", errors="replace") as fh:
                data = fh.read()
            with open(dst, "w", encoding="utf-8") as fh:
                fh.write(clean(data))
            count += 1
            print("ok :", os.path.relpath(dst, ROOT))
    print("%d fichier(s) traite(s) ; %d GUID, %d e-mails, %d IP remplaces" % (count, len(guids), len(emails), len(ips)))


if __name__ == "__main__":
    sys.exit(main())
