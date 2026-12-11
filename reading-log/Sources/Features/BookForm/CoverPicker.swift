import PhotosUI
import SwiftUI

/// The cover slot of the book form. Tap to choose a photo from the library; a photo can be
/// swapped or removed from the menu. The photo never leaves the phone.
struct CoverPicker: View {
    @Binding var draft: BookDraft
    var width: CGFloat = Theme.Size.gridCoverWidth
    @State private var item: PhotosPickerItem?
    @State private var showsPicker = false
    @State private var picks = 0

    private var hasCover: Bool {
        draft.newCover != nil || (!draft.removesCover && (draft.coverFile != nil || draft.sampleCover != nil))
    }

    var body: some View {
        Menu {
            Button("Choose photo", systemImage: "photo.on.rectangle") { showsPicker = true }
            if hasCover {
                Button("Remove cover", systemImage: "trash", role: .destructive) {
                    draft.newCover = nil
                    draft.removesCover = true
                }
            }
        } label: {
            cover
                .overlay(alignment: .bottomTrailing) {
                    Image(systemName: hasCover ? "pencil" : "plus")
                        .font(.footnote.weight(.bold))
                        .foregroundStyle(Theme.onAccent)
                        .frame(width: Theme.Spacing.section, height: Theme.Spacing.section)
                        .background(Theme.accent, in: .circle)
                        .overlay { Circle().strokeBorder(Theme.surface, lineWidth: Theme.Stroke.selected) }
                        .offset(x: Theme.Spacing.xs, y: Theme.Spacing.xs)
                }
        } primaryAction: {
            showsPicker = true
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(hasCover ? "Change cover photo" : "Add cover photo")
        .photosPicker(isPresented: $showsPicker, selection: $item, matching: .images)
        .onChange(of: item) { _, new in
            guard let new else { return }
            Task {
                if let data = try? await new.loadTransferable(type: Data.self), let image = UIImage(data: data) {
                    draft.newCover = image
                    draft.removesCover = false
                    picks += 1
                }
                item = nil
            }
        }
        .sensoryFeedback(.impact(weight: .light), trigger: picks)
    }

    @ViewBuilder private var cover: some View {
        if let image = draft.newCover {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(width: width, height: width / Theme.coverRatio)
                .clipShape(.rect(cornerRadius: Theme.Radius.cover))
        } else if hasCover {
            BookCover(title: draft.title, author: draft.author, coverFile: draft.coverFile, sampleCover: draft.sampleCover, width: width)
        } else {
            RoundedRectangle(cornerRadius: Theme.Radius.cover)
                .fill(Theme.well)
                .frame(width: width, height: width / Theme.coverRatio)
                .overlay {
                    VStack(spacing: Theme.Spacing.xs) {
                        Image(systemName: "camera")
                            .font(.title2)
                        Text("Add cover")
                            .font(Theme.Typeface.label)
                    }
                    .foregroundStyle(Theme.muted)
                }
                .overlay {
                    RoundedRectangle(cornerRadius: Theme.Radius.cover)
                        .strokeBorder(Theme.hairline, style: StrokeStyle(lineWidth: Theme.Stroke.hairline, dash: [5, 4]))
                }
        }
    }
}
