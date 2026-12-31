import PhotosUI
import SwiftData
import SwiftUI

/// The collection: every print and collage made in the app, newest first, in tall cells. Tap to
/// open; Select for the dock (edit, copy a look, paste it onto others, save, delete).
struct RollView: View {
    @Environment(AppModel.self) private var model
    @Environment(StudioModel.self) private var studio
    @Environment(\.modelContext) private var context
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Query(sort: \RollItem.createdAt, order: .reverse, animation: Motion.step) private var items: [RollItem]

    @State private var lovedOnly = false
    /// The filter as the grid shows it: it follows `lovedOnly` once the other prints have dropped.
    @State private var gridIsLovedOnly = false
    @State private var isSelecting = false
    @State private var selection: Set<UUID> = []
    @State private var copiedLook: EditRecipe?
    @State private var pickerItem: PhotosPickerItem?
    /// Prints on their way out, until they are deleted.
    @State private var dropped: Set<UUID> = []
    @State private var showsSettings = false
    @State private var isWorking = false
    @State private var notice: Notice?
    @State private var savedCount = 0
    @Namespace private var prints

    private var shown: [RollItem] { gridIsLovedOnly ? items.filter(\.isFavorite) : items }
    /// Only prints on screen count: a filter never leaves a hidden print chosen.
    private var chosen: [RollItem] { shown.filter { selection.contains($0.id) } }

    private let columns = Array(repeating: GridItem(.flexible(), spacing: Theme.Spacing.xs), count: 3)

    var body: some View {
        @Bindable var studio = studio
        NavigationStack(path: $studio.rollPath) {
            ScrollView {
                VStack(spacing: Theme.Spacing.lg) {
                    RollBanner(openCollage: { studio.tab = .collage }, openFilms: { studio.tab = .films })
                    if items.isEmpty {
                        RollEmptyState(pickerItem: $pickerItem) { studio.tab = .camera }
                    } else {
                        VStack(spacing: Theme.Spacing.sm) {
                            RollBar(count: shown.count, isSelecting: isSelecting, pickerItem: $pickerItem, onSelect: toggleSelecting)
                            if shown.isEmpty {
                                Text("Tap the heart on a print to keep it here.")
                                    .font(Theme.Typeface.callout)
                                    .foregroundStyle(Theme.secondary)
                                    .multilineTextAlignment(.center)
                                    .padding(.horizontal, Theme.Spacing.gutter)
                                    .padding(.top, Theme.Spacing.xl)
                            } else {
                                LazyVGrid(columns: columns, spacing: Theme.Spacing.xs) {
                                    ForEach(shown) { item in
                                        cell(item)
                                            .modifier(Drop(isDropped: dropped.contains(item.id)))
                                            .transition(.identity)
                                    }
                                }
                                .padding(.horizontal, Theme.Spacing.gutter)
                            }
                        }
                    }
                }
                .padding(.top, Theme.Spacing.xs)
                .padding(.bottom, Theme.Spacing.section)
            }
            .scrollBounceBehavior(.basedOnSize)
            .safeAreaInset(edge: .top, spacing: 0) {
                Masthead(title: isSelecting ? selectionTitle : (lovedOnly ? "Loved prints" : "Your roll")) {
                    RoundIconButton(title: "Settings", symbol: "line.3.horizontal") { showsSettings = true }
                } trailing: {
                    RoundIconButton(title: "Loved prints", symbol: lovedOnly ? "heart.fill" : "heart", isOn: lovedOnly) {
                        toggleLoved()
                    }
                }
                .background(Theme.background)
            }
            .background(Theme.background)
            .toolbarVisibility(.hidden, for: .navigationBar)
            .navigationDestination(for: UUID.self) { id in
                if let item = items.first(where: { $0.id == id }) {
                    PrintDetailView(item: item) { delete([item], after: Motion.betweenSheets) }
                        .navigationTransition(.zoom(sourceID: id, in: prints))
                }
            }
            .safeAreaInset(edge: .bottom) {
                if isSelecting {
                    SelectionDock(
                        count: chosen.count,
                        canEdit: chosen.count == 1 && chosen.first?.kind == .photo,
                        canCopy: chosen.count == 1 && chosen.first?.recipe != nil,
                        canPaste: copiedLook != nil && chosen.contains { $0.kind == .photo },
                        isWorking: isWorking,
                        onEdit: editSelection,
                        onCopy: copySelection,
                        onPaste: pasteSelection,
                        onSave: saveSelection,
                        onDelete: deleteSelection
                    )
                    .transition(Drawer(edge: .bottom))
                }
            }
            .modifier(TabBarRoom())
            .animation(Motion.reduced(Motion.drawer, reduceMotion: reduceMotion), value: isSelecting)
            .onChange(of: pickerItem) { _, item in open(item) }
            .sheet(isPresented: $showsSettings) { SettingsView().appColorScheme(presenterScheme: colorScheme) }
            .noticeAlert($notice)
            .sensoryFeedback(.selection, trigger: selection)
            .sensoryFeedback(.success, trigger: savedCount)
        }
    }

