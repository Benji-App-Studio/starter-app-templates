import SwiftUI

/// The finger on the scene. The flame bends away from it, a push across the flame blows it out, and on the wax it
/// reads the hours: the time there, and how long the candle has burned by then.
struct CandleTouch: View {
    let layout: TableLayout
    let label: String
    let onPush: () -> Void
    @Environment(Candle.self) private var candle
    @State private var reading: (y: CGFloat, hour: Int)?
    @State private var isPushed = false

    var body: some View {
        let frame = CandleFrame(candle, at: .now)
        let place = CandlePlace(frame, layout)
        ZStack(alignment: .topLeading) {
            Color.clear
                .contentShape(.rect)
                .gesture(DragGesture(minimumDistance: 0, coordinateSpace: .local).onChanged { move($0) }.onEnded { _ in end() })
            if let reading {
                label(reading.hour, frame)
                    .position(x: min(layout.size.width - 96, place.x + place.width / 2 + 92), y: reading.y)
                    .allowsHitTesting(false)
                    .transition(.scale(scale: 0.8, anchor: .leading).combined(with: .opacity))
            }
        }
        .animation(Motion.press, value: reading?.hour)
        .sensoryFeedback(.selection, trigger: reading?.hour)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(label)
    }

    private func label(_ hour: Int, _ frame: CandleFrame) -> some View {
        let time = frame.end.addingTimeInterval(Double(-hour) * 3600)
        let burned = Int(frame.hours.rounded()) - hour
        return VStack(alignment: .leading, spacing: 1) {
            Text(FastFormat.time(time)).font(Theme.Typeface.heading)
            Text(burned == 0 ? "lit" : burned == 1 ? "1 hour" : "\(burned) hours").font(Theme.Typeface.small).foregroundStyle(Theme.secondary)
        }
        .foregroundStyle(Theme.ink)
        .padding(.horizontal, Theme.Spacing.md)
        .padding(.vertical, Theme.Spacing.xs)
        .background(Theme.card, in: .rect(cornerRadius: Theme.Radius.tile))
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        .fixedSize()
    }

    private func move(_ value: DragGesture.Value) {
        guard !candle.isBusy else { return }
        candle.finger = value.location
        let frame = CandleFrame(candle, at: .now)
        let place = CandlePlace(frame, layout)
        let isOnWax = abs(value.startLocation.x - place.x) < 62 && value.startLocation.y > place.top - 4 && value.startLocation.y < place.base + 20
        if isOnWax || reading != nil {
            let hours = frame.hours.rounded()
            let hour = Int(((place.base - value.location.y) / place.hour).rounded())
            let clamped = min(max(0, hour), Int(hours))
            reading = (place.base - CGFloat(clamped) * place.hour, clamped)
        } else if candle.isBurning, !isPushed {
            // A quick stroke through the flame.
            let isAtFlame = abs(value.location.y - (place.wick.y - 26)) < 48 && abs(value.location.x - place.wick.x) < 46
            if isAtFlame, abs(value.velocity.width) > 620 {
                candle.finger = nil
                isPushed = true
                onPush()
            }
        }
    }

    private func end() {
        candle.finger = nil
        reading = nil
        isPushed = false
    }
}
