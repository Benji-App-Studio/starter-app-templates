import SwiftUI

/// A rounded search field on a soft fill.
struct SearchField: View {
    let prompt: String
    @Binding var text: String

    var body: some View {
        HStack(spacing: Theme.Spacing.xs) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(Theme.muted)
                .accessibilityHidden(true)
            TextField(prompt, text: $text)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
            if !text.isEmpty {
                Button("Clear", systemImage: "xmark.circle.fill") { text = "" }
                    .labelStyle(.iconOnly)
                    .foregroundStyle(Theme.muted)
                    .frame(minWidth: Theme.Size.hit, minHeight: Theme.Size.hit)
            }
        }
        .font(Theme.Typeface.body)
        .padding(.horizontal, Theme.Spacing.sm)
        .frame(minHeight: Theme.Size.hit)
        .background(Theme.fill, in: .rect(cornerRadius: Theme.Radius.field, style: .continuous))
    }
}
