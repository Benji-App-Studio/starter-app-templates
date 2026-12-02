import SwiftUI

/// The session label: typed, or filled by a suggestion.
struct LabelField: View {
    @Binding var label: String
    @FocusState private var isFocused: Bool

    /// Keeps labels short enough for one line in History.
    private static let maxLength = 40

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
                .accessibilityLabel("Session label")
            if !label.isEmpty {
                Button("Clear", action: clear)
                    .font(Theme.Typeface.subheadline)
                    .foregroundStyle(Theme.secondary)
                    .frame(minHeight: Theme.Size.hit)
            }
        }
        .padding(.horizontal, Theme.Spacing.md)
        .frame(height: Theme.Size.field)
        .background(Theme.raised, in: .rect(cornerRadius: Theme.Radius.control))
        .overlay {
            RoundedRectangle(cornerRadius: Theme.Radius.control)
                .strokeBorder(isFocused ? Theme.ink.opacity(Theme.Opacity.outline) : Theme.hairline, lineWidth: Theme.Stroke.hairline)
        }
        .onChange(of: label) { _, new in
            if new.count > Self.maxLength { label = String(new.prefix(Self.maxLength)) }
        }
    }

    private func clear() {
        label = ""
    }
}
