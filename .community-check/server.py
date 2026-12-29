# Two plain pages: /red links to /green, in flat colors a recording can tell apart.
import socketserver
class H(socketserver.StreamRequestHandler):
    def handle(self):
        path = self.rfile.readline().split()[1].decode()
        cookie = ""
        while line := self.rfile.readline().strip().decode():
            if line.lower().startswith("cookie:"): cookie = line[7:].strip()
        if path in ("/signin", "/who", "/popup"): return self.account(path, cookie)
        name = path.strip("/") or "red"; color = {"red": "#c62828", "green": "#2e7d32", "white": "#ffffff", "blue": "#1565c0"}.get(name, "#777")
        body = f"<!doctype html><title>{name}</title><style>body{{background:{color};color:#fff;font:30px sans-serif;margin:90px}}a{{color:#fff}}</style><h1>{name} page</h1><p><a href='/green'>peek link</a>".encode()
        self.wfile.write(b"HTTP/1.1 200 OK\r\nContent-Type: text/html\r\nCache-Control: no-store\r\nConnection: close\r\nContent-Length: %d\r\n\r\n" % len(body) + body)
    def account(self, path, cookie):
        extra = b"Set-Cookie: who=paper-reader; Path=/\r\n" if path == "/signin" else b""
        signed = path == "/signin" or "who=" in cookie
        print("ASK", path, "cookie:", cookie or "none", flush=True)
        body = f"<!doctype html><title>{'Signed in' if signed else 'Signed out'}</title><style>body{{font:28px sans-serif;margin:70px}}button{{font-size:24px}}</style><h1>{'Signed in' if signed else 'Signed out'}</h1><p>{path}</p><p id=k></p><button onclick=\"open('/popup','p','width=520,height=420')\">open popup</button><script>if(location.pathname=='/signin')localStorage.k='kept';k.textContent='Local storage: '+(localStorage.k||'empty')</script>".encode()
        self.wfile.write(b"HTTP/1.1 200 OK\r\nContent-Type: text/html\r\nCache-Control: no-store\r\n" + extra + b"Connection: close\r\nContent-Length: %d\r\n\r\n" % len(body) + body)
class S(socketserver.ThreadingMixIn, socketserver.TCPServer): allow_reuse_address = True; daemon_threads = True
S(("127.0.0.1", 8810), H).serve_forever()
