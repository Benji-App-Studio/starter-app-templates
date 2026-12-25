import PhotosUI
import SwiftData
import SwiftUI

/// The collection: every print and collage made in the app, newest first, in tall cells. Tap to
/// open; Select for the dock (edit, copy a look, paste it onto others, save, delete).
struct RollView: View {
    @Environment(AppModel.self) private var model
    @Environment(StudioModel.self) private var studio
    @Environment(\.modelContext) private var context
    @Query(sort: \RollItem.createdAt, order: .reverse, animation: Motion.step) private var items: [RollItem]

    @State private var lovedOnly = false
    @State private var isSelecting = false
    @State private var selection: Set<UUID> = []
    @State private var copiedLook: EditRecipe?
    @State private var pickerItem: PhotosPickerItem?
    @State private var showsSettings = false
    @State private var confirmsDelete = false
    @State private var isWorking = false
    @State private var notice: Notice?
    @State private var savedCount = 0

    private var shown: [RollItem] { lovedOnly ? items.filter(\.isFavorite) : items }
    private var chosen: [RollItem] { items.filter { selection.contains($0.id) } }

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 6), count: 3)

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Theme.Spacing.lg) {
                    RollBanner(openCollage: { studio.tab = .collage }, openFilms: { studio.tab = .films })
                    if items.isEmpty {
                        RollEmptyState(pickerItem: $pickerItem) { studio.tab = .camera }
                    } else {
                        VStack(spacing: Theme.Spacing.sm) {
                            gridBar
                            if shown.isEmpty {
                                Text("Tap the heart on a print to keep it here.")
                                    .font(Theme.Typeface.callout)
                                    .foregroundStyle(Theme.secondary)
                                    .multilineTextAlignment(.center)
                                    .padding(.horizontal, Theme.Spacing.gutter)
                                    .padding(.top, Theme.Spacing.xl)
                            } else {
                                LazyVGrid(columns: columns, spacing: 6) {
                                    ForEach(shown) { item in
                                        cell(item)
                                    }
                                }
                                .padding(.horizontal, Theme.Spacing.xs)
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
                        lovedOnly.toggle()
                    }
                }
                .background(Theme.background)
            }
            .background(Theme.background)
            .toolbarVisibility(.hidden, for: .navigationBar)
            .navigationDestination(for: UUID.self) { id in
                if let item = items.first(where: { $0.id == id }) {
                    PrintDetailView(item: item)
                }
            }
            .safeAreaInset(edge: .bottom) {
                if isSelecting {
                    SelectionDock(
                        count: selection.count,
                        canEdit: chosen.count == 1 && chosen.first?.kind == .photo,
                        canCopy: chosen.count == 1 && chosen.first?.recipe != nil,
                        canPaste: copiedLook != nil && chosen.contains { $0.kind == .photo },
                        isWorking: isWorking,
                        onEdit: editSelection,
                        onCopy: copySelection,
                        onPaste: pasteSelection,
                        onSave: saveSelection,
                        onDelete: { confirmsDelete = true }
                    )
                    .transition(.opacity.combined(with: .offset(y: 8)))
                }
            }
            .animation(Motion.step, value: isSelecting)
            .animation(Motion.step, value: lovedOnly)
            .onChange(of: pickerItem) { _, item in open(item) }
            .sheet(isPresented: $showsSettings) { SettingsView() }
            .confirmationDialog(
                deleteTitle, isPresented: $confirmsDelete, titleVisibility: .visible
            ) {
                Button("Delete", role: .destructive, action: deleteSelection)
            } message: {
                Text("They are removed from \(AppConfig.name). Copies already saved to Photos stay there.")
            }
            .noticeAlert($notice)
            .sensoryFeedback(.selection, trigger: selection)
            .sensoryFeedback(.success, trigger: savedCount)
        }
    }

    private var selectionTitle: String {
        selection.isEmpty ? "Select prints" : "\(selection.count) selected"
    }

    /// The count, importing a photo, and Select.
    private var gridBar: some View {
        HStack(spacing: Theme.Spacing.xs) {
            Text(shown.count == 1 ? "1 print" : "\(shown.count) prints")
                .font(Theme.Typeface.callout.weight(.medium))
                .foregroundStyle(Theme.secondary)
                .monospacedDigit()
                .contentTransition(.numericText(value: Double(shown.count)))
                .frame(maxWidth: .infinity, alignment: .leading)
            if !isSelecting {
                PhotosPicker(selection: $pickerItem, matching: .images) {
                    Image(systemName: "plus")
                        .font(.body.weight(.semibold))
                        .foregroundStyle(Theme.ink)
                        .frame(width: 36, height: 36)
                        .background(Theme.surface, in: .circle)
                        .frame(width: Theme.Size.tap, height: Theme.Size.tap)
                        .contentShape(.circle)
                }
                .buttonStyle(PressStyle())
                .accessibilityLabel("Edit a photo")
            }
            Button {
                isSelecting.toggle()
                selection = []
            } label: {
                Text(isSelecting ? "Done" : "Select")
                    .font(Theme.Typeface.callout.weight(.semibold))
                    .lineLimit(1)
                    .foregroundStyle(isSelecting ? Theme.background : Theme.ink)
                    .padding(.horizontal, Theme.Spacing.md)
                    .frame(minHeight: 36)
                    .background(isSelecting ? Theme.ink : Theme.surface, in: .capsule)
                    .frame(minHeight: Theme.Size.tap)
                    .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }

    private var deleteTitle: String {
        selection.count == 1 ? "Delete 1 print?" : "Delete \(selection.count) prints?"
    }

    @ViewBuilder
    private func cell(_ item: RollItem) -> some View {
        let isOn = selection.contains(item.id)
        // A clear tall shape sets the cell's size; the photo fills it and is cropped to it.
        let thumb = Color.clear
            .aspectRatio(0.6, contentMode: .fit)
            .overlay { StoredImage(url: RollFiles.thumbnail(item.id), version: item.recipeData) }
            .clipShape(.rect(cornerRadius: Theme.Radius.cell))
            // A print with a paper border is almost the colour of the page in light mode; the
            // hairline keeps every cell the same size to the eye.
            .overlay { RoundedRectangle(cornerRadius: Theme.Radius.cell).strokeBorder(Theme.hairline) }
            .contentShape(.rect(cornerRadius: Theme.Radius.cell))
        if isSelecting {
            Button {
                if isOn { selection.remove(item.id) } else { selection.insert(item.id) }
            } label: {
                thumb
                    .overlay {
                        RoundedRectangle(cornerRadius: Theme.Radius.cell)
                            .strokeBorder(Theme.accent, lineWidth: isOn ? 3 : 0)
                    }
                    .overlay(alignment: .bottomTrailing) {
                        SelectionMark(isOn: isOn).padding(Theme.Spacing.xs)
                    }
                    .animation(Motion.quick, value: isOn)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(item.accessibilityName)
            .accessibilityAddTraits(isOn ? .isSelected : [])
        } else {
            NavigationLink(value: item.id) {
                thumb.overlay(alignment: .topTrailing) {
                    if item.isFavorite {
                        Image(systemName: "heart.fill")
                            // A badge on a fixed-size cell, so it stays small at every text size.
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(.white)
                            .shadow(radius: 2)
                            .padding(Theme.Spacing.xs)
                    }
                }
            }
            .buttonStyle(.plain)
            .accessibilityLabel(item.accessibilityName)
            .contextMenu {
                Button("Select", systemImage: "checkmark.circle") {
                    isSelecting = true
                    selection = [item.id]
                }
            }
        }
    }

    // MARK: - Actions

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
        guard let item = chosen.first, let source = Darkroom.original(of: item) else { return }
        isSelecting = false
        selection = []
        studio.edit(source, recipe: item.recipe ?? .original, item: item)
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
                guard let source = Darkroom.original(of: item) else { continue }
                // Keep each print's own crop; the look is the film, light, frame and adjustments.
                var recipe = look
                recipe.crop = item.recipe?.crop ?? look.crop
                if (try? await Darkroom.redevelop(item, source: source, recipe: recipe, in: context)) != nil {
                    done += 1
                }
            }
            savedCount += 1
            studio.showToast(done == 1 ? "Look pasted on 1 print" : "Look pasted on \(done) prints")
            isSelecting = false
            selection = []
        }
    }

    private func saveSelection() {
        let list = chosen
        guard !list.isEmpty else { return }
        isWorking = true
        Task {
            defer { isWorking = false }
            if let problem = await RollActions.saveToPhotos(list) {
                notice = problem
            } else {
                savedCount += 1
                studio.showToast(list.count == 1 ? "Saved to Photos" : "\(list.count) saved to Photos")
                isSelecting = false
                selection = []
            }
        }
    }

    private func deleteSelection() {
        for item in items where selection.contains(item.id) {
            Darkroom.delete(item, in: context)
        }
        selection = []
        isSelecting = false
    }
}
