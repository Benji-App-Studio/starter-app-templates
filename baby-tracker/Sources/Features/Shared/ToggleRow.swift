import SwiftUI

struct ToggleRow: View {
    let label: String
    @Binding var isOn: Bool

    var body: some View {
        FormRow(label: label) {
            Toggle(label, isOn: $isOn)
                .labelsHidden()
                .tint(Theme.accent)
        }
        .sensoryFeedback(.selection, trigger: isOn)
    }
}
