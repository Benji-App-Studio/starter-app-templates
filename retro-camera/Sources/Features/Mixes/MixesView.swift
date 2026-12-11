import PhotosUI
import SwiftData
import SwiftUI

/// Saved looks. Pick one, then pick a photo, and the editor opens with the look applied.
struct MixesView: View {
    @Environment(AppModel.self) private var model
    @Environment(StudioModel.self) private var studio
    @Environment(\.modelContext) private var context
    @Query(sort: \Mix.createdAt, order: .reverse, animation: Motion.step) private var mine: [Mix]

    @State private var pending: EditRecipe?
    @State private var pickerShown = false
    @State private var pickerItem: PhotosPickerItem?
    @State private var notice: Notice?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.section) {
                    VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                        SectionHeader(title: "Your mixes", subtitle: "Save a look from the editor's Mix tool.")
                        if mine.isEmpty {
                            MixesEmptyCard(entitled: model.entitled) { studio.paywallShown = true }
                        } else {
                            ForEach(mine) { mix in
                                MixRow(name: mix.name, line: line(mix.recipe), sample: SampleLibrary.name(for: mix.name.unicodeScalars.reduce(0) { $0 + Int($1.value) }),
                                       recipe: mix.recipe, isLocked: false) { use(mix.recipe) }
                                    .contextMenu {
                                        Button("Delete mix", systemImage: "trash", role: .destructive) {
                                            context.delete(mix)
                                            try? context.save()
                                        }
                                    }
                            }
                        }
                    }
                    VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                        SectionHeader(title: "From the lab", subtitle: "Looks that ship with \(AppConfig.name).")
                        ForEach(MixCatalog.all) { mix in
                            MixRow(name: mix.name, line: mix.line, sample: mix.sample, recipe: mix.recipe,
                                   isLocked: mix.recipe.needsPro && !model.entitled) { use(mix.recipe) }
                        }
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.md)
            }
            .background(Theme.background)
            .navigationTitle("Mixes")
            .photosPicker(isPresented: $pickerShown, selection: $pickerItem, matching: .images)
            .onChange(of: pickerItem) { _, item in open(item) }
            .noticeAlert($notice)
        }
    }

    private func line(_ recipe: EditRecipe) -> String {
        [recipe.preset.name,
         recipe.light == .none ? nil : recipe.light.title,
         recipe.frame == .none ? nil : recipe.frame.title]
            .compactMap { $0 }
            .joined(separator: ", ")
    }

    private func use(_ recipe: EditRecipe) {
        pending = recipe
        pickerShown = true
    }

    private func open(_ item: PhotosPickerItem?) {
        guard let item, let recipe = pending else { return }
        pickerItem = nil
        Task {
            guard let source = await PickedPhoto.source(from: item) else {
                notice = Notice(title: "Could not open that photo", message: "Try another one.")
                return
            }
            studio.edit(source, recipe: recipe)
        }
    }
}

private struct MixesEmptyCard: View {
    let entitled: Bool
    let unlock: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text(entitled
                 ? "Nothing saved yet. In the editor, open Mix and tap Save as mix."
                 : "Saving your own mixes comes with Pro. Lab mixes without a lock are free to use on any photo.")
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.secondary)
            if !entitled {
                Button("See Pro", action: unlock)
                    .font(Theme.Typeface.callout.weight(.semibold))
                    .frame(minHeight: Theme.Size.tap)
            }
        }
        .padding(Theme.Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
    }
}

/// A look shown on one of our sample photos, with what goes into it.
struct MixRow: View {
    let name: String
    let line: String
    let sample: String
    let recipe: EditRecipe
    let isLocked: Bool
    let action: () -> Void

    @State private var source: SourceImage?

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.md) {
                RenderedPhoto(source: source, recipe: recipe, maxPixel: 360)
                    .frame(width: 88, height: 88)
                    .clipShape(.rect(cornerRadius: Theme.Radius.print))
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    HStack(spacing: Theme.Spacing.xs) {
                        Text(name)
                            .font(Theme.Typeface.headline)
                            .foregroundStyle(Theme.ink)
                        if isLocked { ProBadge() }
                    }
                    Text(line)
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                        .lineLimit(2)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(Theme.muted)
            }
            .padding(Theme.Spacing.sm)
            .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityElement(children: .combine)
        .accessibilityHint("Pick a photo to use this look")
        .task { source = SampleLibrary.source(sample) }
    }
}
