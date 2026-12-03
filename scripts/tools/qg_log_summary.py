#!/usr/bin/env python3
"""Summarise a Quellmoor Connect portal log: error counts per minute and the first time each error type appears.

Usage: python3 scripts/tools/qg_log_summary.py logs/QG_Portal_Logs_March12.log
Quellmoor Group (fictional) - training repository. Read-only: it only reads the file you give it.
"""
import collections
import re
import sys

LINE = re.compile(r"^(\d{4}-\d{2}-\d{2}T\d{2}:\d{2}):\d{2}\.\d{3}Z (\w+)\s+\[([\w-]+)\]")


def error_type(line):
    if "too many connections" in line:
        return "db-pool: too many connections"
    if " 503 " in line:
        return "http: 503"
    if "upstream timeout" in line:
        return "http: upstream timeout"
    return "other error"


def main(path):
    per_minute = collections.Counter()
    first_seen = {}
    with open(path, encoding="utf-8") as fh:
        for line in fh:
            m = LINE.match(line)
            if not m or m.group(2) != "ERROR":
                continue
            minute = m.group(1)
            kind = error_type(line)
            per_minute[minute] += 1
            first_seen.setdefault(kind, line[:24])
    print("First occurrence of each error type:")
    for kind, ts in sorted(first_seen.items(), key=lambda kv: kv[1]):
        print(f"  {ts}  {kind}")
    print("Errors per minute (busiest 10):")
    for minute, n in per_minute.most_common(10):
        print(f"  {minute}  {n}")
    return 0


if __name__ == "__main__":
    if len(sys.argv) != 2:
        print(__doc__)
        sys.exit(2)
    sys.exit(main(sys.argv[1]))
