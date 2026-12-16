import SwiftUI

/// A lock-screen style notification, showing what a reminder looks like.
struct NotificationPreview: View {
    let title: String
    let message: String
    /// One line: icon, title and time, as a banner shows at a glance.
    var compact = false

    var body: some View {
        if compact { banner } else { full }
    }

    private var banner: some View {
        HStack(spacing: Theme.Spacing.sm) {
            icon
            Text(title)
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
                .lineLimit(2)
                .minimumScaleFactor(Theme.Scale.line)
            Spacer(minLength: Theme.Spacing.xs)
            Text("now")
                .font(Theme.Typeface.subheadline)
                .foregroundStyle(Theme.secondary)
        }
        .padding(Theme.Spacing.md)
        .frame(minHeight: Theme.Size.bannerHeight)
        .background(.regularMaterial, in: .rect(cornerRadius: Theme.Radius.card))
        .shadow(color: .black.opacity(0.06), radius: 10, y: 3)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Example reminder: \(title)")
    }

    private var icon: some View {
        Image(decorative: "pip-face")
            .resizable()
            .scaledToFit()
            .padding(4)
            .frame(width: 38, height: 38)
            .background(Theme.accentWash, in: .rect(cornerRadius: 9))
    }

    private var full: some View {
        HStack(alignment: .top, spacing: Theme.Spacing.sm) {
            icon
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
