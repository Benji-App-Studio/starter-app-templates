import SwiftData
import SwiftUI

/// After picking a photo: choose or write a caption, then save the moment.
struct MomentComposer: View {
    let photo: Data

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @State private var caption = MomentCaption.presets[0]
    @State private var saved = 0

    private var trimmed: String { caption.trimmingCharacters(in: .whitespaces) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                    if let image = UIImage(data: photo) {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFit()
                            .frame(maxWidth: .infinity, maxHeight: 320)
                            .clipShape(.rect(cornerRadius: Theme.Radius.card))
                            .accessibilityLabel("The chosen photo")
                    }
                    TextField("Caption", text: $caption)
                        .font(Theme.Typeface.body)
                        .submitLabel(.done)
                        .padding(Theme.Spacing.md)
                        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.row))
                    FlowLayout(spacing: Theme.Spacing.xs) {
                        ForEach(MomentCaption.presets, id: \.self) { preset in
                            Chip(title: preset, isSelected: caption == preset) { caption = preset }
                        }
                    }
                }
                .padding(Theme.Spacing.gutter)
            }
            .scrollDismissesKeyboard(.interactively)
            .background(Theme.background)
            .navigationTitle("New moment")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        context.insert(Moment(caption: trimmed, photo: photo))
                        try? context.save()
                        saved += 1
                        dismiss()
                    }
                    .disabled(trimmed.isEmpty)
                }
            }
        }
        .tint(Theme.accent)
        .sensoryFeedback(.success, trigger: saved)
        .sensoryFeedback(.selection, trigger: caption)
    }
}
