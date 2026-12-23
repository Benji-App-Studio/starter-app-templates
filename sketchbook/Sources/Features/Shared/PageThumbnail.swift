import SwiftUI

/// A page in a journal grid: its saved thumbnail on paper, or the bare ruling while blank.
struct PageThumbnail: View {
    let page: Page

    var body: some View {
        Theme.paper
            .aspectRatio(3 / 4, contentMode: .fit)
            .overlay {
                if let data = page.thumbnail, let image = UIImage(data: data) {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFit()
                }
            }
            .clipShape(.rect(cornerRadius: Theme.Radius.small))
            .overlay { RoundedRectangle(cornerRadius: Theme.Radius.small).strokeBorder(Theme.hairline) }
            .shadow(color: .black.opacity(0.08), radius: 6, y: 3)
    }
}
