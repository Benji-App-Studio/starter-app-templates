import SwiftUI

/// A text line in the ledger: the serif label sits in the row until there is text, then floats above it
/// small ("Baby First" over "First word: mama").
struct LabeledTextRow: View {
    let label: String
    var placeholder = ""
    @Binding var text: String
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
            TextField("", text: $text, prompt: focused ? Text(placeholder).foregroundStyle(Theme.muted) : nil)
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.ink)
                .tint(Theme.accent)
                .focused($focused)
                .submitLabel(.done)
                .accessibilityLabel(label)
                .overlay(alignment: .leading) {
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
