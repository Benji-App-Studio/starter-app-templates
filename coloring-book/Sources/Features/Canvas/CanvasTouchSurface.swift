import SwiftUI

/// Bridges `TouchPad` into SwiftUI and turns its points into page pixels for the engine.
struct CanvasTouchSurface: UIViewRepresentable {
    let engine: CanvasEngine
    let viewport: CanvasViewport
    let twoFingerUndo: Bool
    /// When set, the next tap reads a color off the page instead of painting.
    let onSample: ((CGPoint) -> Void)?

    func makeUIView(context: Context) -> TouchPad {
        let pad = TouchPad()
        configure(pad)
        return pad
    }

    func updateUIView(_ pad: TouchPad, context: Context) {
        configure(pad)
    }

    private func configure(_ pad: TouchPad) {
        let engine = engine
        let viewport = viewport
        let onSample = onSample
        let page: (CGPoint) -> CGPoint = { viewport.pagePoint($0, pageSide: CanvasEngine.side) }

        pad.onBegin = { point in
            guard onSample == nil else { return }
            engine.beginStroke(at: page(point))
        }
        pad.onMove = { point in
            guard onSample == nil else { return }
            engine.continueStroke(to: page(point))
        }
        pad.onEnd = { point, isTap in
            if let onSample {
                if isTap { onSample(page(point)) }
                return
            }
            if engine.tool == .fill {
                if isTap { engine.fill(at: page(point)) }
            } else {
                engine.endStroke()
            }
        }
        pad.onCancel = { engine.cancelStroke() }
        pad.onZoom = { factor, anchor in viewport.zoom(by: factor, anchor: anchor) }
        pad.onPan = { translation in viewport.pan(by: translation) }
        pad.onTwoFingerTap = twoFingerUndo ? { engine.undo() } : {}
        pad.onThreeFingerTap = twoFingerUndo ? { engine.redo() } : {}
    }
}
