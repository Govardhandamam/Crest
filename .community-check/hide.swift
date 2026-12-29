// An app with two windows that answers probehide: links, to see how macOS brings a hidden app's windows back.
// mode "none" opens nothing; "window" shows a third window as key; "keep" also puts the order from before hiding back.
import AppKit
let mode = CommandLine.arguments.contains("window") ? "window" : CommandLine.arguments.contains("keep") ? "keep" : "none"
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
    func application(_ a: NSApplication, open urls: [URL]) {
        start = Date(); say("open")
        if mode != "none" { let q = make("Quick", 250); q.makeKeyAndOrderFront(nil); say("after show"); NSApp.activate(ignoringOtherApps: true) }
        if mode == "keep" { for w in before.reversed() where w.title != "Quick" { w.order(.below, relativeTo: windows.last!.windowNumber) }; for w in before { w.order(.below, relativeTo: (before.firstIndex(of: w)! == 0 ? windows.last! : before[before.firstIndex(of: w)! - 1]).windowNumber) }; say("after keep") }
        for t in [1, 20, 50, 100, 200, 500, 1000, 2000] { DispatchQueue.main.asyncAfter(deadline: .now() + .milliseconds(t)) { self.say("later") } }
    }
}
MainActor.assumeIsolated { let delegate = Delegate(); NSApplication.shared.setActivationPolicy(.regular); NSApp.delegate = delegate; withExtendedLifetime(delegate) { NSApp.run() } }
