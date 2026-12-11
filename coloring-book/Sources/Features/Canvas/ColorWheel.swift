import SwiftUI

/// A hue ring around a disc of saturation and brightness. Drag the ring for the hue, the disc for
/// how strong and how dark.
struct ColorWheel: View {
    @Binding var paint: Paint

    @State private var hue: Double = 0
    @State private var saturation: Double = 1
    @State private var brightness: Double = 1

    private let size: CGFloat = 232
    private let ring: CGFloat = 26
    private let knob: CGFloat = 26
    /// Half the side of the square inside the disc that spans the full range, as a share of the disc.
    private let span = 0.3536

    private var discSize: CGFloat { size - ring * 2 - 12 }

    var body: some View {
        ZStack {
            Circle()
                .strokeBorder(
                    AngularGradient(colors: (0...12).map { Paint(hue: Double($0) / 12, saturation: 1, brightness: 1).color }, center: .center),
                    lineWidth: ring
                )
                .frame(width: size, height: size)
                .contentShape(Circle().stroke(lineWidth: ring * 2))
                .gesture(DragGesture(minimumDistance: 0).onChanged { value in
                    let dx = value.location.x - size / 2
                    let dy = value.location.y - size / 2
                    var turn = atan2(dy, dx) / (2 * .pi)
                    if turn < 0 { turn += 1 }
                    hue = turn
                    commit()
                })
            marker(Paint(hue: hue, saturation: 1, brightness: 1))
                .offset(x: cos(hue * 2 * .pi) * (size - ring) / 2, y: sin(hue * 2 * .pi) * (size - ring) / 2)
                .allowsHitTesting(false)

            Circle()
                .fill(Paint(hue: hue, saturation: 1, brightness: 1).color)
                .overlay {
                    LinearGradient(colors: [.white, .white.opacity(0)], startPoint: UnitPoint(x: 0.5 - span, y: 0.5), endPoint: UnitPoint(x: 0.5 + span, y: 0.5))
                }
                .overlay {
                    LinearGradient(colors: [.black.opacity(0), .black], startPoint: UnitPoint(x: 0.5, y: 0.5 - span), endPoint: UnitPoint(x: 0.5, y: 0.5 + span))
                }
                .clipShape(.circle)
                .frame(width: discSize, height: discSize)
                .contentShape(.circle)
                .gesture(DragGesture(minimumDistance: 0).onChanged { value in
                    let half = discSize * span
                    saturation = min(max((value.location.x - discSize / 2) / (half * 2) + 0.5, 0), 1)
                    brightness = 1 - min(max((value.location.y - discSize / 2) / (half * 2) + 0.5, 0), 1)
                    commit()
                })
            marker(paint)
                .offset(x: (saturation - 0.5) * discSize * span * 2, y: (0.5 - brightness) * discSize * span * 2)
                .allowsHitTesting(false)
        }
        .frame(width: size, height: size)
        .onChange(of: paint, initial: true) { _, new in
            // Follow a color set from outside (a swatch, the hex field) without fighting a drag.
            guard new != Paint(hue: hue, saturation: saturation, brightness: brightness) else { return }
            let parts = new.hsb
            if parts.saturation > 0.01, parts.brightness > 0.01 { hue = parts.hue }
            saturation = parts.saturation
            brightness = parts.brightness
        }
        .accessibilityElement()
        .accessibilityLabel("Color wheel")
        .accessibilityValue(paint.hexString)
    }

    private func marker(_ paint: Paint) -> some View {
        Circle()
            .fill(paint.color)
            .frame(width: knob, height: knob)
            .overlay { Circle().strokeBorder(.white, lineWidth: 3) }
            .shadow(color: .black.opacity(0.25), radius: 2, y: 1)
    }

    private func commit() {
        paint = Paint(hue: hue, saturation: saturation, brightness: brightness)
    }
}
