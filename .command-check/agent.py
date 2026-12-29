import json, subprocess, sys, threading, queue, time, re
helper, pid = sys.argv[1], sys.argv[2]
p = subprocess.Popen([helper, "mcp"], stdin=subprocess.PIPE, stdout=subprocess.PIPE, text=True)
q = queue.Queue(); threading.Thread(target=lambda: [q.put(l) for l in p.stdout], daemon=True).start()
n = 0
def send(m): p.stdin.write(json.dumps(m) + "\n"); p.stdin.flush()
def ax(*a): return subprocess.run(["./ax", pid, *a], capture_output=True, text=True).stdout.strip()
def ask(method, params, press=None, wait=25):
    global n; n += 1; send({"jsonrpc": "2.0", "id": n, "method": method, "params": params}); end = time.time() + wait; asked = False
    while time.time() < end:
        try: r = json.loads(q.get(timeout=1.5))
        except queue.Empty:
            if press and not asked:
                d = ax("alert")
                if "Allow" in d: print("   ALERT", " / ".join(l for l in d.splitlines() if "Static" in l or "Button" in l)[:500]); print("  ", ax("press", press)); asked = True
            continue
        if r.get("id") == n: return r
    return {"timeout": method, "alert": ax("alert")[:300]}
def tool(name, press=None, **args):
    r = ask("tools/call", {"name": name, "arguments": args}, press)
    res = r.get("result", r); text = "\n".join(c.get("text", "") for c in res.get("content", [])) if isinstance(res, dict) else str(res)
    data = res.get("structuredContent")
    print("TOOL", name, args, "ERROR" if res.get("isError") else "ok", (text or json.dumps(res))[:1500]); return data or text
print(json.dumps(ask("initialize", {"protocolVersion": "2025-06-18", "capabilities": {}, "clientInfo": {"name": "crest-check", "version": "1"}}))[:200])
send({"jsonrpc": "2.0", "method": "notifications/initialized"})
print("TOOLS", [t["name"] for t in ask("tools/list", {})["result"]["tools"]])
spaces = tool("list_spaces", press="Allow")
def tabs():
    t = tool("list_tabs"); return t
def ids(x): return re.findall(r"[0-9A-Fa-f]{8}-(?:[0-9A-Fa-f]{4}-){3}[0-9A-Fa-f]{12}", x if isinstance(x, str) else json.dumps(x))
space = ids(spaces)[0]; o = tool("open_tab", space=space, url="https://example.com/"); tab = ids(o)[0]; time.sleep(3)
offered = tool("list_commands", tab=tab); print("OFFERED", json.dumps(offered)[:3400])
names = [c["name"] for c in offered["commands"]] if isinstance(offered, dict) else re.findall(r'"name"\s*:\s*"(\w+)"', str(offered))
print("NAMES", names)
for c in names:
    if re.match(r"(pin|toggle.*pin|duplicate|save|toggle.*sav)", c, re.I): tool("run_command", tab=tab, command=c); tabs()
tool("run_command", tab=tab, command="printPage"); tool("run_command", tab=tab, command="nothing")
tool("navigate", tab=tab, url="https://example.org/"); time.sleep(3)
for c in ("goBack", "goForward", "reload", "back", "forward", "reloadPage"):
    if c in names: tool("run_command", tab=tab, command=c); time.sleep(2)
tool("navigate", tab=tab, action="back"); time.sleep(2); tool("navigate", tab=tab, action="reload"); tabs()
asks = [c["name"] for c in offered["commands"] if c["asksPerson"] and not c.get("unavailable")] if isinstance(offered, dict) else []
print("ASKS", asks)
site = [c for c in asks if "Clear" in c or "clear" in c]
if site: tool("run_command", press="Don’t Allow", tab=tab, command=site[0]); tool("run_command", press="Allow", tab=tab, command=site[0])
for c in names:
    if re.search(r"archive", c, re.I) and "Library" not in c: tool("run_command", press="Allow", tab=tab, command=c); break
tabs()
