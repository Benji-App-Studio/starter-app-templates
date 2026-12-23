import SwiftUI

/// A labelled block of the task sheet: "When?", "How long?" and so on, in quiet grey, with an
/// optional link on the right ("More…") in the task color.
struct EditorSection<Content: View, Trailing: View>: View {
    let title: String
    @ViewBuilder let content: Content
    @ViewBuilder var trailing: Trailing

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            HStack(alignment: .firstTextBaseline) {
                Text(title)
                    .font(Theme.Typeface.section)
                    .foregroundStyle(Theme.secondary)
                    .accessibilityAddTraits(.isHeader)
                Spacer(minLength: Theme.Spacing.xs)
                trailing
                    .font(Theme.Typeface.callout.weight(.medium))
            }
            content
        }
    }
}

extension EditorSection where Trailing == EmptyView {
    init(title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
        self.trailing = EmptyView()
    }
}
