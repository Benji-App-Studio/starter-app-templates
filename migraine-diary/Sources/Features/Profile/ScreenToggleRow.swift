import SwiftUI

/// One switch in Recording screens, kept in step with `AppModel.hiddenSteps`.
struct ScreenToggleRow: View {
    let step: LogStep
    @Environment(AppModel.self) private var model
    @State private var isOn = true

    var body: some View {
        Toggle(isOn: $isOn) {
            Label(step.title, systemImage: step.symbol)
        }
        .disabled(!step.canHide)
        .onAppear { isOn = !model.hiddenSteps.contains(step) }
        .onChange(of: isOn) { _, on in
            if on { model.hiddenSteps.remove(step) } else { model.hiddenSteps.insert(step) }
        }
    }
}
