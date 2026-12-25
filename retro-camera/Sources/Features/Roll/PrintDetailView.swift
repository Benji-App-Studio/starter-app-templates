import SwiftData
import SwiftUI

/// One print, large, on the darkroom wall. Edit again, love, share, save to Photos or delete.
struct PrintDetailView: View {
    let item: RollItem

    @Environment(StudioModel.self) private var studio
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var isSaving = false
    @State private var confirmsDelete = false
    @State private var notice: Notice?
    @State private var savedCount = 0

    var body: some View {
        if item.modelContext == nil {
            Theme.Darkroom.background
        } else {
            content
        }
    }

    private var content: some View {
        VStack(spacing: Theme.Spacing.md) {
            StoredImage(url: RollFiles.full(item.id), contentMode: .fit, version: item.recipeData)
                .background(Theme.Darkroom.background)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .accessibilityLabel(item.accessibilityName)

            if let recipe = item.recipe {
                Text(recipeLine(recipe))
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.Darkroom.secondary)
                    .lineLimit(1)
            }

            HStack(spacing: Theme.Spacing.sm) {
                if item.kind == .photo {
                    DetailAction(title: "Edit", symbol: "slider.horizontal.3", action: edit)
                }
                ShareLink(item: RollFiles.full(item.id)) {
                    DetailActionLabel(title: "Share", symbol: "square.and.arrow.up")
                }
                .buttonStyle(PressStyle())
                DetailAction(title: "Save", symbol: "square.and.arrow.down", isWorking: isSaving, action: save)
                DetailAction(title: "Delete", symbol: "trash") { confirmsDelete = true }
                    .confirmationDialog("Delete this print?", isPresented: $confirmsDelete, titleVisibility: .visible) {
                        Button("Delete", role: .destructive) {
                            // Leave the screen first, then delete, so nothing reads the deleted row.
                            dismiss()
                            Task {
                                try? await Task.sleep(for: .milliseconds(450))
                                Darkroom.delete(item, in: context)
                            }
                        }
                    } message: {
                        Text("It is removed from \(AppConfig.name). A copy already saved to Photos stays there.")
                    }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.md)
            .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        }
        .background(Theme.Darkroom.background)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(Theme.Darkroom.background, for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text(item.createdAt.formatted(date: .abbreviated, time: .omitted))
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.Darkroom.ink)
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button(item.isFavorite ? "Remove from loved" : "Love", systemImage: item.isFavorite ? "heart.fill" : "heart") {
                    item.isFavorite.toggle()
                    try? context.save()
                }
                .tint(item.isFavorite ? Theme.Darkroom.accent : Theme.Darkroom.ink)
                .contentTransition(.symbolEffect(.replace))
            }
        }
        .sensoryFeedback(.selection, trigger: item.isFavorite)
        .sensoryFeedback(.success, trigger: savedCount)
        .noticeAlert($notice)
    }

    private func recipeLine(_ recipe: EditRecipe) -> String {
        var parts = [recipe.preset.name]
        if recipe.frame != .none { parts.append(recipe.frame.title) }
        if recipe.light != .none { parts.append(recipe.light.title) }
        return parts.joined(separator: ", ")
    }

    private func edit() {
        guard let source = Darkroom.original(of: item) else {
            notice = Notice(title: "Could not open", message: "The original of this photo is missing.")
            return
        }
        studio.edit(source, recipe: item.recipe ?? .original, item: item)
    }

    private func save() {
        isSaving = true
        Task {
            defer { isSaving = false }
            if let problem = await RollActions.saveToPhotos([item]) {
                notice = problem
            } else {
                savedCount += 1
                studio.showToast("Saved to Photos")
            }
        }
    }
}
