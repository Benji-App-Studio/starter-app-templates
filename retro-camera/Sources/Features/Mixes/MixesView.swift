import PhotosUI
import SwiftData
import SwiftUI

/// Saved looks: the lab's picks in a row of tall cards, then yours in a grid. Pick one, then a
/// photo, and the editor opens with the look applied.
struct MixesView: View {
    @Environment(AppModel.self) private var model
    @Environment(StudioModel.self) private var studio
    @Environment(\.modelContext) private var context
    @Query(sort: \Mix.createdAt, order: .reverse, animation: Motion.step) private var mine: [Mix]

    @State private var pending: EditRecipe?
    @State private var pickerShown = false
    @State private var pickerItem: PhotosPickerItem?
    @State private var notice: Notice?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let columns = Array(repeating: GridItem(.flexible(), spacing: Theme.Spacing.sm), count: 3)

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.section) {
                    VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                        SectionHeader(title: "From the lab", subtitle: "Looks that ship with \(AppConfig.name).")
                            .padding(.horizontal, Theme.Spacing.gutter)
                        ScrollView(.horizontal) {
                            HStack(alignment: .top, spacing: Theme.Spacing.sm) {
                                ForEach(MixCatalog.all) { mix in
                                    MixCard(name: mix.name, line: mix.line, scene: mix.sample, recipe: mix.recipe,
                                            isPick: true, isLocked: mix.recipe.needsPro && !model.entitled, width: 156) {
                                        use(mix.recipe)
                                    }
                                }
                            }
                            .padding(.horizontal, Theme.Spacing.gutter)
                            .padding(.vertical, Theme.Spacing.xxs)
                        }
                        .scrollIndicators(.hidden)
                    }

                    VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                        SectionHeader(title: "Your mixes", subtitle: "Save a look from the editor with Save mix.")
                        if mine.isEmpty {
                            MixesEmptyCard(entitled: model.entitled) { studio.paywallShown = true }
                        } else {
                            LazyVGrid(columns: columns, alignment: .leading, spacing: Theme.Spacing.md) {
                                ForEach(Array(mine.enumerated()), id: \.element.id) { index, mix in
                                    OwnMixCard(name: mix.name, line: line(mix.recipe), scene: SceneShelf.name(for: index),
                                               recipe: mix.recipe, onUse: { use(mix.recipe) }, onDelete: { delete(mix) })
                                }
                            }
                        }
                    }
                    .padding(.horizontal, Theme.Spacing.gutter)
                }
                .padding(.top, Theme.Spacing.xs)
                .padding(.bottom, Theme.Spacing.section)
            }
            .modifier(TabBarRoom())
            .safeAreaInset(edge: .top, spacing: 0) {
                Masthead(title: "Mixes") {
                    Color.clear.frame(width: Theme.Size.tap, height: Theme.Size.tap)
                } trailing: {
                    Color.clear.frame(width: Theme.Size.tap, height: Theme.Size.tap)
                }
                .background(Theme.background)
            }
            .background(Theme.background)
            .toolbarVisibility(.hidden, for: .navigationBar)
            .photosPicker(isPresented: $pickerShown, selection: $pickerItem, matching: .images)
            .onChange(of: pickerItem) { _, item in open(item) }
            .noticeAlert($notice)
        }
    }

    private func delete(_ mix: Mix) {
        withAnimation(Motion.reduced(Motion.step, reduceMotion: reduceMotion)) {
            context.delete(mix)
            try? context.save()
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
