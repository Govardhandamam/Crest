import AppKit
import ApplicationServices
let a = CommandLine.arguments
let app = AXUIElementCreateApplication(pid_t(a[1])!)
func get(_ e: AXUIElement, _ k: String) -> CFTypeRef? { var v: CFTypeRef?; AXUIElementCopyAttributeValue(e, k as CFString, &v); return v }
func str(_ e: AXUIElement, _ k: String) -> String { get(e, k) as? String ?? "" }
func kids(_ e: AXUIElement) -> [AXUIElement] { get(e, "AXChildren") as? [AXUIElement] ?? [] }
func url(_ e: AXUIElement) -> String { (get(e, "AXURL") as? URL)?.absoluteString ?? "" }
func state(_ e: AXUIElement, _ d: Int) {
    let role = str(e, "AXRole")
    if role == "AXMenuBar" { return }
    if role == "AXWebArea" { print("PAGE", url(e)); return }
    if role == "AXWindow" { print("WINDOW", str(e, "AXSubrole"), str(e, "AXTitle")) }
    let t = [str(e, "AXIdentifier"), str(e, "AXDescription"), str(e, "AXTitle"), role == "AXStaticText" || role == "AXTextField" ? str(e, "AXValue") : ""].filter { !$0.isEmpty }
    if !t.isEmpty { print(role, t.joined(separator: "|")) }
    if d < 60 { for k in kids(e) { state(k, d + 1) } }
}
func menu(_ e: AXUIElement, _ path: String) {
    for k in kids(e) {
        let role = str(k, "AXRole"), title = str(k, "AXTitle")
        if role == "AXMenu" { menu(k, path); continue }
        if path.isEmpty { if ["Apple", "Edit", "Window", "Help", "Services"].contains(title) { continue }; menu(k, title); continue }
        print("\(path) > \(title.isEmpty ? "---" : title) | \((get(k, "AXEnabled") as? Bool) == true ? "on" : "off") | \(str(k, "AXMenuItemMarkChar")) | \(str(k, "AXMenuItemCmdChar")) \(get(k, "AXMenuItemCmdModifiers") as? Int ?? -1) \(get(k, "AXMenuItemCmdVirtualKey") as? Int ?? -1)")
        if path.filter({ $0 == ">" }).count < 1 { menu(k, "\(path) > \(title)") }
    }
}
func find(_ e: AXUIElement, _ name: String, _ d: Int = 0) -> AXUIElement? {
    if str(e, "AXRole") == "AXMenuBar" { return nil }
    if [str(e, "AXIdentifier"), str(e, "AXTitle"), str(e, "AXDescription")].contains(name) { return e }
    if d < 60 { for k in kids(e) { if let hit = find(k, name, d + 1) { return hit } } }
    return nil
}
switch a[2] {
case "press":
    guard let hit = find(app, a[3]) else { print("NOT FOUND", a[3]); exit(0) }
    var r = a.count > 4 ? AXError.failure : AXUIElementPerformAction(hit, "AXPress" as CFString)
    if r != .success {
        var p = CGPoint.zero, z = CGSize.zero
        if let v = get(hit, "AXPosition") { AXValueGetValue(v as! AXValue, .cgPoint, &p) }
        if let v = get(hit, "AXSize") { AXValueGetValue(v as! AXValue, .cgSize, &z) }
        let c = CGPoint(x: p.x + min(z.width / 2, 40), y: p.y + z.height / 2)
        for t in [CGEventType.leftMouseDown, .leftMouseUp] { let e = CGEvent(mouseEventSource: nil, mouseType: t, mouseCursorPosition: c, mouseButton: .left); if a.count > 4, a[4] == "option" { e?.flags = .maskAlternate }; e?.post(tap: .cghidEventTap); usleep(80000) }
        print("clicked", a[3], c, r.rawValue)
    } else { print("pressed", a[3], str(hit, "AXRole"), get(hit, "AXEnabled") as? Bool ?? false, str(hit, "AXValue"), get(hit, "AXValue") as? Int ?? -1) }
case "hold":
    // hold <name> <picture> [row to drag to and let go on]
    guard let hit = find(app, a[3]) else { print("NOT FOUND", a[3]); exit(0) }
    var p = CGPoint.zero, z = CGSize.zero
    if let v = get(hit, "AXPosition") { AXValueGetValue(v as! AXValue, .cgPoint, &p) }
    if let v = get(hit, "AXSize") { AXValueGetValue(v as! AXValue, .cgSize, &z) }
    let c = CGPoint(x: p.x + z.width / 2, y: p.y + z.height / 2)
    // Crest times each press once, by its number, as a real mouse gives it.
    let number = Int64(Date().timeIntervalSince1970) % 30_000 + 1
    func post(_ t: CGEventType, _ at: CGPoint) { let e = CGEvent(mouseEventSource: nil, mouseType: t, mouseCursorPosition: at, mouseButton: .left); e?.setIntegerValueField(.mouseEventNumber, value: number); e?.post(tap: .cghidEventTap); usleep(120000) }
    print("press", number, "holding", a[3], c, "enabled", get(hit, "AXEnabled") as? Bool ?? false)
    post(.mouseMoved, c); post(.leftMouseDown, c); usleep(1_800_000)
    var rows: [AXUIElement] = []
    for dy in stride(from: 6.0, through: 60.0, by: 6.0) where rows.isEmpty {
        var e: AXUIElement?
        AXUIElementCopyElementAtPosition(AXUIElementCreateSystemWide(), Float(c.x + 14), Float(p.y + z.height + dy), &e)
        if let e, str(e, "AXRole") == "AXMenuItem", let m = get(e, "AXParent") { rows = kids(m as! AXUIElement) }
    }
    for (i, r) in rows.enumerated() { print("ROW", i, str(r, "AXTitle").isEmpty ? "---" : str(r, "AXTitle"), (get(r, "AXEnabled") as? Bool) == true ? "on" : "off", str(r, "AXHelp")) }
    if rows.isEmpty { print("NO MENU") }
    let cap = Process(); cap.executableURL = URL(fileURLWithPath: "/usr/sbin/screencapture"); cap.arguments = ["-x", a[4]]; try? cap.run(); cap.waitUntilExit()
    if a.count > 5, let at = Int(a[5]), rows.indices.contains(at) {
        var q = CGPoint.zero, w = CGSize.zero
        if let v = get(rows[at], "AXPosition") { AXValueGetValue(v as! AXValue, .cgPoint, &q) }
        if let v = get(rows[at], "AXSize") { AXValueGetValue(v as! AXValue, .cgSize, &w) }
        let t = CGPoint(x: q.x + 40, y: q.y + w.height / 2)
        if a.count > 6, a[6] == "jump" {
            post(.leftMouseDragged, CGPoint(x: t.x, y: t.y - 4)); post(.leftMouseDragged, t); usleep(300000); post(.leftMouseUp, t)
        } else {
            for i in 1...20 { let f = Double(i) / 20; CGEvent(mouseEventSource: nil, mouseType: .leftMouseDragged, mouseCursorPosition: CGPoint(x: c.x + (t.x - c.x) * f, y: c.y + (t.y - c.y) * f), mouseButton: .left)?.post(tap: .cghidEventTap); usleep(25000) }
            usleep(300000); post(.leftMouseUp, t)
        }
    } else {
        post(.leftMouseUp, c); usleep(300000)
        if !rows.isEmpty { for down in [true, false] { CGEvent(keyboardEventSource: nil, virtualKey: 53, keyDown: down)?.post(tap: .cghidEventTap) } }
    }
case "slip":
    // slip <name> [points right of its centre]: a quick press that moves before it is let go
    guard let hit = find(app, a[3]) else { print("NOT FOUND", a[3]); exit(0) }
    var p = CGPoint.zero, z = CGSize.zero
    if let v = get(hit, "AXPosition") { AXValueGetValue(v as! AXValue, .cgPoint, &p) }
    if let v = get(hit, "AXSize") { AXValueGetValue(v as! AXValue, .cgSize, &z) }
    let c = CGPoint(x: p.x + z.width / 2 + (Double(a[4]) ?? 0), y: p.y + z.height / 2)
    let number = Int64(Date().timeIntervalSince1970) % 30_000 + 1
    func post(_ t: CGEventType, _ at: CGPoint) { let e = CGEvent(mouseEventSource: nil, mouseType: t, mouseCursorPosition: at, mouseButton: .left); e?.setIntegerValueField(.mouseEventNumber, value: number); e?.post(tap: .cghidEventTap); usleep(40000) }
    print("slip from", a[3], c, "enabled", get(hit, "AXEnabled") as? Bool ?? false)
    post(.mouseMoved, c); usleep(300000); post(.leftMouseDown, c)
    for i in 1...10 { post(.leftMouseDragged, CGPoint(x: c.x + Double(i) * 4, y: c.y + Double(i) * 4)) }
    post(.leftMouseUp, CGPoint(x: c.x + 40, y: c.y + 40))
case "check":
    var boxes: [AXUIElement] = []
    func gather(_ e: AXUIElement, _ d: Int) { if str(e, "AXRole") == "AXMenuBar" { return }; if str(e, "AXRole") == "AXCheckBox" { boxes.append(e) }; if d < 60 { for k in kids(e) { gather(k, d + 1) } } }
    gather(app, 0)
    let at = Int(a[3])!
    guard boxes.indices.contains(at) else { print("only", boxes.count, "boxes"); exit(0) }
    print("box", at, "of", boxes.count, str(boxes[at], "AXIdentifier"), "was", get(boxes[at], "AXValue") as? Int ?? -1, AXUIElementPerformAction(boxes[at], "AXPress" as CFString).rawValue)
case "alert":
    for w in get(app, "AXWindows") as? [AXUIElement] ?? [] {
        if str(w, "AXSubrole") == "AXDialog" { state(w, 0) }
        for sheet in kids(w) where str(sheet, "AXRole") == "AXSheet" { state(sheet, 0) }
    }
case "frame":
    for w in get(app, "AXWindows") as? [AXUIElement] ?? [] {
        var p = CGPoint.zero, z = CGSize.zero
        if let v = get(w, "AXPosition") { AXValueGetValue(v as! AXValue, .cgPoint, &p) }
        if let v = get(w, "AXSize") { AXValueGetValue(v as! AXValue, .cgSize, &z) }
        print("FRAME", p.x, p.y, z.width, z.height)
    }
case "trusted": print(AXIsProcessTrusted())
case "state": state(app, 0)
case "menubar": if let bar = get(app, "AXMenuBar") { menu(bar as! AXUIElement, "") }
default: break
}
