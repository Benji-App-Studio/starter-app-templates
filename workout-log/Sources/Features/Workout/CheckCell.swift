import SwiftUI

/// The commit of a set: a round 44 pt cell that turns success green while its tick is drawn.
struct CheckCell: View {
    let isDone: Bool
    let setNumber: Int
    let action: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Button(action: action) {
            ZStack {
                Tick()
                    .stroke(Theme.muted, style: Self.line)
                    .opacity(isDone ? 0 : 1)
                Tick()
                    .trim(from: 0, to: isDone ? 1 : 0)
                    .stroke(Theme.onAccent, style: Self.line)
                    .animation(Motion.reduced(isDone ? Motion.tick : Motion.quick, reduceMotion: reduceMotion), value: isDone)
            }
            .frame(width: Theme.Size.tick, height: Theme.Size.tick)
            .frame(width: Theme.Size.checkColumn - Theme.Spacing.xxs, height: Theme.Size.checkColumn - Theme.Spacing.xxs)
            .background(isDone ? Theme.success : Theme.raised, in: .circle)
            .overlay {
                Circle().strokeBorder(isDone ? Theme.success : Theme.hairline, lineWidth: Theme.Line.hairline)
            }
            .frame(width: Theme.Size.checkColumn, height: Theme.Size.checkColumn)
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel("Set \(setNumber) done")
        .accessibilityValue(isDone ? "Checked" : "Not checked")
        .accessibilityAddTraits(isDone ? [.isSelected] : [])
        .accessibilityHint(isDone ? "Double-tap to uncheck it." : "Double-tap to check it off and start the rest timer.")
    }

    private static let line = StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round)
}

/// A check mark, drawn from its short end.
nonisolated struct Tick: Shape {
    func path(in rect: CGRect) -> Path {
        Path { path in
            path.move(to: CGPoint(x: rect.minX + rect.width * 0.08, y: rect.minY + rect.height * 0.55))
            path.addLine(to: CGPoint(x: rect.minX + rect.width * 0.38, y: rect.minY + rect.height * 0.84))
            path.addLine(to: CGPoint(x: rect.minX + rect.width * 0.92, y: rect.minY + rect.height * 0.2))
        }
    }
}
