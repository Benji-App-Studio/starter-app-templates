import SwiftUI

/// The Notes line at the foot of every log: a serif "Notes" sitting in the row until you type, then a
/// small serif label above the text. Grows with what is written. Wrap it in a `FormGroup`.
struct NotesField: View {
    var label = "Notes"
    @Binding var text: String
    var minLines = 1
    @FocusState private var focused: Bool

    private var floats: Bool { focused || !text.isEmpty }

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            if floats {
                Text(label)
                    .font(.system(.footnote, design: .serif))
                    .foregroundStyle(Theme.secondary)
                    .transition(.opacity)
            }
            TextField("", text: $text, axis: .vertical)
                .lineLimit(minLines...12)
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.ink)
                .tint(Theme.accent)
                .focused($focused)
                .accessibilityLabel(label)
                .overlay(alignment: minLines > 1 ? .topLeading : .leading) {
                    if !floats {
                        Text(label)
                            .font(Theme.Typeface.rowLabel)
                            .foregroundStyle(Theme.ink)
                            .allowsHitTesting(false)
                            .accessibilityHidden(true)
                    }
                }
        }
        .padding(.horizontal, Theme.Spacing.lg)
        .padding(.vertical, Theme.Spacing.sm)
        .frame(maxWidth: .infinity, minHeight: Theme.Size.row, alignment: .leading)
        .contentShape(.rect)
        .onTapGesture { focused = true }
        .animation(Motion.quick, value: floats)
    }
}
