import SwiftUI

/// The quiet strip under an empty amount: "Use last amount: 120 mL?" with an outlined Yes.
struct UseLastAmountRow: View {
    let millilitres: Double
    let use: () -> Void
    @Environment(AppModel.self) private var model

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Text("Use last amount: \(model.volumeUnit.format(millilitres))?")
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.secondary)
            Spacer(minLength: Theme.Spacing.xs)
            Button(action: use) {
                Text("Yes")
                    .font(Theme.Typeface.caption.weight(.medium))
                    .foregroundStyle(Theme.ink)
                    .padding(.horizontal, Theme.Spacing.md)
                    .frame(minHeight: 28)
                    .overlay { RoundedRectangle(cornerRadius: 5).strokeBorder(Theme.ink.opacity(0.6), lineWidth: 1) }
                    .frame(minHeight: Theme.Size.minTap)
                    .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
            .accessibilityLabel("Use last amount, \(model.volumeUnit.format(millilitres))")
        }
        .padding(.horizontal, Theme.Spacing.lg)
        .frame(maxWidth: .infinity, minHeight: Theme.Size.minTap)
        .background(Theme.raised.opacity(0.6))
    }
}
