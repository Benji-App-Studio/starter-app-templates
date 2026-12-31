import SwiftUI

/// One card of the study stack at its place, with the way it came there: dealt at the start, or brought
/// back by undo.
struct StackedCard<Content: View>: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// 0 is the top card.
    let position: Int
    let arrival: CardArrival?
    @ViewBuilder var content: Content
    @State private var hasArrived: Bool

    init(position: Int, arrival: CardArrival?, @ViewBuilder content: () -> Content) {
        self.position = position
        self.arrival = arrival
        self.content = content()
        _hasArrived = State(initialValue: arrival == nil)
    }

    var body: some View {
        let start = hasArrived || reduceMotion ? nil : arrival
        content
            .scaleEffect(start?.scale ?? 1)
            .rotationEffect(.degrees(start?.angle ?? StudyStack.angle(at: position)))
            .offset(start?.offset ?? StudyStack.offset(at: position))
            .opacity(hasArrived || !reduceMotion ? 1 : 0)
            .onAppear {
                guard let arrival, !hasArrived else { return }
                withAnimation(Motion.reduced(arrival.animation, reduceMotion: reduceMotion)) { hasArrived = true }
            }
    }
}
