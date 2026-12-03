import SwiftUI

/// The banner at the top of the shop that opens the paywall.
struct ProBanner: View {
    let action: () -> Void

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: Theme.Radius.card, style: .continuous)
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                Image(decorative: "icon-pie")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 64, height: 64)
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text("UNLOCK \(AppConfig.name.uppercased()) PRO")
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.onColor)
                    Text("PIES, TRIPLE COOKIES AND THE FANCY FURNITURE!")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.onColor)
                }
                .multilineTextAlignment(.leading)
                Spacer(minLength: 0)
            }
            .padding(Theme.Spacing.md)
            .background(shape.fill(Theme.coral))
            .overlay(shape.strokeBorder(Theme.ink, lineWidth: Theme.Stroke.ink))
            .background(shape.fill(Theme.ink).offset(y: Theme.Edge.card))
            .contentShape(shape)
        }
        .buttonStyle(PressStyle())
        .accessibilityHint("Opens the Pro plans")
    }
}
