const S = "http://127.0.0.1:8810";
const say = t => fetch(S + "/say/" + encodeURIComponent(t)).catch(() => {});
chrome.notifications.onClosed.addListener((id, byUser) => say(`closed ${id} byUser=${byUser}`));
chrome.notifications.onClicked.addListener(id => say(`clicked ${id}`));
const icon = "data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==";
async function step() {
  try {
    const c = (await (await fetch(S + "/cmd")).text()).trim();
    if (c === "list") say(`level=${await chrome.notifications.getPermissionLevel()} up=${Object.keys(await chrome.notifications.getAll()).sort().join(",") || "none"}`);
    else if (c.startsWith("clear ")) say(`cleared ${c.slice(6)} ${await chrome.notifications.clear(c.slice(6))}`);
    else if (c) say(`created ${await chrome.notifications.create(c, { type: "basic", iconUrl: icon, title: `Paper note ${c}`, message: "Posted by a test extension" })}`);
  } catch (e) { say("error " + e); }
  setTimeout(step, 700);
}
say("worker started"); step();
