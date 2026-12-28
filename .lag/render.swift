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
let app = NSApplication.shared; app.setActivationPolicy(.accessory)
let size = CGSize(width: 380, height: 80)
MainActor.assumeIsolated {
    let shown = NSWindow(contentRect: CGRect(x: 200, y: 300, width: 380, height: 80), styleMask: .borderless, backing: .buffered, defer: false)
    shown.contentView = NSHostingView(rootView: Sample()); shown.orderFrontRegardless(); shown.level = .floating
    let hidden = NSWindow(contentRect: CGRect(origin: .zero, size: size), styleMask: .borderless, backing: .buffered, defer: true)
    hidden.isReleasedWhenClosed = false
    let box = NSView(frame: CGRect(origin: .zero, size: size)); box.wantsLayer = true
    let host = NSHostingView(rootView: Sample()); host.frame = box.bounds; host.sizingOptions = []; host.safeAreaRegions = []
    box.addSubview(host); hidden.contentView = box
    RunLoop.main.run(until: Date().addingTimeInterval(1))
    box.layoutSubtreeIfNeeded(); box.displayIfNeeded()
    let rep = host.bitmapImageRepForCachingDisplay(in: host.bounds)!; host.cacheDisplay(in: host.bounds, to: rep); save(rep.cgImage, "r1cache")
    guard let device = MTLCreateSystemDefaultDevice() else { return }
    @MainActor func render(_ root: CALayer, _ name: String, _ scale: CGFloat) {
        let start = CACurrentMediaTime()
        let w = Int(size.width * scale), h = Int(size.height * scale)
        let d = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .bgra8Unorm, width: w, height: h, mipmapped: false)
        d.usage = [.renderTarget, .shaderRead]; d.storageMode = .shared
        let texture = device.makeTexture(descriptor: d)!
        let queue = device.makeCommandQueue()!
        let renderer = CARenderer(mtlTexture: texture, options: [kCARendererColorSpace: CGColorSpace(name: CGColorSpace.sRGB)!, kCARendererMetalCommandQueue: queue])
        renderer.layer = root; renderer.bounds = CGRect(x: 0, y: 0, width: w, height: h)
        CATransaction.flush()
        renderer.beginFrame(atTime: CACurrentMediaTime(), timeStamp: nil); renderer.addUpdate(renderer.bounds); renderer.render(); renderer.endFrame()
        let done = queue.makeCommandBuffer()!; done.commit(); done.waitUntilCompleted()
        var bytes = [UInt8](repeating: 0, count: w * h * 4)
        texture.getBytes(&bytes, bytesPerRow: w * 4, from: MTLRegionMake2D(0, 0, w, h), mipmapLevel: 0)
        let image = CGImage(width: w, height: h, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: w * 4, space: CGColorSpace(name: CGColorSpace.sRGB)!,
            bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedFirst.rawValue | CGBitmapInfo.byteOrder32Little.rawValue),
            provider: CGDataProvider(data: Data(bytes) as CFData)!, decode: nil, shouldInterpolate: false, intent: .defaultIntent)
        save(image, name); print("STEP ms", (CACurrentMediaTime() - start) * 1000)
        renderer.layer = nil
    }
    let plain = CALayer(); plain.frame = CGRect(origin: .zero, size: size); plain.backgroundColor = NSColor.orange.cgColor
    render(plain, "r2plain", 1)
    let loose = NSHostingView(rootView: Sample()); loose.wantsLayer = true; loose.frame = CGRect(origin: .zero, size: size); loose.sizingOptions = []; loose.safeAreaRegions = []
    loose.layoutSubtreeIfNeeded(); loose.displayIfNeeded()
    if let l = loose.layer { render(l, "r3loose", 1) } else { print("STEP loose has no layer") }
    let layer = host.layer!; let parent = layer.superlayer
    layer.removeFromSuperlayer()
    render(layer, "r4taken", 1)
    let wrap = CALayer(); wrap.frame = CGRect(origin: .zero, size: size); wrap.isGeometryFlipped = true; wrap.addSublayer(layer)
    render(wrap, "r4wrapped", 1)
    layer.removeFromSuperlayer()
    // The stage's layer shown in another window, its view staying in the hidden one.
    let other = NSWindow(contentRect: CGRect(x: 200, y: 100, width: 380, height: 80), styleMask: .borderless, backing: .buffered, defer: false)
    let frame = NSView(frame: CGRect(origin: .zero, size: size)); frame.wantsLayer = true; other.contentView = frame; other.level = .floating
    other.orderFrontRegardless(); frame.layer!.addSublayer(layer); layer.frame = frame.bounds
    print("STEP flipped", host.isFlipped, layer.isGeometryFlipped, box.layer!.isGeometryFlipped, parent === box.layer)
    RunLoop.main.run(until: Date().addingTimeInterval(1))
    let still = ImageRenderer(content: Sample()); save(still.cgImage, "r5imagerenderer")
    let top = NSScreen.main!.frame.height
    let p = Process(); p.executableURL = URL(fileURLWithPath: "/usr/sbin/screencapture"); p.arguments = ["-x", "-R200,\(Int(top) - 380),380,80", "r0live.png"]
    try? p.run(); p.waitUntilExit()
    let q = Process(); q.executableURL = p.executableURL; q.arguments = ["-x", "-R200,\(Int(top) - 180),380,80", "r6moved.png"]
    try? q.run(); q.waitUntilExit()
}
