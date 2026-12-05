import SwiftUI

/// A timer still running from an earlier sheet, ticking live. Tap to open and stop it.
struct RunningTimerRow: View {
    let entry: LogEntry
    let open: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var pulse = false

    var body: some View {
        Button(action: open) {
            TimelineView(.periodic(from: .now, by: 1)) { context in
                HStack(spacing: Theme.Spacing.sm) {
                    Circle()
                        .fill(Theme.apricot)
                        .frame(width: 10, height: 10)
                        .opacity(pulse ? 0.35 : 1)
                    Text(entry.kind.isSleep ? "Sleeping" : "\(entry.kind.title)\(entry.timerSide.map { $0 == .single ? "" : " · \($0.title)" } ?? "")")
                        .font(Theme.Typeface.headline)
                    Spacer()
                    Text(Format.clock(Int(entry.duration(at: context.date))))
                        .font(Theme.Typeface.headline.monospacedDigit())
                        .contentTransition(.numericText())
                    Image(systemName: "chevron.right").font(.footnote.weight(.semibold))
                }
                .foregroundStyle(Theme.ink)
                .padding(.horizontal, Theme.Spacing.md)
                .frame(minHeight: 50)
                .background(Theme.apricotSoft, in: .rect(cornerRadius: Theme.Radius.control))
            }
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel("\(entry.kind.title) timer running")
        .accessibilityHint("Opens the timer")
        .onAppear {
            guard !reduceMotion else { return }
            withAnimation(.smooth(duration: 1.2).repeatForever(autoreverses: true)) { pulse = true }
        }
    }
}
