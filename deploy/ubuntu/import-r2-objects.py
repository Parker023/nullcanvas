#!/usr/bin/env python3
"""Copy an rclone-downloaded object tree into a MiniS3 bucket, preserving keys."""

import mimetypes
import os
from pathlib import Path
from urllib.error import HTTPError, URLError
from urllib.parse import quote
from urllib.request import Request, urlopen


root = Path(os.environ.get("OBJECT_DIR", "./r2-export")).resolve()
endpoint = os.environ["MINIS3_ENDPOINT"].rstrip("/")
bucket = os.environ.get("MINIS3_BUCKET_NAME", "nullcanvas-assets")
api_key = os.environ["MINIS3_API_KEY"]

if not root.is_dir():
    raise SystemExit(f"object directory not found: {root}")

files = sorted(path for path in root.rglob("*") if path.is_file())
for path in files:
    key = path.relative_to(root).as_posix()
    content_type = mimetypes.guess_type(path.name)[0] or "application/octet-stream"
    url = f"{endpoint}/api/v2/buckets/{quote(bucket, safe='')}/objects/{quote(key, safe='/')}"
    request = Request(
        url,
        data=path.read_bytes(),
        headers={"Authorization": f"Bearer {api_key}", "Content-Type": content_type},
        method="PUT",
    )
    try:
        with urlopen(request, timeout=60) as response:
            print(f"{response.status} {path.stat().st_size:>9} {key}")
    except HTTPError as error:
        detail = error.read().decode("utf-8", errors="replace").strip()
        raise SystemExit(f"upload failed for {key}: HTTP {error.code}: {detail or error.reason}") from error
    except URLError as error:
        raise SystemExit(f"upload failed for {key}: {error}") from error

print(f"Uploaded {len(files)} object(s) from {root}")
