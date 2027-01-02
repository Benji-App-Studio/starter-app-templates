import SwiftUI

/// A ruler that runs under a mark: pull it left or right. For height and weight, in the units of the person.
struct MeasureDial: View {
    enum Kind { case height, weight }

    let kind: Kind
    let metric: Bool
    /// Centimetres or kilograms.
    @Binding var value: Double
    @State private var grip: Double?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let gap: CGFloat = 11
    /// The size of one line, in the unit on screen.
    private var step: Double { kind == .weight ? (metric ? 0.1 : 0.2) : (metric ? 1 : 1) }
    private var limits: ClosedRange<Double> { kind == .weight ? 30...250 : 120...220 }
    private var factor: Double { metric ? 1 : kind == .weight ? BodyMath.poundsPerKilogram : 1 / BodyMath.centimetersPerInch }
    private var text: String { kind == .weight ? Units.weight(value, metric: metric) : Units.height(value, metric: metric) }

    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
            Text(text).font(Theme.Typeface.display).foregroundStyle(Theme.ink).lineLimit(1).minimumScaleFactor(0.6)
            RulerLines(place: value * factor / step, gap: gap, major: kind == .weight ? (metric ? 10 : 5) : (metric ? 10 : 12), step: step, kind: kind, metric: metric)
                .frame(height: 62)
                .overlay(alignment: .top) { Capsule().fill(Theme.accent).frame(width: 4, height: 40) }
                .mask(LinearGradient(stops: [.init(color: .clear, location: 0), .init(color: .black, location: 0.18), .init(color: .black, location: 0.82), .init(color: .clear, location: 1)], startPoint: .leading, endPoint: .trailing))
        }
        .contentShape(.rect)
        .gesture(SidewaysPan { moved in
            if grip == nil { grip = value }
            set((grip ?? value) - moved / gap * step / factor)
        } onEnd: { speed in
            grip = nil
            withAnimation(reduceMotion ? nil : .smooth(duration: 0.55)) { set(value - speed * 0.16 / gap * step / factor) }
        })
        .sensoryFeedback(.selection, trigger: Int((value * factor / (step * (kind == .weight ? 5 : 1))).rounded()))
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(kind == .weight ? "Weight" : "Height")
        .accessibilityValue(text)
        .accessibilityAdjustableAction { direction in
            let jump = (kind == .weight ? 0.5 : 1) / factor
            set(value + (direction == .increment ? jump : -jump))
        }
    }

    private func set(_ new: Double) {
        let shown = (min(limits.upperBound, max(limits.lowerBound, new)) * factor / step).rounded() * step
        value = shown / factor
    }
}

private struct RulerLines: View, Animatable {
    var place: Double
    let gap: CGFloat
    let major: Int
    let step: Double
    let kind: MeasureDial.Kind
    let metric: Bool

    nonisolated var animatableData: Double {
        get { place }
        set { place = newValue }
    }

    var body: some View {
        Canvas { context, size in
            let half = Int(size.width / 2 / gap) + 2, center = Int(place.rounded())
            for index in (center - half)...(center + half) where index >= 0 {
                let x = size.width / 2 + CGFloat(Double(index) - place) * gap
                let isMajor = index % major == 0
                let line = CGRect(x: x - 1, y: 0, width: 2, height: isMajor ? 32 : 18)
                context.fill(Path(roundedRect: line, cornerRadius: 1), with: .color(isMajor ? Theme.ink.opacity(0.8) : Theme.secondary.opacity(0.5)))
                guard isMajor else { continue }
                let number = Double(index) * step
                let name = kind == .height && !metric ? "\(index / 12)′" : "\(Int(number.rounded()))"
                context.draw(Text(name).font(Theme.Typeface.mark).foregroundStyle(Theme.secondary), at: CGPoint(x: x, y: 48))
            }
        }
        .accessibilityHidden(true)
    }
}
