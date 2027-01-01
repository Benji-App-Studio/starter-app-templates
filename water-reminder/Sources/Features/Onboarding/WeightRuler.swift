import SwiftUI

/// A ruler that is pulled under a fixed mark.
struct WeightRuler: View {
    @Binding var value: Int
    let range: ClosedRange<Int>
    let unit: String
    @State private var place: Int?

    private let gap: CGFloat = 11

    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(value.formatted())
                    .font(Theme.Typeface.amount)
                    .contentTransition(.numericText(value: Double(value)))
                Text(unit).font(Theme.Typeface.title)
            }
            .foregroundStyle(Theme.ink)
            .animation(Motion.quick, value: value)
            GeometryReader { box in
                ScrollView(.horizontal) {
                    LazyHStack(alignment: .top, spacing: 0) {
                        ForEach(range, id: \.self) { mark in tick(mark) }
                    }
                    .scrollTargetLayout()
                }
                .scrollIndicators(.hidden)
                .scrollTargetBehavior(.viewAligned)
                .contentMargins(.horizontal, (box.size.width - gap) / 2, for: .scrollContent)
                .scrollPosition(id: $place, anchor: .center)
                .mask(LinearGradient(stops: [.init(color: .clear, location: 0), .init(color: .black, location: 0.2),
                                             .init(color: .black, location: 0.8), .init(color: .clear, location: 1)],
                                     startPoint: .leading, endPoint: .trailing))
                .overlay(alignment: .top) {
                    Capsule().fill(Theme.ring).frame(width: 4, height: 50)
                }
            }
            .frame(height: 78)
        }
        .padding(.vertical, Theme.Spacing.lg)
        .frame(maxWidth: .infinity)
        .background(Theme.card, in: .rect(cornerRadius: Theme.Radius.card))
        .onAppear { place = value }
        .onChange(of: place) { if let place { value = place } }
        .accessibilityElement()
        .accessibilityLabel("Weight")
        .accessibilityValue("\(value) \(unit)")
        .accessibilityAdjustableAction { direction in
            let next = value + (direction == .increment ? 1 : -1)
            if range.contains(next) { place = next }
        }
    }

    private func tick(_ mark: Int) -> some View {
        VStack(spacing: 6) {
            Capsule()
                .fill(mark % 5 == 0 ? Theme.ink : Theme.secondary.opacity(0.5))
                .frame(width: 2, height: mark % 10 == 0 ? 40 : mark % 5 == 0 ? 30 : 20)
                .frame(height: 50, alignment: .top)
            if mark % 10 == 0 {
                Text(mark.formatted()).font(Theme.Typeface.mark).foregroundStyle(Theme.secondary).fixedSize()
            }
        }
        .frame(width: gap)
    }
}
