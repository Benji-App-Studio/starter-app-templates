import SwiftUI

/// Two panels at the top of the paywall: Biscuit nipping ("Before") and Biscuit celebrating
/// ("After").
struct BeforeAfterArt: View {
    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            panel(pose: .nipping, label: "Before", symbol: "xmark", fill: Theme.well, tint: Theme.danger)
            panel(pose: .celebrate, label: "After", symbol: "checkmark", fill: Theme.mintSoft, tint: Theme.mint)
        }
        .dynamicTypeSize(...Theme.illustrationTypeLimit)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Before: a nipping puppy. After: a happy, calm puppy.")
    }

    private func panel(pose: MascotPose, label: String, symbol: String, fill: Color, tint: Color) -> some View {
        VStack(spacing: Theme.Spacing.xs) {
            Mascot(pose: pose, size: Theme.Size.thumb * 1.8)
            Label(label, systemImage: symbol)
                .font(Theme.Typeface.badge)
                .foregroundStyle(tint)
                .padding(.horizontal, Theme.Spacing.sm)
                .padding(.vertical, Theme.Spacing.xxs)
                .background(Theme.surface, in: .capsule)
        }
        .padding(Theme.Spacing.sm)
        .frame(maxWidth: .infinity)
        .background(fill, in: .rect(cornerRadius: Theme.Radius.card))
    }
}
