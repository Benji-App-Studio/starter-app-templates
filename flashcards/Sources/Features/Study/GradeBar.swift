import SwiftUI

/// "Not quite" and "Got it", each with this session's count and the gap the card would get.
struct GradeBar: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let notQuiteCount: Int
    let gotItCount: Int
    let notQuiteGap: String
    let gotItGap: String
    let onGrade: (Grade) -> Void

    var body: some View {
        // Accessibility text sizes stack the two buttons so each title keeps a full line.
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(spacing: Theme.Spacing.xs))
            : AnyLayout(HStackLayout(spacing: Theme.Spacing.sm))
        layout {
            button(title: "Not quite", count: notQuiteCount, gap: notQuiteGap, color: Theme.warning, symbol: "xmark") {
                onGrade(.notQuite)
            }
            button(title: "Got it", count: gotItCount, gap: gotItGap, color: Theme.success, symbol: "checkmark") {
                onGrade(.gotIt)
            }
        }
    }

    private func button(title: String, count: Int, gap: String, color: Color, symbol: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 2) {
                HStack(spacing: Theme.Spacing.xs) {
                    Image(systemName: symbol).fontWeight(.bold)
                    Text(title).font(Theme.Typeface.headline)
                    Text("\(count)")
                        .font(Theme.Typeface.caption.weight(.bold))
                        .monospacedDigit()
                        .padding(.horizontal, 6)
                        .padding(.vertical, 1)
                        .background(color.opacity(0.18), in: .capsule)
                        .contentTransition(.numericText())
                }
                Text(gap)
                    .font(Theme.Typeface.caption)
                    .opacity(0.8)
            }
            .foregroundStyle(color)
            .frame(maxWidth: .infinity, minHeight: 64)
            .background(color.opacity(0.12), in: .rect(cornerRadius: Theme.Radius.card))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.card).strokeBorder(color.opacity(0.35))
            }
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel("\(title). Next review in \(gap)")
    }
}
