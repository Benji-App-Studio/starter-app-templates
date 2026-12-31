import SwiftUI

/// A section that rolls open under its row and rolls up again, like a mat. Change `isOpen` with an
/// animation; the rows below move with its edge.
struct Unrolled<Content: View>: View {
    let isOpen: Bool
    @ViewBuilder let content: Content

    var body: some View {
        VStack(spacing: 0) {
            if isOpen {
                content
                    .transition(.identity)
            }
        }
        .frame(maxWidth: .infinity, alignment: .top)
        .clipped()
    }
}
