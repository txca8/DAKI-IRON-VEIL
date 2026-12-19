#!/usr/bin/env python3
"""Local HTTP test server for Range/ETag downloader integration tests.

Usage:
  python3 tools/mock_pack_server.py --file /path/to/test.pck --port 8765

The test client must use HTTPS in production; this local fixture intentionally
serves HTTP only so a TLS reverse proxy can be placed in front of it for
end-to-end tests. It implements ETag, Range, If-Range and 416 semantics.
"""
from __future__ import annotations
import argparse
import hashlib
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path


def resolve_request(payload: bytes, etag: str, range_header: str, if_range: str | None):
    """Pure response planner used by tests and the HTTP handler."""
    if range_header.startswith("bytes=") and "-" in range_header:
        try:
            start = int(range_header[6:].split("-", 1)[0])
        except ValueError:
            return 400, {}, b""
        if if_range not in (None, etag):
            return 200, {"ETag": etag, "Content-Length": str(len(payload))}, payload
        if start >= len(payload):
            return 416, {"Content-Range": f"bytes */{len(payload)}", "ETag": etag}, b""
        body = payload[start:]
        return 206, {
            "Content-Range": f"bytes {start}-{len(payload)-1}/{len(payload)}",
            "Accept-Ranges": "bytes",
            "ETag": etag,
            "Content-Length": str(len(body)),
            "Content-Type": "application/octet-stream",
        }, body
    return 200, {
        "Accept-Ranges": "bytes",
        "ETag": etag,
        "Content-Length": str(len(payload)),
        "Content-Type": "application/octet-stream",
    }, payload


def make_handler(payload: bytes):
    etag = '"' + hashlib.sha256(payload).hexdigest() + '"'

    class Handler(BaseHTTPRequestHandler):
        def do_GET(self):
            if self.path != "/pack.pck":
                self.send_error(404)
                return
            status, headers, body = resolve_request(
                payload, etag, self.headers.get("Range", ""), self.headers.get("If-Range")
            )
            self.send_response(status)
            for key, value in headers.items():
                self.send_header(key, value)
            self.end_headers()
            if body:
                self.wfile.write(body)

        def log_message(self, fmt, *args):
            print(fmt % args)

    return Handler


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--file", required=True, type=Path)
    parser.add_argument("--host", default="127.0.0.1")
    parser.add_argument("--port", default=8765, type=int)
    args = parser.parse_args()
    payload = args.file.read_bytes()
    server = ThreadingHTTPServer((args.host, args.port), make_handler(payload))
    print(f"Serving {args.file} ({len(payload)} bytes) on http://{args.host}:{args.port}/pack.pck")
    server.serve_forever()


if __name__ == "__main__":
    main()
