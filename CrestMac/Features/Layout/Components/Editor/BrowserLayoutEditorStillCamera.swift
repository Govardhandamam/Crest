import IOSurface
import Metal
import QuartzCore

/// Draws a layer and all under it into an image as Core Animation shows it on
/// screen. AppKit's own way to draw a view into an image leaves out every
/// filter: a locked Space's blur, the grey of an unloaded tab's icon and a
/// folder's depth.
@MainActor
final class BrowserLayoutEditorStillCamera {
    // MARK: - Static Variables

    /// The one camera, or nil on a Mac without Metal.
    static let shared = BrowserLayoutEditorStillCamera()

    // MARK: - Variables

    private let device: any MTLDevice
    private let queue: any MTLCommandQueue

    // MARK: - Initializers

    private init?() {
        guard let device = MTLCreateSystemDefaultDevice(), let queue = device.makeCommandQueue() else { return nil }
        self.device = device
        self.queue = queue
    }

    // MARK: - Actions - Drawing

    /// `layer` as an image a layer can show, drawn at `scale` in `colors`.
    func picture(of layer: CALayer, scale: CGFloat, colors: CGColorSpace?) -> IOSurfaceRef? {
        let size = layer.bounds.size
        let width = Int((size.width * scale).rounded())
        let height = Int((size.height * scale).rounded())
        guard width > 0, height > 0,
            let surface = IOSurfaceCreate(
                [
                    kIOSurfaceWidth: width, kIOSurfaceHeight: height, kIOSurfaceBytesPerElement: 4,
                    kIOSurfacePixelFormat: kCVPixelFormatType_32BGRA,
                ] as CFDictionary)
        else { return nil }
        let descriptor = MTLTextureDescriptor.texture2DDescriptor(
            pixelFormat: .bgra8Unorm, width: width, height: height, mipmapped: false)
        descriptor.usage = [.renderTarget, .shaderRead]
        guard let texture = device.makeTexture(descriptor: descriptor, iosurface: surface, plane: 0) else { return nil }
        var options: [AnyHashable: Any] = [kCARendererMetalCommandQueue: queue]
        if let colors {
            options[kCARendererColorSpace] = colors
            if let profile = colors.copyPropertyList() { IOSurfaceSetValue(surface, kIOSurfaceColorSpace, profile) }
        }
        let renderer = CARenderer(mtlTexture: texture, options: options)
        let frame = CGRect(x: 0, y: 0, width: width, height: height)
        borrow(layer) { layer in
            // Scaled to the image's pixels, and turned over, as the renderer
            // draws from the bottom up.
            let stand = CALayer()
            stand.bounds = CGRect(origin: .zero, size: size)
            stand.position = CGPoint(x: frame.midX, y: frame.midY)
            stand.transform = CATransform3DMakeScale(scale, -scale, 1)
            stand.addSublayer(layer)
            layer.position = CGPoint(x: stand.bounds.midX, y: stand.bounds.midY)
            let root = CALayer()
            root.frame = frame
            root.addSublayer(stand)
            renderer.layer = root
            renderer.bounds = frame
            CATransaction.flush()
            renderer.beginFrame(atTime: CACurrentMediaTime(), timeStamp: nil)
            renderer.addUpdate(frame)
            renderer.render()
            renderer.endFrame()
            renderer.layer = nil
        }
        // The renderer only hands its work to the queue.
        let end = queue.makeCommandBuffer()
        end?.commit()
        end?.waitUntilCompleted()
        return surface
    }

    /// Takes `layer` out of its window while `draw` runs, as the renderer draws
    /// none that is in one, and puts it back where it stood.
    private func borrow(_ layer: CALayer, _ draw: (CALayer) -> Void) {
        let parent = layer.superlayer
        let position = layer.position
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        layer.removeFromSuperlayer()
        draw(layer)
        layer.removeFromSuperlayer()
        layer.position = position
        parent?.addSublayer(layer)
        CATransaction.commit()
    }
}
