import SwiftUI

/// A lock-screen style notification, showing what a reminder looks like.
struct NotificationPreview: View {
    let title: String
    let message: String

    var body: some View {
        HStack(alignment: .top, spacing: Theme.Spacing.sm) {
            Image("pip-face")
                .resizable()
                .scaledToFit()
                .padding(4)
                .frame(width: 38, height: 38)
                .background(Theme.accentWash, in: .rect(cornerRadius: 9))
            VStack(alignment: .leading, spacing: 2) {
                HStack {
                    Text(AppConfig.name.uppercased())
                        .font(Theme.Typeface.tinyLabel)
                        .foregroundStyle(Theme.secondary)
                    Spacer()
                    Text("now")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                }
                Text(title).font(Theme.Typeface.headline).foregroundStyle(Theme.ink)
                Text(message).font(Theme.Typeface.subheadline).foregroundStyle(Theme.ink)
            }
        }
        .padding(Theme.Spacing.sm)
        .background(.regularMaterial, in: .rect(cornerRadius: Theme.Radius.control))
        .shadow(color: .black.opacity(0.08), radius: 12, y: 4)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Example reminder: \(title). \(message)")
    }
}
