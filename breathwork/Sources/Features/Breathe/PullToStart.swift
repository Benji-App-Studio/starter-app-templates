import SwiftUI

/// The instrument on its page. Pull either end outwards: the bellows follows the finger, and when it is
/// open far enough, letting go starts the session.
struct PullToStart: View {
    let paper: BellowsPaper
    let title: String
    let start: () -> Void

    @Environment(InstrumentStage.self) private var stage
    @GestureState(resetTransaction: Transaction(animation: Motion.release)) private var pull = 0.0
    @State private var opened = false
    /// Let go to start: the instrument flies off as open as it is now.
    @State private var isStarting = false
    private static let enough = 0.62

    private var level: Double { PaperedConcertina.rest + pull * (1 - PaperedConcertina.rest) }

    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
            GeometryReader { proxy in
                PaperedConcertina(level: level, paper: paper)
                    .instrumentSpot(.breathe)
                    .contentShape(.rect)
                    .simultaneousGesture(drag(width: proxy.size.width))
            }
            .containerRelativeFrame(.vertical) { height, _ in min(210, max(140, height * 0.25)) }
            Text(pull > Self.enough ? "Let go to start" : "Pull it open, or press Start")
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.secondary)
                .frame(maxWidth: .infinity)
                .accessibilityHidden(true)
        }
        .onChange(of: level, initial: true) { _, now in if !isStarting { stage.level = now } }
        .onChange(of: paper, initial: true) { _, now in stage.paper = now }
        .onChange(of: pull > Self.enough) { _, now in opened = now }
        .sensoryFeedback(.impact(weight: .medium), trigger: opened) { _, now in now }
        .accessibilityElement()
        .accessibilityLabel("Your concertina with \(title)")
        .accessibilityAddTraits(.isButton)
        .accessibilityAction(.default, start)
    }

    private func drag(width: CGFloat) -> some Gesture {
        DragGesture(minimumDistance: 14)
            .updating($pull) { value, pull, _ in pull = amount(value, width: width) }
            .onEnded { value in
                guard amount(value, width: width) > Self.enough else { return }
                isStarting = true
                start()
            }
    }

    /// Outwards counts, from whichever side the finger started. An up and down move is a scroll.
    private func amount(_ value: DragGesture.Value, width: CGFloat) -> Double {
        let outwards = value.startLocation.x > width / 2 ? value.translation.width : -value.translation.width
        guard outwards > abs(value.translation.height) * 0.8 else { return 0 }
        return min(1.05, max(0, outwards / (width * 0.34)))
    }
}
