import SwiftUI
import UIKit

/// A stored photo. It is read once, away from the main thread, at the size it is shown.
struct PhotoThumb: View {
    let data: Data
    /// The largest side to read, in pixels.
    var side: CGFloat = 480
    var contentMode = ContentMode.fill
    @State private var picture: UIImage?
    @State private var isUnreadable = false

    var body: some View {
        ZStack {
            if let picture {
                Image(uiImage: picture)
                    .resizable()
                    .aspectRatio(contentMode: contentMode)
            } else {
                Theme.well
                if isUnreadable {
                    Image(systemName: "photo.badge.exclamationmark")
                        .font(.title2)
                        .foregroundStyle(Theme.muted)
                }
            }
        }
        .task(id: data) {
            picture = await PhotoFile.picture(data, side: side)
            isUnreadable = picture == nil
        }
    }
}
