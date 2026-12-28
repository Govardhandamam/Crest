import AppKit
import SwiftUI
import Metal
import QuartzCore
struct Flap: NSViewRepresentable {
    func makeNSView(context: Context) -> NSView {
        let v = NSView(); v.wantsLayer = true
        let l = CALayer(); l.frame = CGRect(x: 10, y: 5, width: 60, height: 40); l.backgroundColor = NSColor.systemTeal.cgColor
        var t = CATransform3DIdentity; t.m34 = -1 / 120; l.transform = CATransform3DRotate(t, 0.9, 1, 0, 0)
        v.layer!.addSublayer(l); return v
    }
    func updateNSView(_ v: NSView, context: Context) {}
}
struct Sample: View {
    var body: some View {
        HStack(spacing: 12) {
            VStack { Text("Top text").font(.caption.bold()); Text("Bottom") }.foregroundStyle(.white)
            Circle().fill(.red).frame(width: 40).saturation(0.1)
            Text("Secret").foregroundStyle(.white).blur(radius: 5)
            Flap().frame(width: 80, height: 50)
            Image(systemName: "shield.fill").foregroundStyle(.orange).shadow(color: .black, radius: 4)
            Rectangle().fill(.ultraThinMaterial).frame(width: 30, height: 40)
        }
        .frame(width: 380, height: 80).background(Color.indigo.opacity(0.6)).clipShape(.rect(cornerRadius: 16))
        .environment(\.colorScheme, .dark)
    }
}
@MainActor func save(_ image: CGImage?, _ name: String) {
    guard let image else { print("STEP none", name); return }
    let rep = NSBitmapImageRep(cgImage: image)
    try? rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: name + ".png"))
    print("STEP", name, image.width, image.height)
}

@Observable final class Flag { var on = false }
let flag = Flag()
struct Changing: View { var body: some View { Sample().overlay(alignment: .topLeading) { if flag.on { Color.green.frame(width: 30, height: 80) } } } }
@main struct Main { static func main() {
let app = NSApplication.shared; app.setActivationPolicy(.accessory)
MainActor.assumeIsolated {
    let shown = NSWindow(contentRect: CGRect(x: 200, y: 300, width: 380, height: 170), styleMask: .borderless, backing: .buffered, defer: false)
    shown.contentView = NSHostingView(rootView: VStack(spacing: 10) { Sample(); BrowserLayoutEditorStillPicture { Changing() }.frame(width: 380, height: 80) })
    shown.level = .floating; shown.orderFrontRegardless()
    func snap(_ name: String) {
        RunLoop.main.run(until: Date().addingTimeInterval(1))
        let top = Int(NSScreen.main!.frame.height)
        let p = Process(); p.executableURL = URL(fileURLWithPath: "/usr/sbin/screencapture"); p.arguments = ["-x", "-R200,\(top - 470),380,170", name]
        try? p.run(); p.waitUntilExit()
    }
    snap("r0first.png"); flag.on = true; snap("r1changed.png"); flag.on = false; snap("r2back.png")
    let box = NSWindow(contentRect: CGRect(x: 0, y: 0, width: 380, height: 80), styleMask: .borderless, backing: .buffered, defer: true)
    box.isReleasedWhenClosed = false
    let v = NSView(); v.wantsLayer = true; box.contentView = v; let h = NSHostingView(rootView: Sample()); h.frame = v.bounds; v.addSubview(h)
    v.layoutSubtreeIfNeeded(); v.displayIfNeeded()
    let colors = CGColorSpace(name: CGColorSpace.displayP3)!
    func times(_ name: String, _ draw: (CALayer) -> Void) {
        var all: [Double] = []
        for i in 0..<20 {
            h.frame = CGRect(x: 0, y: 0, width: 300 + 4 * i, height: 80); v.layoutSubtreeIfNeeded(); v.displayIfNeeded()
            let t = CACurrentMediaTime(); draw(h.layer!); all.append((CACurrentMediaTime() - t) * 1000)
            RunLoop.main.run(until: Date().addingTimeInterval(0.01))
        }
        print("STEP", name, String(format: "sum=%.0f max=%.1f", all.reduce(0, +), all.max()!), all.map { String(format: "%.1f", $0) }.joined(separator: " "))
    }
    for round in 0..<4 {
        times("old\(round)") { OldCamera.shared!.draw($0, scale: 1, colors: colors) { _ in } }
        times("new\(round)") { BrowserLayoutEditorStillCamera.shared!.draw($0, scale: 1, colors: colors) { _ in } }
    }
    print("STEP windows", CGWindowListCopyWindowInfo([.optionAll], kCGNullWindowID).map { ($0 as! [[String: Any]]).filter { $0["kCGWindowOwnerPID"] as? Int32 == getpid() }.count } ?? -1)
}
} }
