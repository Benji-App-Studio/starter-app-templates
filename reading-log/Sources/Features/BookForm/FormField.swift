import SwiftUI

/// A text field in the book form: a soft well, a floating caption once it has text, and a red
/// line underneath when something is wrong.
struct FormField: View {
    let title: String
    @Binding var text: String
    var keyboard: UIKeyboardType = .default
    var problem: String?
    var capitalization: TextInputAutocapitalization = .words

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
            TextField(title, text: $text)
                .keyboardType(keyboard)
                .textInputAutocapitalization(capitalization)
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.ink)
                .padding(.horizontal, Theme.Spacing.md)
                .frame(minHeight: Theme.Size.primaryButton - Theme.Spacing.xs)
                .background(Theme.well, in: .rect(cornerRadius: Theme.Radius.control))
                .overlay {
                    RoundedRectangle(cornerRadius: Theme.Radius.control)
                        .strokeBorder(problem == nil ? Theme.clear : Theme.danger, lineWidth: Theme.Stroke.selected)
                }
            if let problem {
                Label(problem, systemImage: "exclamationmark.circle")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.danger)
                    .transition(.opacity)
            }
        }
        .animation(Motion.quick, value: problem)
    }
}
