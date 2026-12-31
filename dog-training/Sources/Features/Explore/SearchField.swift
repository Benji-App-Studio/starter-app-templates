import SwiftUI

/// The search field at the top of Explore. "Cancel" comes out of the side while it is in use.
struct SearchField: View {
    @Binding var text: String
    let isActive: Bool
    var isFocused: FocusState<Bool>.Binding
    let onCancel: () -> Void

    var body: some View {
        HStack(spacing: Theme.Spacing.xs) {
            HStack(spacing: Theme.Spacing.xs) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(Theme.muted)
                    .accessibilityHidden(true)
                TextField("Barking, recall, nail trims…", text: $text)
                    .foregroundStyle(Theme.ink)
                    .focused(isFocused)
                    .submitLabel(.search)
                    .autocorrectionDisabled()
                if !text.isEmpty {
                    Button { text = "" } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(Theme.muted)
                            .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                    }
                    .padding(.trailing, -Theme.Spacing.sm)
                    .accessibilityLabel("Clear")
                }
            }
            .font(Theme.Typeface.body)
            .padding(.horizontal, Theme.Spacing.md)
            .frame(minHeight: Theme.Size.searchField)
            .background(Theme.surface, in: .capsule)
            .contentShape(.capsule)
            .onTapGesture { isFocused.wrappedValue = true }
            if isActive {
                Button("Cancel", action: onCancel)
                    .font(Theme.Typeface.callout.weight(.semibold))
                    .foregroundStyle(Theme.accent)
                    .fixedSize()
                    .frame(minHeight: Theme.Size.tapTarget)
                    .transition(.move(edge: .trailing).combined(with: .opacity))
            }
        }
        .dynamicTypeSize(...Theme.denseTypeLimit)
    }
}
