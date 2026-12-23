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
                                    MixCard(name: mix.name, line: line(mix.recipe), scene: SceneShelf.name(for: index),
                                            recipe: mix.recipe, isPick: false, isLocked: false, width: nil) {
                                        use(mix.recipe)
                                    }
                                    .contextMenu {
                                        Button("Delete mix", systemImage: "trash", role: .destructive) {
                                            context.delete(mix)
                                            try? context.save()
                                        }
                                    }
                                }
                            }
                        }
                    }
                    .padding(.horizontal, Theme.Spacing.gutter)
                }
                .padding(.top, Theme.Spacing.xs)
                .padding(.bottom, Theme.Spacing.section)
            }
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
                 ? "Nothing saved yet. In the editor, tap Save mix at the top."
                 : "Saving your own mixes comes with Pro. Lab mixes without a lock are free on any photo.")
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.secondary)
                .fixedSize(horizontal: false, vertical: true)
            if !entitled {
                Button(action: unlock) {
                    Text("See Pro")
                        .font(Theme.Typeface.callout.weight(.semibold))
                        .foregroundStyle(Theme.onAccent)
                        .padding(.horizontal, Theme.Spacing.md)
                        .frame(minHeight: 40)
                        .background(Theme.accent, in: .capsule)
                        .frame(minHeight: Theme.Size.tap)
                        .contentShape(.rect)
                }
                .buttonStyle(PressStyle())
            }
        }
        .padding(Theme.Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
    }
}

/// A look on one of our photos, in a tall card: a "Lab pick" tag on the lab's own, the name and
/// what goes into it underneath.
struct MixCard: View {
    let name: String
    let line: String
    let scene: String
    let recipe: EditRecipe
    let isPick: Bool
    let isLocked: Bool
    /// Fixed width in a row; nil fills a grid column.
    let width: CGFloat?
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                Color.clear
                    .aspectRatio(0.78, contentMode: .fit)
                    .overlay { ScenePhoto(name: scene, recipe: cardRecipe, maxPixel: 500) }
                    .clipShape(.rect(cornerRadius: Theme.Radius.cell))
                    .overlay(alignment: .topLeading) {
                        if isPick {
                            Text("Lab pick")
                                .font(.caption2.weight(.semibold))
                                .foregroundStyle(Theme.onAccent)
                                .padding(.horizontal, Theme.Spacing.xs)
                                .padding(.vertical, 4)
                                .background(Theme.accent, in: .capsule)
                                .padding(Theme.Spacing.xs)
                                .dynamicTypeSize(...DynamicTypeSize.xxLarge)
                        }
                    }
                    .overlay(alignment: .topTrailing) {
                        if isLocked { ProBadge().padding(Theme.Spacing.xs) }
                    }
                VStack(alignment: .leading, spacing: 2) {
                    Text(name)
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.ink)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                    Text(line)
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                        .lineLimit(2, reservesSpace: true)
                }
            }
            .frame(width: width)
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .accessibilityElement(children: .combine)
        .accessibilityValue(isLocked ? "Pro" : "")
        .accessibilityHint("Pick a photo to use this look")
    }

    /// The card shows the look without a crop, so every card keeps the same shape.
    private var cardRecipe: EditRecipe {
        var card = recipe
        card.crop = .original
        card.frame = .none
        return card
    }
}
