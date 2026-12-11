import SwiftUI

/// "Free trial enabled": on picks the plan with a trial, off picks the one without.
struct TrialToggle: View {
    let days: Int
    let isOn: Bool
    let onChange: (Bool) -> Void
    @State private var value = false

    var body: some View {
        Toggle(isOn: $value) {
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(isOn ? "Free trial enabled" : "Enable free trial")
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                    .contentTransition(.opacity)
                Text("\(days) days free. Cancel any time before it ends and pay nothing.")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
            }
        }
        .padding(Theme.Spacing.md)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
        .overlay {
            RoundedRectangle(cornerRadius: Theme.Radius.control).strokeBorder(Theme.hairline)
        }
        .onAppear { value = isOn }
        .onChange(of: isOn) { _, new in value = new }
        .onChange(of: value) { _, new in if new != isOn { onChange(new) } }
    }
}
