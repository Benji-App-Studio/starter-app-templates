import PhotosUI
import SwiftData
import SwiftUI

/// The collection: every print and collage made in the app, newest first. Tap to open; Select to
/// save several to Photos or delete them.
struct RollView: View {
    @Environment(StudioModel.self) private var studio
    @Environment(\.modelContext) private var context
    @Query(sort: \RollItem.createdAt, order: .reverse, animation: Motion.step) private var items: [RollItem]

    @State private var filter = RollFilter.all
    @State private var isSelecting = false
    @State private var selection: Set<UUID> = []
    @State private var pickerItem: PhotosPickerItem?
    @State private var showsSettings = false
    @State private var confirmsDelete = false
    @State private var isSaving = false
    @State private var notice: Notice?
    @State private var savedCount = 0

    private var shown: [RollItem] {
        switch filter {
        case .all: items
        case .photos: items.filter { $0.kind == .photo }
        case .collages: items.filter { $0.kind == .collage }
        case .favorites: items.filter(\.isFavorite)
        }
    }

    private let columns = [GridItem(.adaptive(minimum: 104), spacing: 2)]

    var body: some View {
        NavigationStack {
            Group {
                if items.isEmpty {
                    RollEmptyState(pickerItem: $pickerItem) { studio.tab = .camera }
                } else {
                    ScrollView {
                        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                            Picker("Show", selection: $filter) {
                                ForEach(RollFilter.allCases) { Text($0.title).tag($0) }
                            }
                            .pickerStyle(.segmented)
                            .padding(.horizontal, Theme.Spacing.gutter)

                            if shown.isEmpty {
                                Text(filter.emptyLine)
                                    .font(Theme.Typeface.callout)
                                    .foregroundStyle(Theme.secondary)
                                    .padding(.horizontal, Theme.Spacing.gutter)
                                    .padding(.top, Theme.Spacing.xl)
                            } else {
                                LazyVGrid(columns: columns, spacing: 2) {
                                    ForEach(shown) { item in
                                        cell(item)
                                    }
                                }
                            }
                        }
                        .padding(.top, Theme.Spacing.xs)
                        .padding(.bottom, Theme.Spacing.section)
                    }
                }
            }
            .background(Theme.background)
            .navigationTitle("Roll")
            .toolbar { toolbar }
            .navigationDestination(for: UUID.self) { id in
                if let item = items.first(where: { $0.id == id }) {
                    PrintDetailView(item: item)
                }
            }
            .safeAreaInset(edge: .bottom) {
                if isSelecting {
                    SelectionDock(
                        count: selection.count,
                        isSaving: isSaving,
                        onSave: saveSelection,
                        onDelete: { confirmsDelete = true }
                    )
                    .transition(.opacity)
                }
            }
            .animation(Motion.step, value: isSelecting)
            .onChange(of: pickerItem) { _, item in open(item) }
            .sheet(isPresented: $showsSettings) { SettingsView() }
            .confirmationDialog(
                deleteTitle, isPresented: $confirmsDelete, titleVisibility: .visible
            ) {
                Button("Delete", role: .destructive, action: deleteSelection)
            } message: {
                Text("They are removed from Grainbox. Copies already saved to Photos stay there.")
            }
            .noticeAlert($notice)
            .sensoryFeedback(.selection, trigger: selection)
            .sensoryFeedback(.success, trigger: savedCount)
        }
    }

    @ToolbarContentBuilder
    private var toolbar: some ToolbarContent {
        ToolbarItem(placement: .topBarLeading) {
            Button("Settings", systemImage: "line.3.horizontal") { showsSettings = true }
        }
        if !items.isEmpty {
            ToolbarItem(placement: .topBarTrailing) {
                Button(isSelecting ? "Done" : "Select") {
                    isSelecting.toggle()
                    selection = []
                }
            }
        }
        if !isSelecting {
            ToolbarItem(placement: .topBarTrailing) {
                PhotosPicker(selection: $pickerItem, matching: .images) {
                    Label("Edit a photo", systemImage: "photo.badge.plus")
                }
            }
        }
    }

    private var deleteTitle: String {
        selection.count == 1 ? "Delete 1 print?" : "Delete \(selection.count) prints?"
    }

    @ViewBuilder
    private func cell(_ item: RollItem) -> some View {
        // A clear square sets the cell's size; the photo fills it and is cropped to it.
        let thumb = Color.clear
            .aspectRatio(1, contentMode: .fit)
            .overlay { StoredImage(url: RollFiles.thumbnail(item.id), version: item.recipeData) }
            .clipped()
            .contentShape(.rect)
        if isSelecting {
            Button {
                if selection.contains(item.id) { selection.remove(item.id) } else { selection.insert(item.id) }
            } label: {
                thumb.overlay(alignment: .bottomTrailing) {
                    SelectionMark(isOn: selection.contains(item.id))
                        .padding(Theme.Spacing.xs)
                }
                .opacity(selection.contains(item.id) ? 0.8 : 1)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(item.accessibilityName)
            .accessibilityAddTraits(selection.contains(item.id) ? .isSelected : [])
        } else {
            NavigationLink(value: item.id) {
                thumb.overlay(alignment: .topTrailing) {
                    if item.isFavorite {
                        Image(systemName: "heart.fill")
                            .font(.caption)
                            .foregroundStyle(.white)
                            .shadow(radius: 2)
                            .padding(Theme.Spacing.xs)
                    }
                }
            }
            .buttonStyle(.plain)
            .accessibilityLabel(item.accessibilityName)
        }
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

    private func saveSelection() {
        let chosen = items.filter { selection.contains($0.id) }
        guard !chosen.isEmpty else { return }
        isSaving = true
        Task {
            defer { isSaving = false }
            if let problem = await RollActions.saveToPhotos(chosen) {
                notice = problem
            } else {
                savedCount += 1
                studio.showToast(chosen.count == 1 ? "Saved to Photos" : "\(chosen.count) saved to Photos")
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
