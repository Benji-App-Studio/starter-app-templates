import SwiftUI

/// A snapping wheel of numbers. The centred row sits on an accent pill (drawn here, or once
/// behind several columns with `showsPill: false`); rows above and below fade out.
struct WheelPicker: View {
    let values: [Int]
    @Binding var selection: Int
    var showsPill = true
    var label: (Int) -> String = { String($0) }
    @State private var scrolled: Int?

    private var row: CGFloat { Theme.Size.wheelRow }

    var body: some View {
        ScrollView(.vertical) {
            LazyVStack(spacing: 0) {
                ForEach(values, id: \.self) { value in
                    let isOn = value == selection
                    Text(label(value))
                        .font(isOn ? Theme.Typeface.numeralMedium : Theme.Typeface.numeralSmall)
                        .foregroundStyle(isOn ? Theme.onAccent : Theme.muted)
                        .lineLimit(1)
                        .minimumScaleFactor(Theme.Fit.label)
                        .frame(maxWidth: .infinity)
                        .frame(height: row)
                        .contentShape(.rect)
                        .onTapGesture { withAnimation(Motion.step) { scrolled = value } }
                        .id(value)
                }
            }
            .scrollTargetLayout()
        }
        .scrollPosition(id: $scrolled, anchor: .center)
        .scrollTargetBehavior(.viewAligned)
        .scrollIndicators(.hidden)
        .contentMargins(.vertical, row * (Theme.Size.wheelRows - 1) / 2, for: .scrollContent)
        .frame(height: row * Theme.Size.wheelRows)
        .background {
            if showsPill {
                Capsule().fill(Theme.accent).frame(height: row)
            }
        }
        .mask {
            LinearGradient(stops: [.init(color: .clear, location: 0), .init(color: .black, location: 0.3),
                                   .init(color: .black, location: 0.7), .init(color: .clear, location: 1)],
                           startPoint: .top, endPoint: .bottom)
        }
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .onAppear { scrolled = selection }
        .onChange(of: scrolled) { _, new in
            if let new, new != selection { selection = new }
        }
        .sensoryFeedback(trigger: selection) { old, new in new > old ? .increase : .decrease }
        .accessibilityElement()
        .accessibilityValue(label(selection))
        .accessibilityAdjustableAction { direction in
            guard let index = values.firstIndex(of: selection) else { return }
            let next = direction == .increment ? min(index + 1, values.count - 1) : max(index - 1, 0)
            scrolled = values[next]
        }
    }
}
