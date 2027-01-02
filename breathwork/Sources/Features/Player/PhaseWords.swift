import SwiftUI

/// The word of this moment, and one brass stud for each second of it. The studs go down as the seconds
/// pass, so the time left is seen without reading.
struct PhaseWords: View {
    let frame: BreathFrame
    let state: PlayerModel.State

    var body: some View {
        VStack(spacing: Theme.Spacing.sm) {
            Text(word)
                .font(Theme.Typeface.hero)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            HStack(spacing: 10) {
                let count = Int(ceil(frame.phase.seconds))
                ForEach(0..<count, id: \.self) { index in
                    Stud(isPressed: state != .ready && index >= frame.secondsLeft)
                }
            }
            .frame(height: 22)
            .opacity(state == .ready ? 0 : 1)
        }
        .accessibilityElement()
        .accessibilityLabel(state == .running ? "\(word), \(frame.secondsLeft) seconds" : word)
    }

    private var word: String {
        switch state {
        case .ready: "Sit easy"
        case .paused: "Paused"
        case .running, .finished: frame.phase.title
        }
    }
}

/// A brass button like those on the instrument.
private struct Stud: View {
    let isPressed: Bool

    var body: some View {
        ZStack {
            Circle().fill(Theme.ink.opacity(0.14)).frame(width: 20, height: 20)
            Circle()
                .fill(RadialGradient(colors: [Color(rgb: 0xF6E0A3), Theme.brass, Theme.brassEdge],
                                     center: .init(x: 0.38, y: 0.32), startRadius: 0, endRadius: 13))
                .frame(width: 18, height: 18)
                .scaleEffect(isPressed ? 0.35 : 1)
                .opacity(isPressed ? 0 : 1)
        }
        .animation(Motion.quick, value: isPressed)
    }
}
