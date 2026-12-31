import SwiftUI

/// "Not quite" and "Got it" on the sides a card is thrown to, each with the gap the card would get.
struct GradeBar: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let notQuiteGap: String
    let gotItGap: String
    let onGrade: (Grade) -> Void

    var body: some View {
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(spacing: Theme.Spacing.xs))
            : AnyLayout(HStackLayout(spacing: Theme.Spacing.sm))
        layout {
            button("Not quite", symbol: "arrow.uturn.left", gap: notQuiteGap, color: Theme.warning) { onGrade(.notQuite) }
            button("Got it", symbol: "checkmark", gap: gotItGap, color: Theme.success) { onGrade(.gotIt) }
        }
    }

    private func button(_ title: String, symbol: String, gap: String, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                Image(systemName: symbol)
                    .font(.system(size: 15, weight: .heavy))
                    .foregroundStyle(.white)
                    .frame(width: 32, height: 32)
                    .background(color, in: .circle)
                VStack(alignment: .leading, spacing: 0) {
                    Text(title)
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.ink)
                    Text(gap)
                        .font(Theme.Typeface.caption)
                        .monospacedDigit()
                        .foregroundStyle(Theme.secondary)
                }
            }
            .frame(maxWidth: .infinity, minHeight: 64)
            .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.row))
            .contentShape(.rect(cornerRadius: Theme.Radius.row))
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel("\(title). Next review in \(gap)")
    }
}
