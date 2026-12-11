import SwiftUI

/// A board photo with its caption on a soft shade at the bottom.
struct VisionPhotoTile: View {
    let photo: VisionPhoto

    var body: some View {
        PhotoView(data: photo.data, maxPixel: 500)
            .aspectRatio(0.8, contentMode: .fit)
            .overlay(alignment: .bottomLeading) {
                if !photo.caption.isEmpty {
                    Text(photo.caption)
                        .font(Theme.Typeface.subheadline.weight(.semibold))
                        .foregroundStyle(.white)
                        .lineLimit(2)
                        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                        .multilineTextAlignment(.leading)
                        .padding(Theme.Spacing.sm)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(LinearGradient(colors: [.clear, .black.opacity(0.55)], startPoint: .top, endPoint: .bottom))
                }
            }
            .clipShape(.rect(cornerRadius: Theme.Radius.control))
            .contentShape(.rect(cornerRadius: Theme.Radius.control))
            .accessibilityElement()
            .accessibilityLabel(photo.caption.isEmpty ? "Photo" : photo.caption)
            .accessibilityHint("Edit caption")
    }
}
