import SwiftUI

/// The soft blur of a book's own cover behind its page, fading into the paper.
struct CoverGlow: View {
    let book: Book

    var body: some View {
        BookCover(book: book, width: Theme.Size.heroCoverWidth)
            .scaleEffect(1.6)
            .blur(radius: 60)
            .opacity(0.35)
            .frame(maxWidth: .infinity)
            .frame(height: Theme.Size.ring * 1.5, alignment: .top)
            .mask {
                LinearGradient(colors: [.black, .black.opacity(0)], startPoint: .top, endPoint: .bottom)
            }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}
