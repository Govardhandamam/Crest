# Two plain pages: /red links to /green, in flat colors a recording can tell apart.
import socketserver
class H(socketserver.StreamRequestHandler):
    def handle(self):
        path = self.rfile.readline().split()[1].decode()
        while self.rfile.readline().strip(): pass
        name = path.strip("/") or "red"; color = {"red": "#c62828", "green": "#2e7d32", "white": "#ffffff", "blue": "#1565c0"}.get(name, "#777")
        body = f"<!doctype html><title>{name}</title><style>body{{background:{color};color:#fff;font:30px sans-serif;margin:90px}}a{{color:#fff}}</style><h1>{name} page</h1><p><a href='/green'>peek link</a>".encode()
        self.wfile.write(b"HTTP/1.1 200 OK\r\nContent-Type: text/html\r\nCache-Control: no-store\r\nConnection: close\r\nContent-Length: %d\r\n\r\n" % len(body) + body)
class S(socketserver.ThreadingMixIn, socketserver.TCPServer): allow_reuse_address = True; daemon_threads = True
S(("127.0.0.1", 8810), H).serve_forever()
