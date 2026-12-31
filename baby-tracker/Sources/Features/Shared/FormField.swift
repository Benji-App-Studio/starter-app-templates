import SwiftUI

/// A line of text in a `FormGroup`. Its label stands in the row while it is empty and moves up, smaller,
/// once there is text or focus. It is one label, so it travels instead of being swapped, and the row keeps
/// its height.
struct FormField: View {
    let label: String
    var placeholder = ""
    @Binding var text: String
    /// More than one line grows with what is written.
    var lines = 1...1
    var isName = false
    /// Opens the keyboard by itself once the page has arrived.
    var takesFocus = false
    /// Room over the text for the small label, which grows with it.
    @ScaledMetric(relativeTo: .footnote) private var labelSpace: CGFloat = Theme.Spacing.lg
    @FocusState private var isFocused: Bool

    private var floats: Bool { isFocused || !text.isEmpty }
    private var isMultiline: Bool { lines.upperBound > 1 }

    var body: some View {
        TextField(label, text: $text, prompt: Text(isFocused ? placeholder : "").foregroundStyle(Theme.muted), axis: isMultiline ? .vertical : .horizontal)
            .lineLimit(lines)
            .font(Theme.Typeface.body)
            .foregroundStyle(Theme.ink)
            .tint(Theme.accent)
            .textContentType(isName ? .givenName : nil)
            .textInputAutocapitalization(isName ? .words : .sentences)
            .autocorrectionDisabled(isName)
            .submitLabel(isMultiline ? .return : .done)
            .focused($isFocused)
            .accessibilityLabel(label)
            .padding(.top, labelSpace)
            .background(alignment: floats || lines.lowerBound > 1 ? .topLeading : .leading) {
                Text(label)
                    .font(floats ? Theme.Typeface.fieldLabel : Theme.Typeface.rowLabel)
                    .foregroundStyle(floats ? Theme.secondary : Theme.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                    .accessibilityHidden(true)
            }
            .padding(.horizontal, Theme.Spacing.lg)
            .padding(.vertical, Theme.Spacing.sm)
            .frame(maxWidth: .infinity, minHeight: Theme.Size.row, alignment: .leading)
            .contentShape(.rect)
            .onTapGesture { isFocused = true }
            .animation(Motion.quick, value: floats)
            .task {
                guard takesFocus, text.isEmpty else { return }
                try? await Task.sleep(for: Motion.beforeKeyboard)
                guard !Task.isCancelled else { return }
                isFocused = true
            }
    }
}
