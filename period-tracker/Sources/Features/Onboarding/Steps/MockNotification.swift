import SwiftUI

/// A lock-screen style notification card, drawn for the warm-up step.
struct MockNotification: View {
    let title: String
    let message: String

    var body: some View {
        HStack(alignment: .top, spacing: Theme.Spacing.sm) {
            Image("posy-welcome")
                .resizable()
                .scaledToFit()
                .frame(width: 32, height: 32)
                .background(Theme.accentSoft, in: .rect(cornerRadius: 8))
            VStack(alignment: .leading, spacing: 2) {
                HStack {
                    Text(title).font(Theme.Typeface.caption.weight(.semibold))
                    Spacer()
                    Text("now").font(Theme.Typeface.small).foregroundStyle(Theme.muted)
                }
                Text(message)
                    .font(Theme.Typeface.callout)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .foregroundStyle(Theme.ink)
        }
        .padding(Theme.Spacing.sm)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.row))
        .shadow(color: Theme.ink.opacity(0.08), radius: 12, y: 4)
        .dynamicTypeSize(...Theme.illustrationTypeLimit)
        .accessibilityElement(children: .combine)
    }
}
