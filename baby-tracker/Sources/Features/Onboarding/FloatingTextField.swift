import SwiftUI

/// A field box whose serif label sits in the middle like a placeholder while empty, and floats up small
/// above the value once there is text or focus.
struct FloatingTextField: View {
    let label: String
    @Binding var text: String
    var contentType: UITextContentType? = .givenName
    @FocusState private var isFocused: Bool

    private var floats: Bool { isFocused || !text.isEmpty }

    var body: some View {
        FieldBox {
            VStack(alignment: .leading, spacing: 2) {
                if floats {
                    Text(label)
                        .font(.system(.subheadline, design: .serif))
                        .foregroundStyle(Theme.secondary)
                        .transition(.opacity)
                        .accessibilityHidden(true)
                }
                ZStack(alignment: .leading) {
                    if !floats {
                        Text(label)
                            .font(Theme.Typeface.rowLabel)
                            .foregroundStyle(Theme.secondary)
                            .transition(.opacity)
                            .accessibilityHidden(true)
                    }
                    TextField(label, text: $text, prompt: Text(""))
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.ink)
                        .textContentType(contentType)
                        .textInputAutocapitalization(.words)
                        .autocorrectionDisabled()
                        .submitLabel(.done)
                        .focused($isFocused)
                        .accessibilityLabel(label)
                        .onSubmit { isFocused = false }
                }
            }
        }
        .contentShape(.rect)
        .onTapGesture { isFocused = true }
        .animation(Motion.quick, value: floats)
    }
}
