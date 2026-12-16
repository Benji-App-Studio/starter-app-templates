import SwiftUI

/// A centred card with a big gradient ring around a symbol, a title, a message, one capsule
/// button and an optional quiet second choice. Used for "Want Us to Remind You When Your Trial
/// Ends?" and "Great! Notifications Enabled".
struct RingDialog: View {
    let symbol: String
    let ring: [Color]
    let title: String
    let message: String
    let primary: String
    var secondary: String?
    let onPrimary: () -> Void
    var onSecondary: () -> Void = {}

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            ZStack {
                Circle()
                    .strokeBorder(AngularGradient(colors: ring + [ring[0]], center: .center), lineWidth: 10)
                Image(systemName: symbol)
                    .font(.system(size: 40, weight: .semibold))
                    .foregroundStyle(ring[0])
            }
            .frame(width: Theme.Size.ring, height: Theme.Size.ring)
            .padding(.top, Theme.Spacing.xs)
            .accessibilityHidden(true)
            VStack(spacing: Theme.Spacing.xs) {
                Text(title)
                    .font(Theme.Typeface.heading)
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                Text(message)
                    .font(Theme.Typeface.subheadline)
                    .foregroundStyle(Theme.ink.opacity(0.8))
            }
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            Button(action: onPrimary) {
                Text(primary)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.onAccent)
                    .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget + 4)
                    .background(Theme.accent, in: .capsule)
            }
            .buttonStyle(PressStyle())
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.top, Theme.Spacing.xs)
            if let secondary {
                Button(secondary, action: onSecondary)
                    .font(Theme.Typeface.label)
                    .foregroundStyle(Theme.secondary)
                    .frame(minHeight: Theme.Size.tapTarget)
            }
        }
        .padding(Theme.Spacing.lg)
        .frame(width: Theme.Size.dialogWidth)
        .background {
            RoundedRectangle(cornerRadius: Theme.Radius.sheet)
                .fill(LinearGradient(colors: [ring[0].opacity(0.12), Theme.card], startPoint: .top, endPoint: .center))
                .background(Theme.card, in: .rect(cornerRadius: Theme.Radius.sheet))
        }
        .shadow(color: .black.opacity(0.18), radius: 24, y: 10)
        .dynamicTypeSize(...Theme.Size.fixedControlType)
        .accessibilityElement(children: .contain)
        .accessibilityAddTraits(.isModal)
    }
}
