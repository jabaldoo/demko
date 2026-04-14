import SwiftUI
import AppKit

struct CameraPreview: NSViewRepresentable {
    let image: CGImage?
    
    func makeNSView(context: Context) -> NSView {
        let view = NSView()
        let layer = CALayer()
        layer.contentsGravity = .resizeAspectFill
        view.layer = layer
        view.wantsLayer = true
        return view
    }
    
    func updateNSView(_ nsView: NSView, context: Context) {
        if let image = image {
            nsView.layer?.contents = image
        }
    }
}
