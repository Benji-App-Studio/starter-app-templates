import SwiftUI

/// "2h 15m" in an outlined box: numbers large, unit letters small, the way a timer reads.
struct WakeWindowPill: View {
    let minutes: Int
    let isOpen: Bool

    var body: some View {
        let h = minutes / 60, m = minutes % 60
        HStack(alignment: .firstTextBaseline, spacing: 1) {
            if h > 0 {
                Text("\(h)").font(.title3)
                Text("h").font(Theme.Typeface.caption)
                    .padding(.trailing, m > 0 ? 6 : 0)
            }
            if m > 0 || h == 0 {
                Text("\(m)").font(.title3)
                Text("m").font(Theme.Typeface.caption)
            }
        }
        .monospacedDigit()
        .foregroundStyle(Theme.ink)
        .padding(.horizontal, Theme.Spacing.sm)
        .frame(minHeight: Theme.Size.minTap)
        .background(Theme.surface, in: .rect(cornerRadius: 6))
        .overlay {
            RoundedRectangle(cornerRadius: 6)
                .strokeBorder(isOpen ? Theme.accent : Theme.ink.opacity(0.7), lineWidth: isOpen ? 1.5 : 1)
        }
        .contentTransition(.numericText())
    }
}
