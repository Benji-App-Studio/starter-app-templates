import SwiftUI

/// A drawn sample of the notification, with a second one tucked behind it.
struct NotificationPreview: View {
    let text: String

    var body: some View {
        ZStack(alignment: .top) {
            RoundedRectangle(cornerRadius: Theme.Radius.card)
                .fill(Theme.surface.opacity(0.6))
                .padding(.horizontal, Theme.Spacing.md)
                .offset(y: Theme.Spacing.xs)
            HStack(alignment: .top, spacing: Theme.Spacing.sm) {
                Image("icon-primary")
                    .resizable()
                    .frame(width: 36, height: 36)
                    .clipShape(.rect(cornerRadius: 9))
                VStack(alignment: .leading, spacing: 2) {
                    HStack {
                        Text(AppConfig.name).font(Theme.Typeface.subheadline.weight(.semibold))
                        Spacer()
                        Text("now").font(Theme.Typeface.caption).foregroundStyle(Theme.muted)
                    }
                    Text(text)
                        .font(Theme.Typeface.subheadline)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .foregroundStyle(Theme.ink)
            }
            .padding(Theme.Spacing.md)
            .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
            .shadow(color: .black.opacity(0.08), radius: 10, y: 3)
        }
        .padding(.bottom, Theme.Spacing.xs)
        .dynamicTypeSize(...Theme.denseTypeLimit)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Sample notification: \(text)")
    }
}
