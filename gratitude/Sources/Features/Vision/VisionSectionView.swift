import PhotosUI
import SwiftData
import SwiftUI

/// One goal area: its name, its photos in a grid with captions, and a tile to add more.
struct VisionSectionView: View {
    let section: VisionSection
    @Binding var toast: Toast?
    @Environment(\.modelContext) private var context
    @State private var pickerItems: [PhotosPickerItem] = []
    @State private var isImporting = false
    @State private var editing: VisionPhoto?
    @State private var renames = false
    @State private var newName = ""
    @State private var confirmsDelete = false
    @State private var added = 0

    private let columns = [GridItem(.flexible(), spacing: Theme.Spacing.xs), GridItem(.flexible(), spacing: Theme.Spacing.xs)]

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            HStack {
                Text(section.name)
                    .font(Theme.Typeface.title3)
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                Spacer()
                Menu {
                    Button("Rename", systemImage: "pencil") {
                        newName = section.name
                        renames = true
                    }
                    Button("Delete section", systemImage: "trash", role: .destructive) { confirmsDelete = true }
                } label: {
                    Image(systemName: "ellipsis")
                        .font(.body.weight(.semibold))
                        .foregroundStyle(Theme.accent)
                        .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                        .contentShape(.rect)
                }
                .accessibilityLabel("\(section.name) options")
            }
            if section.photos.isEmpty && !isImporting {
                emptySection
            } else {
                LazyVGrid(columns: columns, spacing: Theme.Spacing.xs) {
                    ForEach(section.sortedPhotos) { photo in
                        Button { editing = photo } label: {
                            VisionPhotoTile(photo: photo)
                        }
                        .buttonStyle(PressStyle(scale: 0.97))
                    }
                    if isImporting {
                        ProgressView()
                            .frame(maxWidth: .infinity)
                            .aspectRatio(0.8, contentMode: .fit)
                            .background(Theme.raised, in: .rect(cornerRadius: Theme.Radius.control))
                    }
                    picker { AddPhotosTile() }
                }
                .animation(Motion.list, value: section.photos.count)
            }
        }
        .onChange(of: pickerItems) { _, items in
            Task { await importPhotos(items) }
        }
        .sensoryFeedback(.success, trigger: added)
        .sheet(item: $editing) { photo in
            VisionPhotoEditor(photo: photo)
        }
        .alert("Rename section", isPresented: $renames) {
            TextField("Section name", text: $newName)
            Button("Save") {
                let name = newName.trimmingCharacters(in: .whitespacesAndNewlines)
                if !name.isEmpty { section.name = name }
            }
            Button("Cancel", role: .cancel) {}
        }
        .confirmationDialog("Delete \u{201C}\(section.name)\u{201D}?", isPresented: $confirmsDelete, titleVisibility: .visible) {
            Button("Delete section", role: .destructive) { context.delete(section) }
        } message: {
            Text("Its photos are removed from this board. Your photo library is not touched.")
        }
    }

    private var emptySection: some View {
        VStack(spacing: Theme.Spacing.sm) {
            ArtImage("art-vision-add", height: Theme.Size.smallArt)
            Text("Start manifesting your \(section.name.lowercased())")
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
            Text("Add photos that show what you want this to look like.")
                .font(Theme.Typeface.subheadline)
                .foregroundStyle(Theme.secondary)
                .multilineTextAlignment(.center)
            picker {
                Label("Add photos", systemImage: "photo.badge.plus")
            }
            .font(Theme.Typeface.callout.weight(.semibold))
            .frame(minHeight: Theme.Size.tapTarget)
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity)
        .padding(Theme.Spacing.md)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
    }

    private func picker<Label: View>(@ViewBuilder label: @escaping @Sendable () -> Label) -> some View {
        PhotosPicker(selection: $pickerItems, maxSelectionCount: 10, matching: .images, photoLibrary: .shared(), label: label)
            .accessibilityLabel("Add photos to \(section.name)")
    }

    private func importPhotos(_ items: [PhotosPickerItem]) async {
        guard !items.isEmpty else { return }
        isImporting = true
        defer {
            isImporting = false
            pickerItems = []
        }
        var order = (section.photos.map(\.order).max() ?? -1) + 1
        var count = 0
        for item in items {
            guard let raw = try? await item.loadTransferable(type: Data.self),
                  let small = await ImageImport.downsample(raw) else { continue }
            section.photos.append(VisionPhoto(data: small, order: order))
            order += 1
            count += 1
        }
        if count > 0 {
            added += 1
            toast = Toast(symbol: "sparkles", message: "Your goal is looking great!")
        }
    }
}

/// The dashed "Add photos" tile at the end of a section. Nonisolated so the photo picker's
/// Sendable label closure can create it; its body still runs on the main actor.
nonisolated private struct AddPhotosTile: View {
    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
            Image(systemName: "plus")
                .font(.title2.weight(.semibold))
            Text("Add photos")
                .font(Theme.Typeface.subheadline.weight(.semibold))
        }
        .foregroundStyle(Theme.accent)
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .aspectRatio(0.8, contentMode: .fit)
        .background {
            RoundedRectangle(cornerRadius: Theme.Radius.control)
                .strokeBorder(Theme.accent.opacity(0.4), style: StrokeStyle(lineWidth: 1.5, dash: [6, 5]))
        }
    }
}
