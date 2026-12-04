import SwiftUI

/// The one-time tip under the routine: why routines help, and a close button.
struct RoutineTip: View {
    let close: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: Theme.Spacing.sm) {
            Image("pip-wave")
                .resizable()
                .scaledToFit()
                .frame(width: 64)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text("Routines Help You Grow")
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                Text("Your routine plan helps you reconnect with yourself daily. Tap a task to start it.")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
            Button(action: close) {
                Image(systemName: "xmark")
                    .font(.system(.footnote, weight: .bold))
                    .foregroundStyle(Theme.secondary)
                    .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
            }
            .accessibilityLabel("Close tip")
        }
        .card(padding: Theme.Spacing.sm, fill: Theme.Tint.sun)
    }
}
