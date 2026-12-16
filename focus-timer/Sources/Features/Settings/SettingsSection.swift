import SwiftUI

/// One settings board: a cream panel with the plum outline and printed edge, its heading centred
/// at the top, the rows below and an optional note under the rows.
struct SettingsSection<Content: View>: View {
    let title: String
    var note: String?
    @ViewBuilder var content: Content

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: Theme.Radius.tile, style: .continuous)
        VStack(alignment: .leading, spacing: 0) {
            Text(title)
                .font(Theme.Typeface.headline)
                .tracking(Theme.Typeface.tracking)
                .foregroundStyle(Theme.ink)
                .frame(maxWidth: .infinity)
                .padding(.top, Theme.Spacing.sm)
                .padding(.bottom, Theme.Spacing.xxs)
                .accessibilityAddTraits(.isHeader)
            content
            if let note {
                Text(note)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.inkSoft)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.bottom, Theme.Spacing.xs)
            }
        }
        .padding(.horizontal, Theme.Spacing.md)
        .padding(.bottom, Theme.Spacing.xs)
        .background(shape.fill(Theme.cream))
        .overlay(shape.strokeBorder(Theme.ink, lineWidth: Theme.Stroke.ink))
        .background(shape.fill(Theme.ink).offset(y: Theme.Edge.button))
        .padding(.bottom, Theme.Edge.button)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
