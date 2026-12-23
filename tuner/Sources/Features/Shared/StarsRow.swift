import SwiftUI

/// Three stars, `earned` of them gold.
struct StarsRow: View {
    let earned: Int
    var size: Font = Theme.Typeface.caption

    var body: some View {
        HStack(spacing: 2) {
            ForEach(0..<3, id: \.self) { index in
                Image(systemName: "star.fill")
                    .foregroundStyle(index < earned ? Theme.gold : Theme.track)
            }
        }
        .font(size)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(earned) of 3 stars")
    }
}
