import SwiftUI

/// "Save new mix?": a card over the editor with the photo, a name field, Cancel and Save mix.
struct SaveMixCard: View {
    let preview: RenderedImage?
    let suggestedName: String
    let onCancel: () -> Void
    let onSave: (String) -> Void

    @State private var name = ""
    @FocusState private var fieldFocused: Bool

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            HStack {
                Color.clear.frame(width: Theme.Size.tap, height: Theme.Size.tap)
                Text("Save new mix?")
                    .font(.system(.title3, design: .serif, weight: .bold).italic())
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    .frame(maxWidth: .infinity)
                GlyphButton(title: "Cancel", symbol: "xmark", tint: Theme.ink, action: onCancel)
            }
            if let preview {
                // On a small phone with the keyboard up, the picture gives way before the words do.
                Color.clear
                    .aspectRatio(1, contentMode: .fit)
                    .frame(maxHeight: 88)
                    .overlay {
                        Image(decorative: preview.cgImage, scale: 1)
                            .resizable()
                            .scaledToFill()
                    }
                    .clipShape(.rect(cornerRadius: Theme.Radius.control))
                    .accessibilityHidden(true)
            }
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text("Name this mix")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
                TextField(suggestedName, text: $name)
                    .font(Theme.Typeface.body)
                    .submitLabel(.done)
                    .focused($fieldFocused)
                    .onSubmit(save)
                    .padding(.horizontal, Theme.Spacing.sm)
                    .frame(minHeight: Theme.Size.tap)
                    .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.chip))
                    .overlay(RoundedRectangle(cornerRadius: Theme.Radius.chip).strokeBorder(Theme.hairline))
            }
            HStack(spacing: Theme.Spacing.sm) {
                Button(action: onCancel) {
                    Text("Cancel")
                        .font(.headline)
                        .foregroundStyle(Theme.ink)
                        .frame(maxWidth: .infinity, minHeight: 48)
                        .overlay(Capsule().strokeBorder(Theme.ink.opacity(0.3)))
                        .contentShape(.capsule)
                }
                .buttonStyle(PressStyle())
                Button(action: save) {
                    Text("Save mix")
                        .font(.headline)
                        .foregroundStyle(Theme.onAccent)
                        .frame(maxWidth: .infinity, minHeight: 48)
                        .background(Theme.accent, in: .capsule)
                        .contentShape(.capsule)
                }
                .buttonStyle(PressStyle())
            }
            .padding(.top, Theme.Spacing.xxs)
        }
        .padding([.horizontal, .bottom], Theme.Spacing.lg)
        .padding(.top, Theme.Spacing.xs)
        .frame(maxWidth: 340)
        .background {
            RoundedRectangle(cornerRadius: Theme.Radius.sheet)
                .fill(Theme.background)
                .shadow(color: .black.opacity(0.3), radius: 24, y: 12)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .environment(\.colorScheme, .light)
        .task {
            // The keyboard comes when the card is in place, so the two do not push each other.
            try? await Task.sleep(for: Motion.beforeKeyboard)
            fieldFocused = true
        }
    }

    private func save() {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        onSave(trimmed.isEmpty ? suggestedName : trimmed)
    }
}
