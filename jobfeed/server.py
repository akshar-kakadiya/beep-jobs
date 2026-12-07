"""Minimal standard-library HTTP API for the job feed.

Run from the repository root: python -m jobfeed.server
"""
import json
from http.server import BaseHTTPRequestHandler, HTTPServer
from pathlib import Path
from urllib.parse import parse_qs, urlparse

from .feed import load, search

DATA_PATH = Path(__file__).resolve().parent.parent / "data" / "jobs.json"


class JobHandler(BaseHTTPRequestHandler):
    def do_GET(self):
        parsed = urlparse(self.path)
        if parsed.path != "/jobs":
            self.send_error(404, "Not found")
            return

        params = parse_qs(parsed.query)
        city = params.get("city", [None])[0]
        query = params.get("q", [None])[0]
        fresher_value = params.get("fresher_only", ["true"])[0].casefold()
        fresher_only = fresher_value not in {"false", "0", "no"}

        try:
            jobs = search(load(DATA_PATH), city=city, role_contains=query,
                          fresher_only=fresher_only)
            body = json.dumps(jobs, ensure_ascii=False).encode("utf-8")
            self.send_response(200)
            self.send_header("Content-Type", "application/json; charset=utf-8")
            self.send_header("Content-Length", str(len(body)))
            self.end_headers()
            self.wfile.write(body)
        except (OSError, ValueError, KeyError) as exc:
            message = json.dumps({"error": str(exc)}).encode("utf-8")
            self.send_response(500)
            self.send_header("Content-Type", "application/json; charset=utf-8")
            self.send_header("Content-Length", str(len(message)))
            self.end_headers()
            self.wfile.write(message)

    def log_message(self, fmt, *args):
        print("%s - %s" % (self.address_string(), fmt % args))


def main():
    server = HTTPServer(("0.0.0.0", 8000), JobHandler)
    print("Job feed API listening on http://127.0.0.1:8000")
    server.serve_forever()


if __name__ == "__main__":
    main()