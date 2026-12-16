import SwiftUI

/// The wake windows plan as a day: "Good morning at 7:00 AM", a window, Nap 1, a window, Nap 2 ...
/// "Goodnight at 7:00 PM". Tapping a window opens a wheel to change its length.
struct WakeWindowTimeline: View {
    @Binding var nap: NapDraft
    @Binding var open: String?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @ScaledMetric(relativeTo: .title3) private var column: CGFloat = 32

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            stop("Good morning at \(Format.minutesOfDay(nap.wake))", symbol: "icon-sunrise")
            ForEach(nap.windows.indices, id: \.self) { index in
                window(index)
                stop("Nap \(index + 1)", symbol: "icon-nap")
            }
            rail
            stop("Goodnight at \(Format.minutesOfDay(nap.bed))", symbol: "icon-night")
        }
        .padding(.horizontal, Theme.Spacing.lg)
        .padding(.vertical, Theme.Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.surface)
    }

    private func stop(_ title: String, symbol: String) -> some View {
        HStack(spacing: Theme.Spacing.sm) {
            Group {
                if symbol.contains("-") {
                    ArtIcon(name: symbol, size: column)
                } else {
                    Image(systemName: symbol).font(.title3.weight(.light)).foregroundStyle(Theme.ink)
                }
            }
            .frame(width: column)
            .accessibilityHidden(true)
            Text(title)
                .font(Theme.Typeface.rowLabel)
                .foregroundStyle(Theme.ink)
        }
        .frame(minHeight: 36)
    }

    private var rail: some View {
        Rectangle()
            .fill(Theme.ink.opacity(0.3))
            .frame(width: 1, height: Theme.Spacing.md)
            .frame(width: column)
    }

    private func window(_ index: Int) -> some View {
        let id = "window.\(index)"
        let isOpen = open == id
        return VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: Theme.Spacing.sm) {
                Rectangle()
                    .fill(Theme.ink.opacity(0.3))
                    .frame(width: 1)
                    .frame(width: column)
                Button {
                    withAnimation(Motion.card) { open = isOpen ? nil : id }
                } label: {
                    HStack(spacing: Theme.Spacing.xs) {
                        WakeWindowPill(minutes: nap.windows[index], isOpen: isOpen)
                        Text(isOpen ? "Done" : "wake window")
                            .font(Theme.Typeface.callout.weight(isOpen ? .medium : .regular))
                            .foregroundStyle(isOpen ? Theme.ink : Theme.secondary)
                    }
                    .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Wake window before nap \(index + 1)")
                .accessibilityValue(Format.duration(TimeInterval(nap.windows[index] * 60)))
            }
            .padding(.vertical, Theme.Spacing.xs)
            if isOpen {
                DurationWheel(minutes: $nap.windows.element(index, fallback: 120), range: 30...300)
                    .transition(Motion.rowTransition(reduceMotion: reduceMotion))
            }
        }
        .clipped()
        .sensoryFeedback(.selection, trigger: isOpen)
    }
}
