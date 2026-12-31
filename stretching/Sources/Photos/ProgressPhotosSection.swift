import PhotosUI
import SwiftData
import SwiftUI

/// Progress photos, newest first, with Add a photo (camera when there is one, or the library).
/// Photos are stored on this iPhone only. Tap one to see it larger or delete it.
struct ProgressPhotosSection: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \ProgressPhoto.takenAt, order: .reverse) private var photos: [ProgressPhoto]
    @State private var picking = false
    @State private var showsCamera = false
    @State private var choosesSource = false
    @State private var libraryItem: PhotosPickerItem?
    @State private var viewing: ProgressPhoto?
    @State private var notice: Notice?

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            SectionHeader(title: "Progress photos")
            ScrollView(.horizontal) {
                // Fixed-size tiles: their labels stop growing at the first accessibility size.
                HStack(spacing: Theme.Spacing.sm) {
                    Button { addPhoto() } label: {
                        VStack(spacing: Theme.Spacing.xs) {
                            Image(systemName: "camera.fill").font(.title3)
                            Text("Add a photo")
                                .font(Theme.Typeface.caption.weight(.semibold))
                                .multilineTextAlignment(.center)
                        }
                        .foregroundStyle(Theme.accent)
                        .frame(width: Theme.Size.photoTile, height: Theme.Size.photoTile * 1.3)
                        .background(Theme.accentSoft, in: .rect(cornerRadius: Theme.Radius.control))
                    }
                    .buttonStyle(PressStyle())
                    ForEach(photos) { photo in
                        Button { viewing = photo } label: {
                            PhotoThumb(data: photo.imageData)
                                .frame(width: Theme.Size.photoTile, height: Theme.Size.photoTile * 1.3)
                                .clipShape(.rect(cornerRadius: Theme.Radius.control))
                                .overlay(alignment: .bottomLeading) {
                                    Text(photo.takenAt.formatted(.dateTime.day().month(.abbreviated)))
                                        .font(Theme.Typeface.badge)
                                        .foregroundStyle(.white)
                                        .padding(Theme.Spacing.xxs)
                                        .background(.black.opacity(0.45), in: .rect(cornerRadius: 6))
                                        .padding(Theme.Spacing.xxs)
                                }
                        }
                        .buttonStyle(PressStyle())
                        .accessibilityLabel("Progress photo, \(photo.takenAt.formatted(date: .long, time: .omitted))")
                    }
                }
            }
            .scrollIndicators(.hidden)
            .dynamicTypeSize(...Theme.denseTypeLimit)
            if photos.isEmpty {
                Text("Take a photo in the same pose every few weeks to see how far you have come. They stay on this iPhone.")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
            }
        }
        .confirmationDialog("Add a progress photo", isPresented: $choosesSource) {
            Button("Take photo") { showsCamera = true }
            Button("Choose from library") { picking = true }
        }
        .photosPicker(isPresented: $picking, selection: $libraryItem, matching: .images)
        .fullScreenCover(isPresented: $showsCamera) {
            CameraPicker { data in Task { store(await PhotoFile.compressed(data)) } } onClose: { showsCamera = false }
                .ignoresSafeArea()
        }
        .sheet(item: $viewing) { photo in
            PhotoViewer(photo: photo)
        }
        .onChange(of: libraryItem) { _, item in
            guard let item else { return }
            // Free at once, so the same photo or the next one can be chosen while this one loads.
            libraryItem = nil
            Task { store(await PhotoFile.load(item)) }
        }
        .noticeAlert($notice)
    }

    /// The camera only appears where there is one; the simulator goes straight to the library.
    private func addPhoto() {
        if CameraPicker.isAvailable {
            choosesSource = true
        } else {
            picking = true
        }
    }

    private func store(_ data: Data?) {
        guard let data else { return notice = PhotoFile.unreadable }
        context.insert(ProgressPhoto(imageData: data))
        try? context.save()
    }
}
