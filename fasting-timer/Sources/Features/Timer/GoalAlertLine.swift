import SwiftUI

/// Under the hold button: a one-tap way to get the goal alert (the first time it opens the
/// notification pre-prompt), or a quiet note that it is on and iOS will deliver it.
struct GoalAlertLine: View {
    let isOn: Bool
    let onTurnOn: () -> Void

    var body: some View {
        ZStack {
            if isOn {
                Label("You will get an alert at the goal", systemImage: "bell.fill")
                    .foregroundStyle(Theme.muted)
                    .transition(.opacity)
            } else {
                Button(action: onTurnOn) {
                    Label("Alert me when it ends", systemImage: "bell")
                        .foregroundStyle(Theme.accent)
                        .frame(maxWidth: .infinity)
                        .frame(height: Theme.Size.linksRow)
                        .contentShape(.rect)
                }
                .buttonStyle(PressStyle())
                .transition(.opacity)
            }
        }
        .font(Theme.Typeface.callout)
        .lineLimit(1)
        .minimumScaleFactor(0.8)
        .frame(maxWidth: .infinity)
        .frame(height: Theme.Size.linksRow)
        .animation(Motion.step, value: isOn)
    }
}