    private var selectionTitle: String {
        chosen.isEmpty ? "Select prints" : "\(chosen.count) selected"
    }

    private func cell(_ item: RollItem) -> some View {
        RollCell(
            item: item,
            isSelecting: isSelecting,
            isOn: selection.contains(item.id),
            isNew: studio.newPrints.contains(item.id),
            namespace: prints,
            onDeveloped: { studio.newPrints.remove(item.id) },
            onToggle: { selection.formSymmetricDifference([item.id]) },
            onSelect: {
                isSelecting = true
                selection = [item.id]
            }
        )
    }

    // MARK: - Actions

    private func toggleSelecting() {
        if isSelecting { endSelecting() } else { isSelecting = true }
    }

    private func endSelecting() {
        isSelecting = false
        selection = []
    }

    private func open(_ item: PhotosPickerItem?) {
        guard let item else { return }
        pickerItem = nil
        Task {
            guard let source = await PickedPhoto.source(from: item) else {
                notice = Notice(title: "Could not open that photo", message: "Try another one.")
                return
            }
            studio.edit(source, recipe: EditRecipe(presetID: "honey200"))
        }
    }

    private func editSelection() {
        guard let item = chosen.first else { return }
        Task {
            guard let source = await Darkroom.original(of: item) else {
                notice = Notice(title: "Could not open", message: "The original of this photo is missing.")
                return
            }
            endSelecting()
            studio.edit(source, recipe: item.recipe ?? .original, item: item)
        }
    }

    private func copySelection() {
        guard let recipe = chosen.first?.recipe else { return }
        copiedLook = recipe
        studio.showToast("Look copied: \(recipe.preset.name)")
    }

    private func pasteSelection() {
        guard let look = copiedLook else { return }
        if look.needsPro && !model.entitled {
            studio.paywallShown = true
            return
        }
        let targets = chosen.filter { $0.kind == .photo }
        isWorking = true
        Task {
            defer { isWorking = false }
            var done = 0
            for item in targets {
                guard let source = await Darkroom.original(of: item) else { continue }
                // Keep each print's own crop; the look is the film, light, frame and adjustments.
                var recipe = look
                recipe.crop = item.recipe?.crop ?? look.crop
                if (try? await Darkroom.redevelop(item, source: source, recipe: recipe, in: context)) != nil {
                    done += 1
                }
            }
            guard done > 0 else {
                notice = Notice(title: "Could not paste the look", message: "There may not be enough space. Try again.")
                return
            }
            savedCount += 1
            studio.showToast(done == 1 ? "Look pasted on 1 print" : "Look pasted on \(done) prints")
            endSelecting()
        }
    }

    private func saveSelection() {
        let list = chosen
        guard !list.isEmpty else { return }
        isWorking = true
        Task {
            defer { isWorking = false }
            let result = await RollActions.saveToPhotos(list)
            if let problem = result.problem {
                notice = problem
                // The first ones are in Photos; the others stay chosen for the next try.
                selection.subtract(list.prefix(result.saved).map(\.id))
            } else {
                savedCount += 1
                studio.showToast(list.count == 1 ? "Saved to Photos" : "\(list.count) saved to Photos")
                endSelecting()
            }
        }
    }

    private func deleteSelection() {
        delete(chosen, after: .zero)
    }

    /// The prints drop off the sheet, then their rows go and the others close up.
    private func delete(_ items: [RollItem], after wait: Duration) {
        Task {
            try? await Task.sleep(for: wait)
            await Motion.play(Motion.drop) { dropped = Set(items.map(\.id)) }
            // Selecting ends after the drop: it swaps every cell, which would cut the drop short.
            endSelecting()
            withAnimation(Motion.reduced(Motion.step, reduceMotion: reduceMotion)) {
                Darkroom.delete(items, in: context)
            }
            dropped = []
        }
    }

    /// Prints without a heart drop off the sheet, or come back onto it.
    private func toggleLoved() {
        lovedOnly.toggle()
        let others = Set(items.filter { !$0.isFavorite }.map(\.id))
        let step = Motion.reduced(Motion.step, reduceMotion: reduceMotion)
        Task {
            if lovedOnly {
                selection.subtract(others)
                await Motion.play(Motion.drop) { dropped = others }
                // Tapped off again meanwhile: the other branch has put them back.
                guard lovedOnly else { return }
                withAnimation(step) { gridIsLovedOnly = true }
                dropped = []
            } else {
                dropped = others
                withAnimation(step) { gridIsLovedOnly = false }
                try? await Task.sleep(for: Motion.returnTime)
                withAnimation(step) { dropped = [] }
            }
        }
    }
}
