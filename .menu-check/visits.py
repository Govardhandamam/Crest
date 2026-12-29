"""visits.py <folder> <web log> <label> [name=+n ...]: the made-up pages' visits, compared with the last call's."""
import collections, json, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import check, shutil, sqlite3
folder, web, label, expected = sys.argv[1], sys.argv[2], sys.argv[3], dict(a.split("=+") for a in sys.argv[4:])
copy = check.copied([os.path.join(folder, "Library", n + ".sqlite") for n in ("spaces", "history")])
rows = {}
base = sqlite3.connect(os.path.join(copy, "history.sqlite"))
entries = list(base.execute("SELECT kind, space, key, place, data FROM library_entry"))
taken = max([e[3] for e in entries if "taken" in e[0].lower()] or [0])
owed = sqlite3.connect(os.path.join(copy, "spaces.sqlite")).execute("SELECT file, number, kind, space, key, data FROM hand_over ORDER BY number, step")
for kind, space, key, data in [(e[0], e[1], e[2], e[4]) for e in entries] + [o[2:] for o in owed if o[0] == "history" and o[1] > taken]:
    if kind in check.VISIT: rows[space, key] = data
shutil.rmtree(copy)
now = {}
for data in rows.values():
    if data is None: continue
    v = json.loads(data)
    if "127.0.0.1:8123/" in v["url"]: now[v["url"].split("/")[-1]] = [v["visitCount"], v.get("lastVisitedAt")]
asked = collections.Counter(open(web).read().split())
before = json.load(open("last.json")) if os.path.exists("last.json") else {}
wrong = 0
for name in sorted(set(now) | set(before)):
    was, is_ = before.get(name, [0, None]), now.get(name, [0, None])
    up, moved, want = is_[0] - was[0], is_[1] != was[1], int(expected.get(name, 0))
    good = up == want and moved == (want > 0)
    wrong += not good
    print(f"  {'ok   ' if good else 'WRONG'} {name}: {was[0]} -> {is_[0]} visits, wanted +{want}, time {'moved' if moved else 'kept'}, page asked for {asked[name]} times")
missing = set(expected) - set(now)
for name in missing: print("  WRONG never recorded:", name)
print(f"{'FAIL' if wrong or missing else 'PASS'} {label}")
json.dump(now, open("last.json", "w"))
open(web, "w").close()
