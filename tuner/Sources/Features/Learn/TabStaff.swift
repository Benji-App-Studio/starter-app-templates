import SwiftUI

/// Six tab lines with string 1 on top, and the fret number to play on its string.
struct TabStaff: View {
    let string: Int
    let fret: Int
    let isHeard: Bool

    var body: some View {
        VStack(spacing: 0) {
            ForEach(1...6, id: \.self) { line in
                ZStack {
                    Rectangle()
                        .fill(line == string ? Theme.accent.opacity(0.7) : Theme.muted.opacity(0.5))
                        .frame(height: line == string ? 2 : 1)
                    if line == string {
                        Text("\(fret)")
                            .font(Theme.Typeface.title3.monospacedDigit())
                            .foregroundStyle(isHeard ? Theme.onSuccess : Theme.onAccent)
                            .frame(width: Theme.Size.iconWell, height: Theme.Size.iconWell)
                            .background(isHeard ? Theme.success : Theme.accent, in: .circle)
                            .neonGlow(isHeard ? Theme.success : Theme.accent)
                    }
                }
                .frame(height: Theme.Spacing.lg + Theme.Spacing.xxs)
                .overlay(alignment: .leading) {
                    Text(["e", "B", "G", "D", "A", "E"][line - 1])
                        .font(Theme.Typeface.small.monospaced())
                        .foregroundStyle(Theme.muted)
                        .padding(.horizontal, Theme.Spacing.xxs)
                        .background(Theme.surface)
                }
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("String \(string), \(fret == 0 ? "open" : "fret \(fret)")")
    }
}
