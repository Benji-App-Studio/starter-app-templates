import SwiftUI

/// The saved preview of a piece from My Work.
struct WorkThumbnail: View {
    let work: Artwork

    var body: some View {
        Theme.paper
            .aspectRatio(1, contentMode: .fit)
            .overlay {
                if let picture = WorkStore.thumbnail(for: work.id, revision: work.revision) {
                    Image(uiImage: picture)
                        .resizable()
                        .interpolation(.high)
                        .scaledToFit()
                }
            }
            .accessibilityHidden(true)
    }
}
