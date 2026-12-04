import SwiftUI

/// Three rising bars with the first `level` lit: the experience option's icon.
struct LevelBars: View {
    let level: Int
    var isSelected = false

    var body: some View {
        HStack(alignment: .bottom, spacing: Theme.Size.levelBarGap) {
            ForEach(1...3, id: \.self) { bar in
                RoundedRectangle(cornerRadius: Theme.Radius.block)
                    .fill(bar <= level ? (isSelected ? Theme.select : Theme.accent) : Theme.track)
                    .frame(width: Theme.Size.levelBarWidth,
                           height: Theme.Size.optionIcon * Double(bar + 1) / 4)
            }
        }
        .frame(width: Theme.Size.optionIcon, height: Theme.Size.optionIcon, alignment: .bottom)
    }
}
