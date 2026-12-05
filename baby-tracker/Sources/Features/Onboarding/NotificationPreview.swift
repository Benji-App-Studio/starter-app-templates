import SwiftUI

/// A static lock-screen style banner showing what a notification will look like.
struct NotificationPreview: View {
    let title: String
    let detail: String

    var body: some View {
        HStack(alignment: .top, spacing: Theme.Spacing.sm) {
            Image("art-mark")
                .resizable()
                .scaledToFit()
                .frame(width: 36, height: 36)
                .background(Theme.background, in: .rect(cornerRadius: 9))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                HStack {
                    Text(AppConfig.name).font(Theme.Typeface.micro.weight(.semibold)).foregroundStyle(Theme.secondary)
                    Spacer()
                    Text("now").font(Theme.Typeface.micro).foregroundStyle(Theme.muted)
                }
                Text(title).font(Theme.Typeface.callout.weight(.semibold)).foregroundStyle(Theme.ink)
                Text(detail).font(Theme.Typeface.callout).foregroundStyle(Theme.secondary)
            }
        }
        .padding(Theme.Spacing.sm)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
        .shadow(color: Theme.ink.opacity(0.08), radius: 12, y: 4)
        .accessibilityElement(children: .combine)
    }
}
