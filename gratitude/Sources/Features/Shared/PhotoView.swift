import SwiftUI

/// A stored photo, decoded off the main thread at a small size so lists stay smooth.
struct PhotoView: View {
    let data: Data
    var maxPixel: CGFloat = 600
    @State private var image: UIImage?

    var body: some View {
        Rectangle()
            .fill(Theme.raised)
            .overlay {
                if let image {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .transition(.opacity)
                }
            }
            .clipped()
            .contentShape(.rect)
            .animation(Motion.quick, value: image == nil)
            .task(id: data) {
                guard let small = await ImageImport.downsample(data, maxPixel: maxPixel) else { return }
                image = UIImage(data: small)
            }
            .accessibilityHidden(true)
    }
}
