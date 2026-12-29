# keep/N says whether this store saw an earlier page, then marks it. busy/N changes its title and history all the time.
import http.server, socketserver, sys, re
log = open(sys.argv[1], "a", buffering=1)
KEEP = "<h1 id=h></h1><script>const had=localStorage.k||document.cookie.includes('k=1');h.textContent='Kept '+(had?'yes':'no')+' %s';localStorage.k=1;document.cookie='k=1;max-age=86400';indexedDB.open('k')</script>"
BUSY = "<h1>Busy %s</h1><script>let i=0;setInterval(()=>{document.title='Busy %s '+(++i);if(i%%10==0)history.pushState(i,'','#'+i)},40)</script>"
class H(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        m = re.fullmatch(r"/(keep|busy)/(\w+)", self.path)
        if not m: self.send_response(404); self.end_headers(); return
        log.write(f"asked {self.path} {'with' if 'k=1' in self.headers.get('Cookie','') else 'no'} cookie\n")
        body = (KEEP % m[2] if m[1] == "keep" else BUSY % (m[2], m[2]))
        body = f"<!doctype html><title>Page {m[1]}{m[2]}</title><meta name=viewport content='width=device-width'><body style='font:600 30px system-ui;padding:60px'>{body}".encode()
        self.send_response(200); self.send_header("Content-Type", "text/html"); self.send_header("Content-Length", str(len(body))); self.end_headers(); self.wfile.write(body)
    def log_message(self, *a): pass
class S(socketserver.ThreadingMixIn, socketserver.TCPServer): daemon_threads = True; allow_reuse_address = True
S(("127.0.0.1", 8123), H).serve_forever()
