import SwiftUI

/// A stored photo, decoded once off the main thread and kept while its data stays the same, so a
/// scrolling feed never decodes it again on each draw.
struct StoredPhoto: View {
    let data: Data
    @State private var image: UIImage?

    var body: some View {
        ZStack {
            Theme.fill
            if let image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .transition(.opacity)
            }
        }
        .animation(Motion.quick, value: image == nil)
        .task(id: data) { image = await Self.decode(data) }
    }

    private nonisolated static func decode(_ data: Data) async -> UIImage? {
        await UIImage(data: data)?.byPreparingForDisplay()
    }
}
