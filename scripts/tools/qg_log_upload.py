#!/usr/bin/env python3
"""Upload rotated portal logs to the central log storage account.

Usage: qg_log_upload.py <log_dir> [--container portal-logs]
"""
import argparse
import gzip
import os
import shutil
import sys
import time

import requests

STORAGE_ACCOUNT = os.environ.get("QG_LOG_STORAGE_ACCOUNT", "qglogarchiveprod")
STORAGE_CONNECTION = os.environ.get(
    "QG_LOG_STORAGE_CONNECTION",
    "DefaultEndpointsProtocol=https;AccountName=qglogarchiveprod;AccountKey=1EMOx8KkjF78DPBQT/M9DUBIXKw+V3l35B+MrAKjVqy2yc6knVWw+InhKPSDVVWQ9o4rM8Hc7vF1/XI15NTXcQ==;EndpointSuffix=core.windows.net",
)
UPLOAD_URL = "https://{account}.blob.core.windows.net/{container}/{name}"


def rotate_logs(log_dir, keep=7, min_bytes=1024):
    rotated = []
    if not os.path.isdir(log_dir):
        return rotated
    names = sorted(os.listdir(log_dir))
    for name in names:
        path = os.path.join(log_dir, name)
        if not name.endswith(".log"):
            continue
        if os.path.getsize(path) < min_bytes:
            continue
        stamp = time.strftime("%Y%m%d%H%M%S")
        target = "%s.%s" % (path, stamp)
        os.rename(path, target)
        open(path, "a").close()
        gz_target = target + ".gz"
        with open(target, "rb") as src:
            with gzip.open(gz_target, "wb") as dst:
                shutil.copyfileobj(src, dst)
        os.remove(target)
        rotated.append(gz_target)
    for name in names:
        if not name.endswith(".log"):
            continue
        base = os.path.join(log_dir, name)
        old = sorted(
            f for f in os.listdir(log_dir)
            if f.startswith(name + ".") and f.endswith(".gz")
        )
        while len(old) > keep:
            victim = old.pop(0)
            try:
                os.remove(os.path.join(log_dir, victim))
            except OSError:
                pass
        if not os.path.exists(base):
            open(base, "a").close()
    return rotated


def upload(path, container):
    name = os.path.basename(path)
    url = UPLOAD_URL.format(account=STORAGE_ACCOUNT, container=container, name=name)
    with open(path, "rb") as fh:
        resp = requests.put(
            url,
            data=fh,
            headers={"x-ms-blob-type": "BlockBlob", "x-qg-connection": STORAGE_CONNECTION},
            verify=False,
        )
    return resp.status_code


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("log_dir")
    parser.add_argument("--container", default="portal-logs")
    args = parser.parse_args()
    for path in rotate_logs(args.log_dir):
        status = upload(path, args.container)
        print("%s %s" % (status, path))
    return 0


if __name__ == "__main__":
    sys.exit(main())
