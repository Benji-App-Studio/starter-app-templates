import PhotosUI
import SwiftUI

/// "Add Photo" pill; once a photo is chosen it shows a thumbnail with a remove button.
struct PhotoButton: View {
    @Binding var photo: Data?
    @State private var item: PhotosPickerItem?

    var body: some View {
        VStack(spacing: Theme.Spacing.sm) {
            if let photo, let image = UIImage(data: photo) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(height: 180)
                    .frame(maxWidth: .infinity)
                    .clipShape(.rect(cornerRadius: Theme.Radius.control))
                    .contentShape(.rect(cornerRadius: Theme.Radius.control))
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
            PhotosPicker(photo == nil ? "Add Photo" : "Change Photo", selection: $item, matching: .images)
                .font(Theme.Typeface.callout.weight(.semibold))
                .foregroundStyle(Theme.ink)
                .padding(.horizontal, Theme.Spacing.lg)
                .frame(minHeight: Theme.Size.minTap)
                .background(Theme.surface, in: .capsule)
                .overlay { Capsule().strokeBorder(Theme.hairline) }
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
