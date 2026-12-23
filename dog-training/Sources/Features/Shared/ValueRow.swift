import SwiftUI

/// "Duration ……… 30 min ›": a label on the left and its value on the right, 76 pt tall over a
/// hairline. Tapping it opens the value's picker.
struct ValueRow: View {
    let title: String
    let value: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 0) {
                HStack(spacing: Theme.Spacing.sm) {
                    Text(title)
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.ink)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Text(value)
                        .font(Theme.Typeface.body.monospacedDigit())
                        .foregroundStyle(Theme.muted)
                        .multilineTextAlignment(.trailing)
                    Image(systemName: "chevron.right")
                        .font(.footnote.weight(.bold))
                        .foregroundStyle(Theme.muted)
                        .accessibilityHidden(true)
                }
                .frame(maxHeight: .infinity)
                Rectangle()
                    .fill(Theme.hairline)
                    .frame(height: Theme.Stroke.hairline)
            }
            .frame(minHeight: Theme.Size.lessonRow)
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityElement(children: .combine)
        .accessibilityHint("Opens a picker")
    }
}
