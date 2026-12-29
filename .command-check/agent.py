import json, subprocess, sys, threading, queue, time, re
helper, pid = sys.argv[1], sys.argv[2]
p = subprocess.Popen([helper, "mcp"], stdin=subprocess.PIPE, stdout=subprocess.PIPE, text=True)
q = queue.Queue(); threading.Thread(target=lambda: [q.put(l) for l in p.stdout], daemon=True).start()
n = 0
def send(m): p.stdin.write(json.dumps(m) + "\n"); p.stdin.flush()
def ax(*a): return subprocess.run(["./ax", pid, *a], capture_output=True, text=True).stdout.strip()
def shot(name):
    if name not in ("connect", "clearSiteCookies"): return
    subprocess.run("screencapture -x a.png; sips -Z 1400 -s format jpeg -s formatOptions 70 a.png --out a.jpg >/dev/null", shell=True)
    import base64; print("SHOT after-ask-" + name, base64.b64encode(open("a.jpg", "rb").read()).decode())
def ask(method, params, press=None, wait=25):
    global n; n += 1; send({"jsonrpc": "2.0", "id": n, "method": method, "params": params}); end = time.time() + wait; asked = False
    while time.time() < end:
        try: r = json.loads(q.get(timeout=1.5))
        except queue.Empty:
            if press and not asked:
                d = ax("alert")
                if "Allow" in d: print("   ALERT", " / ".join(l for l in d.splitlines() if "Static" in l or "Button" in l)[:500]); shot(params.get("arguments", {}).get("command", "connect")); print("  ", ax("press", press)); asked = True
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
def J(x): return x if isinstance(x, dict) else json.loads(x)
def quiet(name, **a):
    r = ask("tools/call", {"name": name, "arguments": a}); return J("\n".join(c.get("text", "") for c in r["result"]["content"]))
def tabs(label=""):
    print("  TABS", label, [(t["title"], t["placement"], t.get("url"), t["id"][:4]) for t in quiet("list_tabs")["tabs"] if "xample" in t["title"] + t.get("url", "")])
def ids(x): return re.findall(r"[0-9A-Fa-f]{8}-(?:[0-9A-Fa-f]{4}-){3}[0-9A-Fa-f]{12}", x if isinstance(x, str) else json.dumps(x))
def run(tab, c, press=None): tool("run_command", press=press, tab=tab, command=c); time.sleep(2); tabs("after " + c)
def new(url): t = ids(tool("open_tab", space=space, url=url))[0]; time.sleep(3); return t
space = ids(spaces)[0]; tab = new("https://example.com/"); tabs("start")
offered = quiet("list_commands", tab=tab); print("OFFERED", [(c["name"], c["asksPerson"], c.get("unavailable")) for c in offered["commands"]])
for c in ("toggleSelectedTabPinned", "toggleSelectedTabPinned", "toggleSelectedTabSaved", "toggleSelectedTabSaved", "duplicateTab"): run(tab, c)
tool("navigate", tab=tab, url="https://example.org/"); time.sleep(3)
for c in ("back", "forward", "reloadPage", "reloadFromOrigin", "stopLoading"): run(tab, c)
run(tab, "clearSiteCookies", "Don’t Allow"); run(tab, "clearSiteCookies", "Allow"); run(tab, "clearSiteCache", "Allow")
run(tab, "archiveTab")
two = new("https://example.net/"); run(two, "newWindow", "Allow"); run(two, "newQuickWindow", "Don’t Allow"); run(two, "newPrivateWindow", "Allow")
run(two, "clearUnpinnedTabs", "Allow"); run(two, "clearAllTabs", "Allow")
