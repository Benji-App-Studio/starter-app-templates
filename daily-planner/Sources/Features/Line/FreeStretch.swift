import SwiftUI

/// Free time: bare rope with one bird for each free hour, longer when there is more of it. Tap to
/// hang something here.
struct FreeStretch: View {
    let start: Int
    let end: Int
    /// Free time that is over, or a past day: nothing to hang any more.
    let isOver: Bool
    /// Where Lumi stands on this stretch, 0 left to 1 right. The birds keep to the other half.
    let lumi: Double?
    let sag: CGFloat
    let onAdd: () -> Void

    var body: some View {
        Button(action: onAdd) {
            HStack(spacing: Theme.Spacing.xs) {
                Text(words)
                    .font(Theme.Typeface.subheadline.weight(.semibold).monospacedDigit())
                    .multilineTextAlignment(.leading)
                Spacer(minLength: Theme.Spacing.xs)
                if !isOver {
                    Image(systemName: "plus")
                        .font(.subheadline.weight(.bold))
                        .frame(width: 32, height: 32)
                        .overlay { Circle().strokeBorder(lineWidth: 1.5).opacity(0.55) }
                        .dynamicTypeSize(...DynamicTypeSize.xLarge)
                }
            }
            .foregroundStyle(Sky.ink(at: start))
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.top, sag + 14)
            .padding(.bottom, Theme.Spacing.sm + CGFloat(min((end - start) / 60, 7)) * 9)
            .frame(maxWidth: .infinity, minHeight: 62)
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle(scale: 0.98))
        .disabled(isOver)
        .overlay(alignment: birdSide) {
            HStack(spacing: 9) {
                ForEach(0..<birds, id: \.self) { index in
                    Bird(looksLeading: index % 2 == 1).frame(width: 24, height: 22)
                }
            }
            .padding(.horizontal, lumi == nil ? 0 : 20)
            .offset(y: sag - 20)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
        }
        .accessibilityLabel(isOver ? words : "\(words) from \(TimeText.clock(start)). Hang something here")
    }

    private var words: String { "\(DurationText.long(end - start)) free" }

    private var birds: Int { min((end - start) / 60, lumi == nil ? 5 : 3) }

    private var birdSide: Alignment {
        guard let lumi else { return .top }
        return lumi < 0.5 ? .topTrailing : .topLeading
    }
}
