import SwiftUI

/// Rising bars with the first `level` of `count` filled: the picture for activity and experience
/// answers, drawn so it reads at any size.
struct LevelBars: View {
    let level: Int
    let count: Int

    var body: some View {
        HStack(alignment: .bottom, spacing: Theme.Size.optionArt / 12) {
            ForEach(1...max(count, 1), id: \.self) { bar in
                RoundedRectangle(cornerRadius: Theme.Size.optionArt / 16)
                    .fill(bar <= level ? Theme.success : Theme.track)
                    .frame(width: Theme.Size.optionArt / Double(count + 2),
                           height: Theme.Size.optionArt * (0.35 + 0.65 * Double(bar) / Double(max(count, 1))))
            }
        }
        .frame(width: Theme.Size.optionArt, height: Theme.Size.optionArt, alignment: .bottom)
        .accessibilityHidden(true)
    }
}
