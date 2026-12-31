import SwiftUI

/// The amount as milk in a bottle: drag up or down on it, or use the buttons beside it. More than a full
/// bottle can be typed in the row below.
struct BottleDial: View {
    @Binding var millilitres: Double?
    let milk: MilkKind?
    @Environment(AppModel.self) private var model
    @State private var dragStart: Double?

    private var unit: VolumeUnit { model.units.volume }
    /// One step of a drag or a tap: 5 mL, or half an ounce.
    private var step: Double { unit == .ml ? 5 : unit.millilitres(from: 0.5) }

    var body: some View {
        HStack(spacing: Theme.Spacing.xl) {
            MilkBottle(level: min((millilitres ?? 0) / MilkBottle.full, 1), color: milk == .formula ? Theme.Milk.formula : Theme.Milk.breast)
                .frame(height: Theme.Size.bottle)
                .contentShape(.rect)
                .gesture(
                    DragGesture(minimumDistance: 2)
                        .onChanged { drag in
                            let start = dragStart ?? millilitres ?? 0
                            dragStart = start
                            // The milk follows the finger: the body of the bottle is most of its height.
                            set(start - drag.translation.height / (Theme.Size.bottle * MilkBottle.bodyShare) * MilkBottle.full)
                        }
                        .onEnded { _ in dragStart = nil }
                )
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                Text(millilitres.map(unit.format) ?? unit.format(0))
                    .font(Theme.Typeface.timer)
                    .foregroundStyle(millilitres == nil ? Theme.muted : Theme.ink)
                    .contentTransition(.numericText(value: millilitres ?? 0))
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                HStack(spacing: Theme.Spacing.sm) {
                    stepButton("minus", "Less", by: -step).disabled((millilitres ?? 0) <= 0)
                    stepButton("plus", "More", by: step)
                }
                Text("Drag on the bottle to fill it")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .animation(Motion.quick, value: millilitres)
        .sensoryFeedback(.selection, trigger: millilitres)
        .dynamicTypeSize(...Theme.Typeface.limit)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Amount")
        .accessibilityValue(millilitres.map(unit.format) ?? "Empty")
        .accessibilityAdjustableAction { set((millilitres ?? 0) + ($0 == .increment ? step : -step)) }
    }

    private func stepButton(_ symbol: String, _ label: String, by change: Double) -> some View {
        Button { set((millilitres ?? 0) + change) } label: {
            Label(label, systemImage: symbol)
                .labelStyle(.iconOnly)
                .font(.title3.weight(.medium))
                .foregroundStyle(Theme.ink)
                .frame(width: 52, height: Theme.Size.minTap)
                .background(Theme.raised, in: .capsule)
                .contentShape(.capsule)
        }
        .buttonRepeatBehavior(.enabled)
        .buttonStyle(PressStyle())
    }

    /// Rounded to whole steps; nothing left means no amount.
    private func set(_ value: Double) {
        let rounded = (value / step).rounded() * step
        let new = rounded > 0 ? rounded : nil
        if new != millilitres { millilitres = new }
    }
}
