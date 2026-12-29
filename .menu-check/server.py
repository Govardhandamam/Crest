import http.server, os, socketserver, sys, time
log = open(sys.argv[1], "a", buffering=1); trace = open("trace.log", "a", buffering=1)
class H(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        name = self.path.strip("/")
        if "." in name or "icon" in name: self.send_response(404); self.end_headers(); return
        log.write(name + "\n"); trace.write(f"{time.time():.2f} {name} purpose={self.headers.get('Sec-Purpose')} dest={self.headers.get('Sec-Fetch-Dest')} mode={self.headers.get('Sec-Fetch-Mode')} user={self.headers.get('Sec-Fetch-User')} cache={self.headers.get('Cache-Control')}\n")
        if name == "romeo" and os.path.exists("signed-out"): self.send_response(302); self.send_header("Location", "/signin"); self.end_headers(); return
        body = f"<!doctype html><title>{name}</title><body style='font:600 44px system-ui;padding:60px'>{name}".encode()
        self.send_response(200); self.send_header("Content-Type", "text/html"); self.send_header("Cache-Control", "no-store"); self.send_header("Content-Length", str(len(body))); self.end_headers(); self.wfile.write(body)
    def log_message(self, *a): pass
class S(socketserver.ThreadingMixIn, socketserver.TCPServer): daemon_threads = True; allow_reuse_address = True
S(("127.0.0.1", int(sys.argv[2]) if len(sys.argv) > 2 else 8123), H).serve_forever()
