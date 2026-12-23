import SwiftUI

/// Four stars from mild to severe. Tapping the current level clears it.
struct StarRating: View {
    let level: Int
    let onLevel: (Int) -> Void
    private static let labels = ["Mild", "Moderate", "Strong", "Severe"]

    var body: some View {
        HStack(spacing: 0) {
            ForEach(1...4, id: \.self) { star in
                Button {
                    onLevel(star)
                } label: {
                    Image(systemName: star <= level ? "star.fill" : "star")
                        .font(.callout)
                        .foregroundStyle(star <= level ? Theme.star : Theme.hairline)
                        .frame(width: 32, height: Theme.Size.tapTarget)
                        .contentShape(.rect)
                }
                .buttonStyle(PressStyle())
                .accessibilityLabel(Self.labels[star - 1])
                .accessibilityAddTraits(star == level ? .isSelected : [])
            }
        }
        .animation(Motion.quick, value: level)
        .sensoryFeedback(.selection, trigger: level)
    }
}
