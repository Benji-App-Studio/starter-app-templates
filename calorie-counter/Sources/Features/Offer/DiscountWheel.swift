import SwiftUI

/// Eight slices in a plum rim with white studs, a white hub, and labels set along each radius.
struct DiscountWheel: View {
    let rotation: Double

    var body: some View {
        GeometryReader { proxy in
            let size = min(proxy.size.width, proxy.size.height)
            ZStack {
                Circle().fill(Theme.button)
                ZStack {
                    ForEach(WheelSegment.all) { segment in
                        let angle = Double(segment.id) * 45
                        Wedge(center: angle, width: 45)
                            .fill(fill(segment))
                            .overlay(Wedge(center: angle, width: 45).stroke(.white, lineWidth: 2))
                        label(segment)
                            .offset(y: -size * 0.3)
                            .rotationEffect(.degrees(angle))
                    }
                }
                .padding(size * 0.06)
                .rotationEffect(.degrees(rotation))
                ForEach(0..<8, id: \.self) { index in
                    Circle().fill(.white).frame(width: size * 0.03)
                        .offset(y: -size * 0.47)
                        .rotationEffect(.degrees(Double(index) * 45 + 22.5 + rotation))
                }
                Circle().fill(.white).frame(width: size * 0.16)
                Circle().strokeBorder(Theme.button, lineWidth: size * 0.025).frame(width: size * 0.16)
            }
            .frame(width: size, height: size)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .aspectRatio(1, contentMode: .fit)
        .accessibilityHidden(true)
    }

    private func fill(_ segment: WheelSegment) -> Color {
        if segment.label == nil { return Theme.accent }
        return segment.label == "5%" ? Theme.peach : Theme.peachDeep
    }

    @ViewBuilder private func label(_ segment: WheelSegment) -> some View {
        if let text = segment.label {
            Text(text)
                .font(.system(.title3, design: .rounded).weight(.heavy))
                .foregroundStyle(Theme.button)
        } else {
            Image(systemName: "gift.fill")
                .font(.title2)
                .foregroundStyle(.white)
        }
    }
}
