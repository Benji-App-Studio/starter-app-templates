import SwiftUI

/// The one big button at the bottom of a screen. Fill defaults to the live tint.
struct PrimaryButton: View {
    let title: String
    var fill: Color?
    var isWorking = false
    let action: () -> Void

    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        Button(action: action) {
            ZStack {
                Text(title)
                    .font(Theme.Typeface.headline)
                    .opacity(isWorking ? 0 : 1)
                if isWorking {
                    ProgressView().tint(Theme.onAccent)
                }
            }
            .foregroundStyle(Theme.onAccent)
            .frame(maxWidth: .infinity, minHeight: Theme.Size.primaryButton)
            .background(background, in: .rect(cornerRadius: Theme.Radius.control))
            .opacity(isEnabled ? 1 : 0.45)
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle(scale: 0.98))
        .animation(Motion.quick, value: isEnabled)
    }

    private var background: AnyShapeStyle {
        if let fill { AnyShapeStyle(fill) } else { AnyShapeStyle(.tint) }
    }
}
