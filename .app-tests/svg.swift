import AppKit
import WebKit

// Does an ordinary web view on this machine draw an SVG on a canvas?
let script = try String(contentsOfFile: CommandLine.arguments[1], encoding: .utf8)
let svg = #"<svg xmlns="http://www.w3.org/2000/svg" width="32" height="32"><rect width="32" height="32" fill="blue"/></svg>"#
let steps: [(String, String)] = [
    ("whole", script),
    ("decode", "const i = new Image(); i.src = `data:image/svg+xml;base64,${svgBase64}`; await i.decode(); return 'decoded ' + i.naturalWidth;"),
    ("onload", "const i = new Image(); return await new Promise(r => { i.onload = () => r('loaded ' + i.naturalWidth); i.onerror = () => r('error'); i.src = `data:image/svg+xml;base64,${svgBase64}`; });"),
    ("canvas", "const c = document.createElement('canvas'); c.width = c.height = maximumPixelSize; const x = c.getContext('2d'); if (!x) return 'no context'; x.fillStyle = 'blue'; x.fillRect(0, 0, 99, 99); return c.toDataURL('image/png');"),
]
NSApplication.shared.setActivationPolicy(.accessory)
Task { @MainActor in
    for round in 1...3 {
        let configuration = WKWebViewConfiguration()
        configuration.websiteDataStore = .nonPersistent()
        let view = WKWebView(frame: CGRect(x: 0, y: 0, width: 400, height: 300), configuration: configuration)
        view.loadHTMLString("<p>Page</p>", baseURL: URL(string: "http://parent.localhost/"))
        while view.isLoading { try? await Task.sleep(for: .milliseconds(50)) }
        for (name, body) in steps {
            let start = Date()
            do {
                let value = try await view.callAsyncJavaScript(
                    body, arguments: ["svgBase64": Data(svg.utf8).base64EncodedString(), "maximumPixelSize": 128],
                    in: nil, contentWorld: .defaultClient)
                let text = value as? String ?? "nil"
                print(round, name, String(format: "%.2f", Date().timeIntervalSince(start)), text.count, text.prefix(60))
            } catch { print(round, name, "THREW", (error as NSError).userInfo["WKJavaScriptExceptionMessage"] ?? error) }
        }
    }
    exit(0)
}
Timer.scheduledTimer(withTimeInterval: 90, repeats: false) { _ in print("TIMED OUT"); exit(1) }
NSApplication.shared.run()
