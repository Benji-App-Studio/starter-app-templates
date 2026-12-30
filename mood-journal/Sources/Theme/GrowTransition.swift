import SwiftUI

/// A plant growing into its next picture: the new one comes up out of the soil behind a soft edge
/// while the old one goes.
struct GrowTransition: Transition {
    func body(content: Content, phase: TransitionPhase) -> some View {
        GrowBody(content: content, phase: phase)
    }
}

private struct GrowBody<Content: View>: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let content: Content
    let phase: TransitionPhase

    var body: some View {
        let grown = phase != .willAppear || reduceMotion
        content
            .mask(alignment: .bottom) {
                GeometryReader { proxy in
                    LinearGradient(stops: [.init(color: .clear, location: 0), .init(color: .black, location: 0.3)],
                                   startPoint: .top, endPoint: .bottom)
                        .frame(height: proxy.size.height * 1.5)
                        .offset(y: grown ? -proxy.size.height * 0.5 : proxy.size.height)
                }
            }
            .scaleEffect(grown ? 1 : 0.9, anchor: .bottom)
            .opacity(phase == .didDisappear || (reduceMotion && !phase.isIdentity) ? 0 : 1)
            .transaction { if phase == .didDisappear { $0.animation = Motion.leave } }
    }
}
