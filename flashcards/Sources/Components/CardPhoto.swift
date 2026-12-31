import SwiftUI

/// The picture on a side of a card. Decoded once and kept while there is memory for it.
struct CardPhoto: View {
    let data: Data

    private static let decoded = NSCache<NSData, UIImage>()

    var body: some View {
        if let image {
            Image(uiImage: image)
                .resizable()
                .scaledToFit()
                .clipShape(.rect(cornerRadius: Theme.Radius.control))
                .accessibilityLabel("Picture on the card")
        }
    }

    private var image: UIImage? {
        if let known = Self.decoded.object(forKey: data as NSData) { return known }
        guard let image = UIImage(data: data) else { return nil }
        Self.decoded.setObject(image, forKey: data as NSData)
        return image
    }
}
