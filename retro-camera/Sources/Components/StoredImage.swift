import SwiftUI

/// A print or thumbnail from the app's own files, loaded off the main actor.
struct StoredImage: View {
    let url: URL
    var contentMode: ContentMode = .fill

    @State private var image: UIImage?

    var body: some View {
        ZStack {
            Theme.raised
            if let image {
                Image(uiImage: image)
                    .resizable()
                    .aspectRatio(contentMode: contentMode)
                    .transition(.opacity)
            }
        }
        .animation(Motion.develop, value: image)
        .task(id: url) {
            image = await ImageFiles.load(url)
        }
    }
}
