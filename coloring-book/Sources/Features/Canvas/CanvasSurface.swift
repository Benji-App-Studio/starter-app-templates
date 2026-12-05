import SwiftUI

/// The desk with the page on it: paper, paint, the stroke under the finger, then the line work.
struct CanvasSurface: View {
    let engine: CanvasEngine
    let viewport: CanvasViewport
    let twoFingerUndo: Bool
    var onSample: ((CGPoint) -> Void)?

    /// Space between the page and the edge of the desk at scale 1.
    private let margin = Theme.Spacing.sm

    var body: some View {
        GeometryReader { proxy in
            let base = max(1, min(proxy.size.width, proxy.size.height) - margin * 2)
            ZStack {
                PageLayers(engine: engine)
                    .frame(width: base, height: base)
                    .scaleEffect(viewport.scale)
                    .offset(viewport.offset)
                    .shadow(color: .black.opacity(0.08), radius: 6, y: 2)
                CanvasTouchSurface(engine: engine, viewport: viewport, twoFingerUndo: twoFingerUndo, onSample: onSample)
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
            .clipped()
            .onChange(of: base, initial: true) { _, side in viewport.baseSide = side }
        }
        .accessibilityElement()
        .accessibilityIdentifier("canvas-page")
        .accessibilityLabel("Coloring page")
        .accessibilityHint("Tap an area to fill it, or draw with a brush. Pinch with two fingers to zoom.")
    }
}
