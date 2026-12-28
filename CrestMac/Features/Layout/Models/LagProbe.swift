import AppKit

/// Temporary measuring aid. Never merged.
@MainActor enum LagProbe {
    static let path = ProcessInfo.processInfo.environment["CREST_LAG_PROBE"]
    static let fixes = Set((ProcessInfo.processInfo.environment["CREST_LAG_FIX"] ?? "").split(separator: ",").map(String.init))
    static var counts: [String: Int] = [:]
    static var busy: [Double] = []
    static var ticks: [Double] = []
    static var woke = 0.0
    static var last = 0.0
    static var sources: [any DispatchSourceSignal] = []
    static var link: CADisplayLink?
    final class Ticker: NSObject {
        @MainActor @objc func tick(_ l: CADisplayLink) {
            let now = CACurrentMediaTime()
            if last > 0 { ticks.append((now - last) * 1000) }
            last = now
        }
    }
    static let ticker = Ticker()

    static func count(_ name: String) { if path != nil { counts[name, default: 0] += 1 } }
    static func has(_ fix: String) -> Bool { fixes.contains(fix) }

    static func start() {
        guard path != nil, sources.isEmpty else { return }
        for (sig, dumps) in [(SIGUSR1, false), (SIGUSR2, true)] {
            signal(sig, SIG_IGN)
            let s = DispatchSource.makeSignalSource(signal: sig, queue: .main)
            s.setEventHandler { MainActor.assumeIsolated { if dumps { dump() }; reset() } }
            s.resume(); sources.append(s)
        }
        let begin = CFRunLoopObserverCreateWithHandler(nil, CFRunLoopActivity.afterWaiting.rawValue, true, .min) { _, _ in
            MainActor.assumeIsolated { woke = CACurrentMediaTime() } }
        let end = CFRunLoopObserverCreateWithHandler(nil, CFRunLoopActivity.beforeWaiting.rawValue, true, .max) { _, _ in
            MainActor.assumeIsolated { if woke > 0 { busy.append((CACurrentMediaTime() - woke) * 1000) }; woke = 0 } }
        CFRunLoopAddObserver(CFRunLoopGetMain(), begin, .commonModes)
        CFRunLoopAddObserver(CFRunLoopGetMain(), end, .commonModes)
        link = NSScreen.main?.displayLink(target: ticker, selector: #selector(Ticker.tick(_:)))
        link?.add(to: .main, forMode: .common)
    }
    static func reset() { counts = [:]; busy = []; ticks = []; last = 0 }
    static func stat(_ v: [Double]) -> String {
        guard !v.isEmpty else { return "none" }
        let s = v.sorted()
        func q(_ p: Double) -> Double { s[min(s.count - 1, Int(Double(s.count) * p))] }
        let total = s.reduce(0, +)
        let over = [8.34, 17.5, 25.0].map { limit in s.filter { $0 > limit }.count }
        return String(format: "n=%d sum=%.0f p50=%.2f p95=%.2f p99=%.2f max=%.1f", s.count, total, q(0.5), q(0.95), q(0.99), s[s.count - 1])
            + " over8=\(over[0]) over17=\(over[1]) over25=\(over[2])"
    }
    static func dump() {
        let named = counts.sorted { $0.key < $1.key }.map { "\($0.key)=\($0.value)" }.joined(separator: " ")
        let line = "BUSY \(stat(busy))\nTICKS \(stat(ticks))\nCOUNTS \(named)\n"
        if let path, let h = FileHandle(forWritingAtPath: path) { h.seekToEndOfFile(); h.write(Data(line.utf8)); try? h.close() }
    }
}

import SwiftUI

/// Temporary: the geometry reports a picture can do without.
private struct LagReport<T: Equatable & Sendable>: ViewModifier {
    let transform: @Sendable (GeometryProxy) -> T
    let action: (T, T) -> Void
    @Environment(\.browserLayoutIsPicture) private var isPicture
    func body(content: Content) -> some View {
        if isPicture, LagProbe.has("quiet") {
            content
        } else {
            content.onGeometryChange(for: T.self, of: transform) { old, new in
                if isPicture { LagProbe.count("picture.report") }
                action(old, new)
            }
        }
    }
}
extension View {
    func lagGeometryChange<T: Equatable & Sendable>(
        for type: T.Type, of transform: @escaping @Sendable (GeometryProxy) -> T, action: @escaping (T) -> Void
    ) -> some View { modifier(LagReport(transform: transform, action: { action($1) })) }
    func lagGeometryChange<T: Equatable & Sendable>(
        for type: T.Type, of transform: @escaping @Sendable (GeometryProxy) -> T, action: @escaping (T, T) -> Void
    ) -> some View { modifier(LagReport(transform: transform, action: action)) }
}

/// Temporary: content drawn once into an image.
struct LagImage<Content: View>: View {
    let content: Content
    let fills: Bool
    @Environment(\.self) private var environment
    @State private var image: NSImage?
    var body: some View {
        if let image {
            if fills { Image(nsImage: image).resizable() } else { Image(nsImage: image) }
        } else {
            content.background {
                GeometryReader { proxy in
                    Color.clear.onAppear {
                        let size = proxy.size
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { draw(size) }
                    }
                }
            }
        }
    }
    private func draw(_ size: CGSize) {
        let start = CACurrentMediaTime()
        let host = NSHostingView(rootView: AnyView(content.frame(width: size.width, height: size.height).environment(\.self, environment)))
        host.safeAreaRegions = []
        let window = NSWindow(contentRect: CGRect(origin: .zero, size: size), styleMask: .borderless, backing: .buffered, defer: true)
        window.isReleasedWhenClosed = false
        window.backgroundColor = .clear
        window.contentView = host
        host.layoutSubtreeIfNeeded()
        guard let rep = host.bitmapImageRepForCachingDisplay(in: host.bounds) else { return }
        host.cacheDisplay(in: host.bounds, to: rep)
        let made = NSImage(size: size)
        made.addRepresentation(rep)
        image = made
        print("LAGIMAGE \(size) \(rep.pixelsWide) \((CACurrentMediaTime() - start) * 1000) ms")
    }
}
