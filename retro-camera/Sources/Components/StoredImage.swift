import SwiftUI

/// A print or thumbnail from the app's own files, loaded off the main actor.
struct StoredImage: View {
    let url: URL
    var contentMode: ContentMode = .fill
    /// Changes when the file is rewritten at the same URL (a re-edited print), to load it again.
    var version: Data?

    @State private var image: UIImage?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            // A fitted print sits on whatever is behind it, so only a filled tile gets a placeholder.
            if contentMode == .fill { Theme.raised }
            if let image {
                Image(uiImage: image)
                    .resizable()
                    .aspectRatio(contentMode: contentMode)
                    .transition(.opacity)
            }
        }
        .animation(reduceMotion ? nil : Motion.develop, value: image)
        .task(id: LoadKey(url: url, version: version)) {
            image = await ImageFiles.load(url)
        }
    }

    private struct LoadKey: Equatable {
        let url: URL
        let version: Data?
    }
}
