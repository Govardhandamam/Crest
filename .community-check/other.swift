// other <title> <x> <y>: an ordinary app with one window, standing in for the app a person is in.
import AppKit
let a = CommandLine.arguments
let app = NSApplication.shared
app.setActivationPolicy(.regular)
let w = NSWindow(contentRect: NSRect(x: Double(a[2])!, y: Double(a[3])!, width: 760, height: 520), styleMask: [.titled, .resizable], backing: .buffered, defer: false)
w.title = a[1]; w.backgroundColor = a[1] == "Source" ? .systemOrange : .systemTeal
w.makeKeyAndOrderFront(nil); app.activate(ignoringOtherApps: true); app.run()
