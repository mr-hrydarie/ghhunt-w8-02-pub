import http.server, sys, json, time
port = int(sys.argv[1]); status = int(sys.argv[2]); logfile = sys.argv[3]
class H(http.server.BaseHTTPRequestHandler):
    protocol_version = "HTTP/1.1"
    def _do(self):
        with open(logfile, "a") as f:
            f.write(json.dumps({"ts": time.time(), "method": self.command, "path": self.path, "status": status}) + "\n")
        body = b'{"ok":true}' if status < 400 else b'{"error":"denied"}'
        self.send_response(status)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)
    do_GET = _do; do_DELETE = _do; do_POST = _do; do_PUT = _do
    def log_message(self, *a): pass
http.server.HTTPServer(("127.0.0.1", port), H).serve_forever()
