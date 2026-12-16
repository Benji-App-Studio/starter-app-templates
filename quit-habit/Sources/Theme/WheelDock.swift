import SwiftUI

/// A native wheel docked at the bottom where the keyboard would be, with a toolbar row above it
/// ("Previous year … Now", "… Finish"). Used for dates and the currency.
struct WheelDock<Wheel: View>: View {
    var leadingTitle: String?
    var onLeading: () -> Void = {}
    var trailingTitle: String?
    var onTrailing: () -> Void = {}
    @ViewBuilder let wheel: Wheel

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                if let leadingTitle {
                    dockButton(leadingTitle, action: onLeading)
                }
                Spacer()
                if let trailingTitle {
                    dockButton(trailingTitle, action: onTrailing)
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .frame(minHeight: Theme.Size.tapTarget)
            Divider()
            wheel
                .frame(maxWidth: .infinity)
        }
        .background(Theme.dock.ignoresSafeArea(edges: .bottom))
    }

    private func dockButton(_ title: String, action: @escaping () -> Void) -> some View {
        Button(title, action: action)
            .font(Theme.Typeface.labelStrong)
            .foregroundStyle(Theme.accentInk)
            .frame(minHeight: Theme.Size.tapTarget)
            .contentShape(.rect)
            .buttonStyle(PressStyle())
    }
}
