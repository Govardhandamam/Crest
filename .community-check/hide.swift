// An app with two windows that answers probehide: links, to see how macOS brings a hidden app's windows back.
// Then it does what Crest does for a link from the app whose pid is the second argument.
import AppKit
let mode = CommandLine.arguments[1], source = Int32(CommandLine.arguments[2])!
@MainActor final class Delegate: NSObject, NSApplicationDelegate {
    var windows: [NSWindow] = [], before: [NSWindow] = [], start = Date()
    func say(_ s: String) { print(String(format: "%6.0f ms", Date().timeIntervalSince(start) * 1000), s, NSApp.orderedWindows.filter { windows.contains($0) }.map { $0.title + ($0.isVisible ? "" : "(off)") }, "hidden", NSApp.isHidden); fflush(stdout) }
    func make(_ title: String, _ x: Double) -> NSWindow {
        let w = NSWindow(contentRect: NSRect(x: x, y: 300, width: 700, height: 400), styleMask: [.titled, .closable], backing: .buffered, defer: false)
        w.title = title; w.isReleasedWhenClosed = false; windows.append(w); return w
    }
    func applicationDidFinishLaunching(_ n: Notification) {
        make("Used first", 80).makeKeyAndOrderFront(nil); make("Used last", 420).makeKeyAndOrderFront(nil); NSApp.activate(ignoringOtherApps: true)
        for name in [NSApplication.willHideNotification, NSApplication.didHideNotification, NSApplication.willUnhideNotification, NSApplication.didUnhideNotification, NSApplication.willBecomeActiveNotification, NSApplication.didBecomeActiveNotification] {
            NotificationCenter.default.addObserver(forName: name, object: nil, queue: nil) { note in MainActor.assumeIsolated {
                if name == NSApplication.willHideNotification { self.before = NSApp.orderedWindows.filter { $0.isVisible && self.windows.contains($0) } }
                self.say(note.name.rawValue) } }
        }
    }
    /// The window list front to back: this app's windows and the first ordinary window of another app.
    func listed() -> [(Int, Int32)] {
        (CGWindowListCopyWindowInfo([.optionOnScreenOnly], kCGNullWindowID) as? [[String: Any]] ?? []).compactMap { i in
            guard i[kCGWindowLayer as String] as? Int == 0, let n = i[kCGWindowNumber as String] as? Int, let p = i[kCGWindowOwnerPID as String] as? Int32 else { return nil }
            return (n, p) }
    }
    func names(_ l: [(Int, Int32)]) -> [String] { l.map { w in windows.first { $0.windowNumber == w.0 }?.title ?? (w.1 == getpid() ? "mine?" : "other \(w.1)") } }
    /// Crest's own way of keeping its windows behind the source app's.
    func keepBehind(_ what: String) {
        let own = NSApp.orderedWindows.filter { $0.isVisible && $0.title != "Quick" && windows.contains($0) }, l = listed()
        say("\(what) list \(names(l)) active \(NSApp.isActive)")
        guard let front = l.first(where: { $0.1 == source }) else { return say("no source window") }
        let over = Set(l.prefix { $0.0 != front.0 }.map(\.0))
        var last: NSWindow?
        if mode == "next" { var above = front.0; for w in own where over.contains(w.windowNumber) { w.order(.below, relativeTo: above); above = w.windowNumber }; return say("\(what) placed, list \(names(listed()))") }
        for w in own.reversed() where over.contains(w.windowNumber) || mode == "all" { w.order(.below, relativeTo: front.0) }
        if mode == "chain" { for w in own { if let last { w.order(.below, relativeTo: last.windowNumber) }; last = w } }
        say("\(what) placed, list \(names(listed()))")
    }
    func application(_ a: NSApplication, open urls: [URL]) {
        start = Date(); say("open")
        if mode != "none" { keepBehind("first") }
        if mode == "wait" { usleep(150000) }
        let q = make("Quick", 250); q.makeKeyAndOrderFront(nil); say("after show")
        if mode != "none" { keepBehind("second") }
        for t in [1, 50, 300, 2000] { DispatchQueue.main.asyncAfter(deadline: .now() + .milliseconds(t)) { self.say("later, list \(self.names(self.listed()))") } }
    }
}
MainActor.assumeIsolated { let delegate = Delegate(); NSApplication.shared.setActivationPolicy(.regular); NSApp.delegate = delegate; withExtendedLifetime(delegate) { NSApp.run() } }
