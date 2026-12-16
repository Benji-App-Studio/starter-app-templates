import SwiftUI

/// The rose-edged capsule with an ink label: EDIT BUDGET, TRANSFER BALANCE, DELETE. Filled, it is
/// the small solid rose pill: ADD CATEGORY.
struct OutlineButtonStyle: ButtonStyle {
    var filled = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Theme.Typeface.pillLabel)
            .tracking(Theme.trackingWide)
            .textCase(.uppercase)
            .foregroundStyle(filled ? Theme.onAccent : Theme.ink)
            .padding(.horizontal, Theme.Spacing.lg)
            .frame(minHeight: Theme.Size.hit)
            .background(filled ? Theme.accent : .clear, in: .capsule)
            .overlay { Capsule().strokeBorder(Theme.accent, lineWidth: Theme.Stroke.selected) }
            .contentShape(.capsule)
            .opacity(configuration.isPressed ? 0.7 : 1)
            .animation(Motion.quick, value: configuration.isPressed)
    }
}

extension ButtonStyle where Self == OutlineButtonStyle {
    static var outline: OutlineButtonStyle { OutlineButtonStyle() }
    static var outlineFilled: OutlineButtonStyle { OutlineButtonStyle(filled: true) }
}
