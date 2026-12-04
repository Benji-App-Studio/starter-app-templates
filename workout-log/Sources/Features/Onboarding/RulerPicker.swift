import SwiftUI

/// A snapping ruler of ticks, horizontal (weight) or vertical (height). Every `majorEvery`th tick
/// is long; the centre line is accent; ticks inside `highlight` turn accent too (the change to a
/// target weight). `index` is the tick under the centre line.
struct RulerPicker: View {
    let axis: Axis
    let count: Int
    var majorEvery = 10
    @Binding var index: Int
    var highlight: ClosedRange<Int>?
    @State private var scrolled: Int?

    var body: some View {
        GeometryReader { proxy in
            let length = axis == .horizontal ? proxy.size.width : proxy.size.height
            ScrollView(axis == .horizontal ? .horizontal : .vertical) {
                ticks
                    .scrollTargetLayout()
            }
            .scrollPosition(id: $scrolled, anchor: .center)
            .scrollTargetBehavior(.viewAligned)
            .scrollIndicators(.hidden)
            .contentMargins(axis == .horizontal ? .horizontal : .vertical,
                            max(length / 2 - Theme.Size.rulerGap / 2, 0), for: .scrollContent)
            .overlay(alignment: axis == .horizontal ? .bottom : .trailing) {
                Capsule()
                    .fill(Theme.accent)
                    .frame(width: axis == .horizontal ? Theme.Size.rulerWidth : Theme.Size.rulerSelected,
                           height: axis == .horizontal ? Theme.Size.rulerSelected : Theme.Size.rulerWidth)
                    .allowsHitTesting(false)
            }
        }
        .frame(height: axis == .horizontal ? Theme.Size.rulerSelected : nil)
        .onAppear { scrolled = index }
        .onChange(of: scrolled) { _, new in
            if let new, new != index { index = new }
        }
        .sensoryFeedback(trigger: index) { old, new in new > old ? .increase : .decrease }
        .accessibilityElement()
        .accessibilityAdjustableAction { direction in
            scrolled = direction == .increment ? min(index + 1, count - 1) : max(index - 1, 0)
        }
    }

    @ViewBuilder private var ticks: some View {
        if axis == .horizontal {
            HStack(alignment: .bottom, spacing: 0) {
                ForEach(0..<count, id: \.self) { tick in
                    mark(tick)
                        .frame(width: Theme.Size.rulerGap, alignment: .center)
                }
            }
        } else {
            VStack(alignment: .trailing, spacing: 0) {
                ForEach(0..<count, id: \.self) { tick in
                    mark(tick)
                        .frame(height: Theme.Size.rulerGap, alignment: .center)
                }
            }
        }
    }

    private func mark(_ tick: Int) -> some View {
        let long = tick % majorEvery == 0 ? Theme.Size.rulerMajor : Theme.Size.rulerTick
        let lit = highlight?.contains(tick) ?? false
        return Capsule()
            .fill(lit ? Theme.accent : Theme.blockQuiet)
            .frame(width: axis == .horizontal ? Theme.Size.rulerWidth : long,
                   height: axis == .horizontal ? long : Theme.Size.rulerWidth)
    }
}
