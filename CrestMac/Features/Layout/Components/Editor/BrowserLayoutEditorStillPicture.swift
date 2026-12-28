import AppKit
import SwiftUI

/// `content` as an image of itself, at the size it is given. The editor's tray
/// shows live pieces scaled down, and SwiftUI lays a live piece out again
/// wherever it scrolls to; an image only moves. The content stays live out of
/// sight, and the image is drawn again when it changes.
struct BrowserLayoutEditorStillPicture<Content: View>: NSViewRepresentable {
    // MARK: - Variables

    @ViewBuilder let content: Content

    // MARK: - Actions - Hosting

    func makeNSView(context: Context) -> BrowserLayoutEditorStillPictureView {
        BrowserLayoutEditorStillPictureView()
    }

    func updateNSView(_ picture: BrowserLayoutEditorStillPictureView, context: Context) {
        picture.show(AnyView(content.environment(\.self, context.environment)))
    }
}

/// The view that shows the image, and has the content drawn again.
final class BrowserLayoutEditorStillPictureView: NSView {
    // MARK: - Types

    /// Holds the live content, and says when it has something new to show.
    private final class Stage: NSHostingView<AnyView> {
        var changed: (() -> Void)?

        override var needsLayout: Bool {
            didSet { if needsLayout { changed?() } }
        }
    }

    // MARK: - Variables

    private let stage = Stage(rootView: AnyView(EmptyView()))
    /// Holds the stage in its window.
    private let wings = NSView()
    /// Never shown: a view draws only in a window.
    private let backstage = NSWindow(contentRect: .zero, styleMask: .borderless, backing: .buffered, defer: true)
    /// Whether the image is due to be drawn again.
    private var isStale = false
    /// Whether it is being drawn, which lays the content out itself.
    private var isDrawing = false

    // MARK: - Initializers

    override init(frame: NSRect) {
        super.init(frame: frame)
        wantsLayer = true
        layerContentsRedrawPolicy = .never
        setAccessibilityElement(false)
        stage.safeAreaRegions = []
        stage.sizingOptions = []
        stage.changed = { [weak self] in self?.redraw() }
        backstage.isReleasedWhenClosed = false
        backstage.isExcludedFromWindowsMenu = true
        backstage.backgroundColor = .clear
        backstage.isOpaque = false
        wings.wantsLayer = true
        wings.addSubview(stage)
        backstage.contentView = wings
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Actions - Drawing

    func show(_ content: AnyView) {
        stage.rootView = content
        redraw()
    }

    override func setFrameSize(_ size: NSSize) {
        let changes = size != frame.size
        super.setFrameSize(size)
        if changes { redraw() }
    }

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        redraw()
    }

    override func viewDidChangeBackingProperties() {
        super.viewDidChangeBackingProperties()
        redraw()
    }

    /// Draws the image once, however many changes come together, and outside
    /// Core Animation's own pass, which the camera can't draw in.
    private func redraw() {
        guard !isStale, !isDrawing else { return }
        isStale = true
        RunLoop.main.perform(inModes: [.common]) { [weak self] in
            MainActor.assumeIsolated { self?.draw() }
        }
    }

    private func draw() {
        isStale = false
        guard let window, !bounds.isEmpty else { return }
        isDrawing = true
        defer { isDrawing = false }
        // On the screen the image shows on, so it is drawn at that screen's
        // scale and in its colours.
        backstage.setFrame(CGRect(origin: window.frame.origin, size: bounds.size), display: false)
        stage.frame = wings.bounds
        wings.layoutSubtreeIfNeeded()
        wings.displayIfNeeded()
        guard let live = stage.layer else { return }
        BrowserLayoutEditorStillCamera.shared?.draw(
            live, scale: window.backingScaleFactor,
            colors: window.colorSpace?.cgColorSpace ?? CGColorSpace(name: CGColorSpace.sRGB)
        ) { [weak self] image in
            self?.layer?.contents = image
        }
    }

    // MARK: - Actions - Input

    override func hitTest(_ point: NSPoint) -> NSView? { nil }
}
