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
    /// Holds the stage, and is never shown: a view draws only in a window.
    private let backstage = NSWindow(contentRect: .zero, styleMask: .borderless, backing: .buffered, defer: true)
    /// Whether the image is being drawn, which lays the content out itself.
    private var isDrawing = false

    override var wantsUpdateLayer: Bool { true }

    // MARK: - Initializers

    override init(frame: NSRect) {
        super.init(frame: frame)
        wantsLayer = true
        layerContentsRedrawPolicy = .onSetNeedsDisplay
        setAccessibilityElement(false)
        stage.safeAreaRegions = []
        stage.sizingOptions = []
        stage.changed = { [weak self] in self?.redraw() }
        backstage.isReleasedWhenClosed = false
        backstage.isExcludedFromWindowsMenu = true
        backstage.backgroundColor = .clear
        backstage.isOpaque = false
        backstage.contentView = stage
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

    override func viewDidChangeBackingProperties() {
        super.viewDidChangeBackingProperties()
        redraw()
    }

    private func redraw() {
        guard !isDrawing else { return }
        needsDisplay = true
    }

    override func updateLayer() {
        guard let window, !bounds.isEmpty else { return }
        isDrawing = true
        defer { isDrawing = false }
        // On the screen the image shows on, so it is drawn at that screen's
        // scale and in its colours.
        backstage.setFrame(CGRect(origin: window.frame.origin, size: bounds.size), display: false)
        stage.layoutSubtreeIfNeeded()
        guard let image = stage.bitmapImageRepForCachingDisplay(in: stage.bounds) else { return }
        stage.cacheDisplay(in: stage.bounds, to: image)
        layer?.contents = image.cgImage
        layer?.contentsScale = window.backingScaleFactor
    }

    // MARK: - Actions - Input

    override func hitTest(_ point: NSPoint) -> NSView? { nil }
}
