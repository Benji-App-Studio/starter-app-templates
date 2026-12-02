import SwiftUI

/// One line under a field or above a button: quiet help, or what went wrong and how to fix it in the
/// danger colour with a symbol, so it does not rely on colour alone. VoiceOver hears a problem as
/// soon as it appears.
struct FieldMessage: View {
    let text: String
    var isProblem = false

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.xs) {
            Image(systemName: isProblem ? "exclamationmark.circle" : "info.circle")
                .accessibilityHidden(true)
            Text(text)
                .fixedSize(horizontal: false, vertical: true)
                .contentTransition(.opacity)
        }
        .font(Theme.Typeface.caption)
        .foregroundStyle(isProblem ? Theme.danger : Theme.secondary)
        .frame(maxWidth: .infinity, alignment: .leading)
        .animation(Motion.quick, value: isProblem)
        .onChange(of: isProblem ? text : nil, initial: true) { _, problem in
            if let problem {
                AccessibilityNotification.Announcement(problem).post()
            }
        }
    }
}
