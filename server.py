import json
import os
import subprocess
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

ROOT = Path(__file__).parent
COMPILER = ROOT / "compiler" / ("mini_c.exe" if os.name == "nt" else "mini_c")
INDEX = ROOT / "frontend" / "index.html"

class Handler(BaseHTTPRequestHandler):
    def send_json(self, status, data):
        body = json.dumps(data).encode()
        self.send_response(status)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def do_GET(self):
        if self.path == "/health":
            self.send_json(200, {"ok": True, "compiler_found": COMPILER.exists()})
            return
        if self.path == "/" or self.path == "/index.html":
            body = INDEX.read_bytes()
            self.send_response(200)
            self.send_header("Content-Type", "text/html; charset=utf-8")
            self.send_header("Content-Length", str(len(body)))
            self.end_headers()
            self.wfile.write(body)
            return
        self.send_error(404)

    def do_POST(self):
        if self.path != "/evaluate":
            self.send_error(404)
            return
        length = int(self.headers.get("Content-Length", 0))
        payload = json.loads(self.rfile.read(length) or b"{}")
        source = payload.get("source", "")
        if not source.strip():
            self.send_json(400, {"success": False, "error": "Source program is empty."})
            return
        if not COMPILER.exists():
            self.send_json(500, {"success": False, "error": "Compiler not found. Run compiler\\build.bat first."})
            return
        try:
            result = subprocess.run([str(COMPILER)], input=source, text=True, capture_output=True, timeout=3, cwd=COMPILER.parent)
        except subprocess.TimeoutExpired:
            self.send_json(400, {"success": False, "error": "Runtime error: evaluation timed out."})
            return
        if result.returncode != 0:
            self.send_json(400, {"success": False, "error": (result.stderr or result.stdout).strip()})
            return
        self.send_json(200, {"success": True, "output": result.stdout.strip() or "Program completed without printed output."})

    def log_message(self, *_):
        pass

if __name__ == "__main__":
    print("Mini-C Evaluator running at http://localhost:8000")
    print("Open that address in your browser. Press Ctrl+C to stop.")
    ThreadingHTTPServer(("127.0.0.1", 8000), Handler).serve_forever()
