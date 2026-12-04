import SwiftUI

/// The wheel's face: alternating slices with their labels, the first slice starting at 12 o'clock.
struct OfferWheel: View {
    let slices: [String]
    let highlighted: Int?

    var body: some View {
        GeometryReader { proxy in
            let size = min(proxy.size.width, proxy.size.height)
            let radius = size / 2
            let angle = 360 / Double(slices.count)
            ZStack {
                ForEach(slices.indices, id: \.self) { index in
                    WheelSlice(start: .degrees(Double(index) * angle - 90), end: .degrees(Double(index + 1) * angle - 90))
                        .fill(fill(index))
                    let mid = (Double(index) + 0.5) * angle - 90
                    Text(slices[index])
                        .font(Theme.Typeface.title2)
                        .foregroundStyle(index == highlighted ? Theme.onApricot : Theme.ink)
                        .rotationEffect(.degrees(mid + 90))
                        .position(x: radius + cos(mid * .pi / 180) * radius * 0.66,
                                  y: radius + sin(mid * .pi / 180) * radius * 0.66)
                }
                Circle().stroke(Theme.surface, lineWidth: 6)
                Circle().fill(Theme.surface).frame(width: size * 0.18)
                Image(systemName: "gift.fill").foregroundStyle(Theme.apricot)
            }
            .frame(width: size, height: size)
        }
    }

    private func fill(_ index: Int) -> Color {
        if index == highlighted { return Theme.apricot }
        return index.isMultiple(of: 2) ? Theme.accentSoft : Theme.apricotSoft
    }
}
