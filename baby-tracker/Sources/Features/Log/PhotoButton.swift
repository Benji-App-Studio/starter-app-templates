import PhotosUI
import SwiftUI

/// The centered "Add photo" pill under the form; once a photo is chosen it shows above with a remove button.
struct PhotoButton: View {
    @Binding var photo: Data?
    @State private var item: PhotosPickerItem?

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            if let photo, let image = UIImage(data: photo) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(height: 180)
                    .frame(maxWidth: .infinity)
                    .clipShape(.rect(cornerRadius: Theme.Radius.card))
                    .contentShape(.rect(cornerRadius: Theme.Radius.card))
                    .overlay(alignment: .topTrailing) {
                        Button {
                            self.photo = nil
                            item = nil
                        } label: {
                            Image(systemName: "xmark")
                                .font(.footnote.weight(.bold))
                                .foregroundStyle(Theme.onScrim)
                                .frame(width: 30, height: 30)
                                .background(Theme.scrim, in: .circle)
                                .frame(width: Theme.Size.minTap, height: Theme.Size.minTap)
                        }
                        .accessibilityLabel("Remove photo")
                    }
                    .transition(Unfold())
            }
            let title = photo == nil ? "Add photo" : "Change photo"
            PhotosPicker(selection: $item, matching: .images) {
                PhotoPill(title: title)
            }
            .buttonStyle(PressStyle())
        }
        .animation(Motion.card, value: photo == nil)
        .onChange(of: item) { _, new in
            guard let new else { return }
            Task {
                guard let data = try? await new.loadTransferable(type: Data.self),
                      let small = await PhotoShrink.jpeg(from: data) else { return }
                photo = small
            }
        }
    }
}
