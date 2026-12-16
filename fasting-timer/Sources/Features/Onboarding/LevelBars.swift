import SwiftUI

/// Four rising bars with the first `level` filled: the picture for activity and experience
/// answers, drawn so it reads at any size.
struct LevelBars: View {
    let level: Int
    var isSelected = false

    private static let count = 4

    var body: some View {
        HStack(alignment: .bottom, spacing: Theme.Size.optionArt / 12) {
            ForEach(1...Self.count, id: \.self) { bar in
                RoundedRectangle(cornerRadius: Theme.Size.optionArt / 16)
                    .fill(bar <= level ? Theme.success : Theme.track)
                    .frame(width: Theme.Size.optionArt / 6,
                           height: Theme.Size.optionArt * (0.35 + 0.65 * Double(bar) / Double(Self.count)))
            }
        }
        .frame(width: Theme.Size.optionArt, height: Theme.Size.optionArt, alignment: .bottom)
        .accessibilityHidden(true)
    }
}
