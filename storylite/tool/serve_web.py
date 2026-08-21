#!/usr/bin/env python3
"""Serve the Flutter web build with cross-origin isolation headers.

The StoryLite web app builds as a Wasm target (`flutter build web --release
--wasm`) and hits a local drifts SQLite via WebAssembly. Both need the page to
be cross-origin isolated, which `python3 -m http.server` cannot provide (it has
no header flags). This tiny server wraps http.server and adds the COOP/COEP
headers so the Wasm module and the sqlite3 Wasm worker load correctly.

Usage:
    python3 tool/serve_web.py [port]   # default 8080

Serve from anywhere inside the storylite/ directory.
"""

import http.server
import os
import sys

PORT = int(sys.argv[1]) if len(sys.argv) > 1 else 8080
WEB_DIR = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "build", "web")


class IsolationHandler(http.server.SimpleHTTPRequestHandler):
    def end_headers(self) -> None:
        # Cross-origin isolation: required for the Wasm target and for
        # sqlite3.wasm (drift's wasm driver) to be treated as immutable.
        self.send_header("Cross-Origin-Opener-Policy", "same-origin")
        self.send_header("Cross-Origin-Embedder-Policy", "require-corp")
        super().end_headers()


def main() -> None:
    os.chdir(WEB_DIR)
    handler = IsolationHandler
    with http.server.ThreadingHTTPServer(("", PORT), handler) as httpd:
        print(f"Serving {WEB_DIR} at http://localhost:{PORT} (COOP/COEP enabled)")
        try:
            httpd.serve_forever()
        except KeyboardInterrupt:
            pass


if __name__ == "__main__":
    main()
