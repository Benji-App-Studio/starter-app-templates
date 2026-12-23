import SwiftUI

/// A plain cloth-bound cover for a book without a photo: a colour picked from the title, a spine
/// line, the title and the author. Sizes follow the width so it reads at 36 pt and at 200 pt.
struct ClothCover: View {
    let title: String
    let author: String
    let width: CGFloat

    /// Deep, muted cloth colours. Cream text reads on all of them.
    private static let cloths: [UInt32] = [0x7A3B2E, 0x2F5D50, 0x2C4A6E, 0x6B3A5B, 0x8A6A1F, 0x3E4A3A, 0x5A3E2B, 0x364B63]
    private static let cream = Color(light: 0xF8EFDD, dark: 0xF8EFDD)

    private var cloth: Color {
        let sum = title.unicodeScalars.reduce(0) { $0 &+ Int($1.value) }
        let hex = Self.cloths[sum % Self.cloths.count]
        return Color(light: hex, dark: hex)
    }

    private var scale: CGFloat { width / Theme.Size.gridCoverWidth }

    var body: some View {
        ZStack(alignment: .leading) {
            cloth
            Rectangle()
                .fill(.black.opacity(0.18))
                .frame(width: max(3 * scale, 1.5))
                .padding(.leading, 6 * scale)
            if width >= Theme.Size.rowCoverWidth {
                VStack(alignment: .leading, spacing: 4 * scale) {
                    Text(title.isEmpty ? "Untitled" : title)
                        .font(.system(size: 13 * scale, weight: .bold, design: .serif))
                        .lineLimit(4)
                        .minimumScaleFactor(0.7)
                    Rectangle().fill(Self.cream.opacity(0.6)).frame(width: 18 * scale, height: max(scale, 0.5))
                    Text(author)
                        .font(.system(size: 9 * scale, weight: .medium, design: .serif))
                        .lineLimit(2)
                        .minimumScaleFactor(0.7)
                        .opacity(0.85)
                }
                .foregroundStyle(Self.cream)
                .multilineTextAlignment(.leading)
                .padding(.leading, 16 * scale)
                .padding(.trailing, 8 * scale)
                .padding(.vertical, 12 * scale)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            }
        }
        .accessibilityHidden(true)
    }
}
