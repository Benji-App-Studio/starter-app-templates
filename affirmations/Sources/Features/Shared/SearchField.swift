import SwiftUI

/// A rounded search field with a clear button, for sheets that have no navigation bar.
struct SearchField: View {
    @Binding var text: String
    let prompt: String

    var body: some View {
        HStack(spacing: Theme.Spacing.xs) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(Theme.muted)
            TextField(prompt, text: $text)
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.ink)
                .autocorrectionDisabled()
                .submitLabel(.search)
            if !text.isEmpty {
                Button("Clear", systemImage: "xmark.circle.fill") { text = "" }
                    .labelStyle(.iconOnly)
                    .foregroundStyle(Theme.muted)
                    .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                    .contentShape(.rect)
                    .transition(.opacity)
            }
        }
        .padding(.leading, Theme.Spacing.sm)
        .frame(minHeight: Theme.Size.tapTarget)
        .background(Theme.hairline, in: .rect(cornerRadius: Theme.Radius.control))
        .animation(Motion.quick, value: text.isEmpty)
    }
}
