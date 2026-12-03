import SwiftUI

/// A three-stop slider: slowly but surely, in the middle, as fast as possible.
struct PaceSlider: View {
    @Binding var value: Double
    var tint: Color = Theme.accent

    private let stops = [("tortoise.fill", "Slowly but surely"), ("figure.walk", "In the middle"), ("hare.fill", "As fast as possible")]

    var body: some View {
        VStack(spacing: Theme.Spacing.sm) {
            HStack {
                ForEach(stops.indices, id: \.self) { index in
                    Image(systemName: stops[index].0)
                        .font(.title2)
                        .foregroundStyle(Int(value) == index ? tint : Theme.muted)
                        .frame(maxWidth: .infinity, alignment: alignment(index))
                }
            }
            .accessibilityHidden(true)
            Slider(value: $value, in: 0...2, step: 1)
                .tint(tint)
                .accessibilityLabel("Pace")
                .accessibilityValue(stops[Int(value)].1)
            HStack(alignment: .top) {
                ForEach(stops.indices, id: \.self) { index in
                    Text(stops[index].1)
                        .font(Int(value) == index ? Theme.Typeface.callout.weight(.semibold) : Theme.Typeface.callout)
                        .foregroundStyle(Int(value) == index ? Theme.ink : Theme.muted)
                        .multilineTextAlignment(textAlignment(index))
                        .frame(maxWidth: .infinity, alignment: alignment(index))
                }
            }
            .accessibilityHidden(true)
        }
        .sensoryFeedback(.selection, trigger: value)
        .animation(Motion.quick, value: value)
    }

    private func alignment(_ index: Int) -> Alignment {
        [.leading, .center, .trailing][index]
    }

    private func textAlignment(_ index: Int) -> TextAlignment {
        [.leading, .center, .trailing][index]
    }
}
