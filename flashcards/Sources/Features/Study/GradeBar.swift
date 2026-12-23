import SwiftUI

/// "Not quite" and "Got it" between this session's counts, each showing the gap the card would get.
struct GradeBar: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let notQuiteCount: Int
    let gotItCount: Int
    let notQuiteGap: String
    let gotItGap: String
    let onGrade: (Grade) -> Void

    var body: some View {
        Group {
            if typeSize.isAccessibilitySize {
                // Accessibility text sizes stack the two buttons so each title keeps a full line.
                VStack(spacing: Theme.Spacing.xs) {
                    pill("Not quite", count: notQuiteCount, inline: true, gap: notQuiteGap, color: Theme.warning) { onGrade(.notQuite) }
                    pill("Got it", count: gotItCount, inline: true, gap: gotItGap, color: Theme.success) { onGrade(.gotIt) }
                }
            } else {
                HStack(spacing: Theme.Spacing.xs) {
                    tally(notQuiteCount, color: Theme.warning)
                    pill("Not quite", count: notQuiteCount, gap: notQuiteGap, color: Theme.warning) { onGrade(.notQuite) }
                    pill("Got it", count: gotItCount, gap: gotItGap, color: Theme.success) { onGrade(.gotIt) }
                    tally(gotItCount, color: Theme.success)
                }
            }
        }
        .padding(Theme.Spacing.xs)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
    }

    private func tally(_ count: Int, color: Color) -> some View {
        Text("\(count)")
            .font(Theme.Typeface.headline)
            .monospacedDigit()
            .foregroundStyle(color)
            .contentTransition(.numericText())
            .frame(minWidth: 36)
            .accessibilityHidden(true)
    }

    /// `inline` puts this session's count in the title, for the stacked layout that has no tallies.
    private func pill(_ title: String, count: Int, inline: Bool = false, gap: String, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 1) {
                Text(inline ? "\(title) · \(count)" : title)
                    .font(Theme.Typeface.headline)
                Text(gap)
                    .font(Theme.Typeface.caption)
                    .opacity(0.75)
            }
            .foregroundStyle(color)
            .frame(maxWidth: .infinity, minHeight: 56)
            .background(color.opacity(0.12), in: .rect(cornerRadius: Theme.Radius.control))
            .contentShape(.rect(cornerRadius: Theme.Radius.control))
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel("\(title). Next review in \(gap)")
        .accessibilityValue("\(count) this session")
    }
}
