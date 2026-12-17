import SwiftUI

/// "Not sure yet?": on picks the plan with a trial, off picks the one without. Sits right above
/// the button, as one grouped row.
struct TrialToggle: View {
    let days: Int
    let isOn: Bool
    let onChange: (Bool) -> Void
    @State private var value = false

    var body: some View {
        GroupedRows {
            Toggle(isOn: $value) {
                Text(isOn ? "\(days)-day free trial on" : "Not sure yet? Try it free")
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                    .contentTransition(.opacity)
            }
        }
        .onAppear { value = isOn }
        .onChange(of: isOn) { _, new in value = new }
        .onChange(of: value) { _, new in if new != isOn { onChange(new) } }
    }
}
