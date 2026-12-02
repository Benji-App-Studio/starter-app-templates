import SwiftUI

/// The session label: typed, or filled by a suggestion. Return puts the keyboard away. Labels stop
/// at 40 characters so they fit one line in History, and the field says so when you reach it.
struct LabelField: View {
    @Binding var label: String
    @FocusState private var isFocused: Bool

    /// Keeps labels short enough for one line in History.
    private static let maxLength = 40

    private var isFull: Bool { label.count >= Self.maxLength }

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Image(systemName: "tag")
                .font(Theme.Typeface.subheadline)
                .foregroundStyle(Theme.secondary)
                .accessibilityHidden(true)
            TextField("What are you working on?", text: $label)
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.ink)
                .focused($isFocused)
                .submitLabel(.done)
                .onSubmit(endEditing)
                .accessibilityLabel("Session label")
                .accessibilityHint(isFull ? "\(Self.maxLength) characters at most" : "")
            if isFull && isFocused {
                Text("\(Self.maxLength) max")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
                    .monospacedDigit()
                    .fixedSize()
                    .transition(.opacity)
                    .accessibilityHidden(true)
            }
            if !label.isEmpty {
                TextAction(title: "Clear", tint: Theme.secondary, font: Theme.Typeface.subheadline, action: clear)
            }
        }
        .padding(.horizontal, Theme.Spacing.md)
        .frame(minHeight: Theme.Size.field)
        .background(Theme.raised, in: .rect(cornerRadius: Theme.Radius.control))
        .overlay {
            RoundedRectangle(cornerRadius: Theme.Radius.control)
                .strokeBorder(isFocused ? Theme.ink.opacity(Theme.Opacity.outline) : Theme.hairline, lineWidth: Theme.Stroke.hairline)
        }
        .animation(Motion.quick, value: isFull)
        .onChange(of: label) { _, new in
            if new.count > Self.maxLength { label = String(new.prefix(Self.maxLength)) }
        }
    }

    private func endEditing() {
        isFocused = false
    }

    private func clear() {
        label = ""
    }
}
