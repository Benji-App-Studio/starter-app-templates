import SwiftUI

/// One part of an editor: a hairline above, a title3 heading, then the controls.
struct EditorSection<Content: View>: View {
    let title: String
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Rectangle()
                .fill(Theme.hairline)
                .frame(height: Theme.Stroke.hairline)
                .padding(.bottom, Theme.Spacing.xs)
            Text(title)
                .font(Theme.Typeface.title3)
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            content
        }
    }
}
