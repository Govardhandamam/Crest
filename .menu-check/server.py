import http.server, os, socketserver, sys, time
log = open(sys.argv[1], "a", buffering=1)
class H(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        name = self.path.strip("/")
        if "." in name or "icon" in name: self.send_response(404); self.end_headers(); return
        log.write(name + "\n")
        if name == "romeo" and os.path.exists("signed-out"): self.send_response(302); self.send_header("Location", "/signin"); self.end_headers(); return
        body = f"<!doctype html><title>{name}</title><body style='font:600 44px system-ui;padding:60px'>{name}".encode()
        self.send_response(200); self.send_header("Content-Type", "text/html"); self.send_header("Cache-Control", "no-store"); self.send_header("Content-Length", str(len(body))); self.end_headers(); self.wfile.write(body)
    def log_message(self, *a): pass
class S(socketserver.ThreadingMixIn, socketserver.TCPServer): daemon_threads = True; allow_reuse_address = True
S(("127.0.0.1", 8123), H).serve_forever()
