import PhotosUI
import SwiftUI

/// The centered "Add Photo" pill under the ledger; once a photo is chosen it shows above with a remove button.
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
                    .clipShape(.rect(cornerRadius: Theme.Radius.field))
                    .contentShape(.rect(cornerRadius: Theme.Radius.field))
                    .overlay(alignment: .topTrailing) {
                        Button {
                            self.photo = nil
                            item = nil
                        } label: {
                            Image(systemName: "xmark")
                                .font(.footnote.weight(.bold))
                                .foregroundStyle(.white)
                                .frame(width: 30, height: 30)
                                .background(.black.opacity(0.5), in: .circle)
                                .frame(width: Theme.Size.minTap, height: Theme.Size.minTap)
                        }
                        .accessibilityLabel("Remove photo")
                    }
                    .transition(.opacity)
            }
            let title = photo == nil ? "Add Photo" : "Change Photo"
            PhotosPicker(selection: $item, matching: .images) {
                PhotoPill(title: title)
            }
            .buttonStyle(PressStyle())
        }
        .animation(Motion.card, value: photo == nil)
        .onChange(of: item) { _, new in
            guard let new else { return }
            Task {
                if let data = try? await new.loadTransferable(type: Data.self),
                   let image = UIImage(data: data),
                   let compressed = image.jpegData(compressionQuality: 0.7) {
                    photo = compressed
                }
            }
        }
    }
}
