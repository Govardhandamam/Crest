import { chromium } from "playwright";
const out = process.argv[2], B = "http://127.0.0.1:8810";
const b = await chromium.launch(); 
async function open(reducedMotion) {
  const p = await b.newPage({ viewport: { width: 1200, height: 760 }, deviceScaleFactor: 2, reducedMotion });
  p.on("pageerror", e => console.log("STATE page error", String(e).slice(0, 200)));
  await p.goto("http://127.0.0.1:5173/?bridge=ws://127.0.0.1:8899/core"); await p.waitForTimeout(6000); return p;
}
const names = p => p.evaluate(() => [...document.querySelectorAll("button,[role=button]")].map(e => e.getAttribute("aria-label") || e.textContent.trim()).filter(Boolean).slice(0, 40).join(" | "));
const glyph = ".reload-glyph";
async function go(p, path) {
  await p.keyboard.press("Control+t"); await p.waitForTimeout(900); await p.keyboard.type(`127.0.0.1:8810/${path}`); await p.waitForTimeout(500); await p.keyboard.press("Enter"); await p.waitForTimeout(path === "slow" ? 7500 : 2500);
}
async function sample(p, name, ms, act) {
  await p.evaluate(ms => { window.S = []; const t0 = performance.now(); const f = () => { const g = document.querySelector(".reload-glyph"); const t = Math.round(performance.now() - t0);
    const a = e => { const m = new DOMMatrix(getComputedStyle(e).transform); return Math.round((Math.atan2(m.b, m.a) * 180 / Math.PI + 360) % 360); };
    if (g) S.push([t, a(g), ...[...g.children].map(c => `${c.firstElementChild?.getAttribute("class")?.match(/lucide-[a-z-]+/)?.[0] ?? ""}:${a(c)}/${(+getComputedStyle(c).opacity).toFixed(2)}`)].join(" ")); if (t < ms) requestAnimationFrame(f); }; f(); }, ms);
  const box = await p.locator(glyph).first().boundingBox();
  const clip = { x: box.x - 8, y: box.y - 8, width: box.width + 16, height: box.height + 16 };
  const done = act(p.mouse, box.x + box.width / 2, box.y + box.height / 2); const end = Date.now() + ms;
  let i = 0; while (Date.now() < end && i < 45) { await p.screenshot({ path: `${out}/${name}-${String(i++).padStart(2, "0")}.png`, clip }); }
  await done; await p.waitForTimeout(Math.max(0, end - Date.now()) + 200);
  const s = await p.evaluate(() => S); const d = s.filter((x, i) => !i || x.slice(x.indexOf(" ")) !== s[i - 1].slice(s[i - 1].indexOf(" "))); console.log(`STATE ${name} ${s.length} samples`); for (const l of d.slice(0, 90)) console.log("STATE  ", l);
}
for (const calm of ["no-preference", "reduce"]) {
  const p = await open(calm), n = calm === "reduce" ? "calm-" : "";
  await p.screenshot({ path: `${out}/${n}window.png` }); console.log("STATE buttons", await names(p));
  await go(p, "red"); await p.screenshot({ path: `${out}/${n}red.png` }); console.log("STATE glyphs", await p.locator(glyph).count());
  if (!(await p.locator(glyph).count())) continue;
  const click = async (m, x, y) => { await m.click(x, y); };
  await sample(p, n + "quick", 1200, click);
  await go(p, "slow"); await sample(p, n + "slow", 7000, click);
  if (!n) await sample(p, "mid", 2500, async (m, x, y) => { await m.click(x, y); await p.waitForTimeout(300); await m.click(x, y); await p.waitForTimeout(300); await m.click(x, y); });
  await p.waitForTimeout(7000); await p.screenshot({ path: `${out}/${n}end.png` });
}
await b.close();
