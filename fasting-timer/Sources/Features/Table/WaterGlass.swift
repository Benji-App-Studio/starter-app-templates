import SwiftUI

/// The glass beside the button. A tap drinks one glass; a long press takes it back or changes the day.
struct WaterGlass: View {
    let milliliters: Int
    let goal: Int
    let metric: Bool
    let onDrink: () -> Void
    let onTakeBack: () -> Void
    let onOpen: () -> Void

    private var level: Double { min(1, Double(milliliters) / Double(max(goal, 1))) }

    var body: some View {
        Menu {
            Button("Take one glass back", systemImage: "minus", action: onTakeBack).disabled(milliliters == 0)
            Button("Change the amount", systemImage: "slider.horizontal.3", action: onOpen)
        } label: {
            HStack(spacing: 9) {
                GlassShape(level: level).frame(width: 22, height: 30)
                Text(Units.water(milliliters, metric: metric))
                    .font(Theme.Typeface.mark)
                    .monospacedDigit()
                    .contentTransition(.numericText(value: Double(milliliters)))
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)
                    .fixedSize()
            }
            .frame(minHeight: Theme.Size.button)
            .padding(.horizontal, Theme.Spacing.md)
            .background(Theme.card, in: .capsule)
            .contentShape(.capsule)
        } primaryAction: {
            onDrink()
        }
        .buttonStyle(SinkStyle())
        .animation(Motion.amount, value: milliliters)
        .sensoryFeedback(.impact(weight: .light), trigger: milliliters)
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        .accessibilityLabel("Water today: \(Units.water(milliliters, metric: metric)) of \(Units.water(goal, metric: metric))")
        .accessibilityHint("Adds one glass")
        .accessibilityAction(named: "Change the water of today", onOpen)
    }
}

/// A small glass with water in it.
struct GlassShape: View, Animatable {
    var level: Double
    nonisolated var animatableData: Double {
        get { level }
        set { level = newValue }
    }

    var body: some View {
        Canvas { context, size in
            func outline(_ inset: CGFloat) -> Path {
                var path = Path()
                path.move(to: CGPoint(x: inset, y: inset))
                path.addLine(to: CGPoint(x: size.width * 0.13 + inset, y: size.height - 4 - inset))
                path.addQuadCurve(to: CGPoint(x: size.width * 0.87 - inset, y: size.height - 4 - inset), control: CGPoint(x: size.width / 2, y: size.height + 2 - inset))
                path.addLine(to: CGPoint(x: size.width - inset, y: inset))
                return path
            }
            var water = context
            water.clip(to: outline(1))
            let top = size.height - 3 - (size.height - 8) * level
            water.fill(Path(CGRect(x: 0, y: top, width: size.width, height: size.height)), with: .color(Theme.water))
            water.fill(Path(ellipseIn: CGRect(x: 2, y: top - 2, width: size.width - 4, height: 4)), with: .color(.white.opacity(level > 0.02 ? 0.5 : 0)))
            context.stroke(outline(1), with: .color(Theme.secondary), style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
        }
        .accessibilityHidden(true)
    }
}
