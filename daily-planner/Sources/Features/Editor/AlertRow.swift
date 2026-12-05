import SwiftUI

/// One alert line: on, with an X to remove; or off and struck through, with + to bring it back.
struct AlertRow: View {
    let alert: TaskAlert
    let isOn: Bool
    let action: () -> Void

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Image(systemName: "bell.fill")
                .foregroundStyle(isOn ? AnyShapeStyle(.tint) : AnyShapeStyle(Theme.muted))
            Text(alert.title)
                .font(Theme.Typeface.body)
                .foregroundStyle(isOn ? Theme.ink : Theme.muted)
                .strikethrough(!isOn, color: Theme.muted)
            Spacer()
            Button(action: action) {
                Image(systemName: isOn ? "xmark" : "plus")
                    .font(.footnote.weight(.bold))
                    .foregroundStyle(Theme.secondary)
                    .frame(width: Theme.Size.target, height: Theme.Size.target)
                    .contentShape(.rect)
                    .contentTransition(.symbolEffect(.replace))
            }
            .buttonStyle(PressStyle())
            .accessibilityLabel(isOn ? "Remove \(alert.title)" : "Add \(alert.title)")
        }
        .padding(.leading, Theme.Spacing.sm)
        .animation(Motion.quick, value: isOn)
    }
}
