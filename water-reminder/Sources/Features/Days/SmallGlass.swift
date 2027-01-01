import SwiftUI

/// A day as a small glass, as full as the day was.
struct SmallGlass: View {
    let share: Double
    var isDim = false

    var body: some View {
        GeometryReader { box in
            let glass = CupBody(style: .glass)
            ZStack {
                glass.fill(Theme.well)
                LevelFill(level: min(1, share) * 0.94)
                    .fill(share >= 1 ? Theme.accent : Theme.accent.opacity(0.62))
                    .clipShape(glass)
                if share >= 1 {
                    Image(systemName: "checkmark")
                        .font(.system(size: box.size.width * 0.36, weight: .heavy))
                        .foregroundStyle(Theme.onAccent)
                }
            }
            .opacity(isDim ? 0.45 : 1)
        }
        .aspectRatio(0.84, contentMode: .fit)
        .accessibilityHidden(true)
    }
}
