import SwiftUI

/// A large text field on a single rule, for short answers the user types once (the dog's name, the
/// breed). The rule turns accent while the field has focus; an optional trailing note sits on the
/// same baseline (the character count).
struct UnderlineField<Trailing: View>: View {
    let placeholder: String
    @Binding var text: String
    var isFocused = false
    /// Space above the field: the onboarding steps leave room under their title; labelled editors pass 0.
    var topPadding: CGFloat = Theme.Spacing.section
    @ViewBuilder var trailing: Trailing

    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
            HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.xs) {
                TextField(placeholder, text: $text)
                    .font(Theme.Typeface.field)
                    .foregroundStyle(Theme.ink)
                trailing
            }
            Rectangle()
                .fill(isFocused ? Theme.accent : Theme.outline)
                .frame(height: isFocused ? Theme.Stroke.selected : Theme.Stroke.hairline)
                .animation(Motion.quick, value: isFocused)
        }
        .padding(.top, topPadding)
    }
}

extension UnderlineField where Trailing == EmptyView {
    init(placeholder: String, text: Binding<String>, isFocused: Bool = false, topPadding: CGFloat = Theme.Spacing.section) {
        self.placeholder = placeholder
        _text = text
        self.isFocused = isFocused
        self.topPadding = topPadding
        trailing = EmptyView()
    }
}
