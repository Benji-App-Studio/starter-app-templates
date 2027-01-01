import SwiftUI

/// An amount whose digits roll to the new value, at the same moment as the note leaves the envelope.
struct RollingMoney: View {
    let value: Double
    var signed = false

    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var shown: Double?

    var body: some View {
        Text(model.money(shown ?? value, signed: signed))
            .contentTransition(reduceMotion ? .opacity : .numericText(value: shown ?? value))
            .onAppear { shown = value }
            .onChange(of: value) { _, new in
                guard model.flight != nil else {
                    withAnimation(Motion.unlessReduced(Motion.step, reduceMotion)) { shown = new }
                    return
                }
                Task {
                    try? await Task.sleep(for: Motion.editorCloses)
                    withAnimation(Motion.unlessReduced(Motion.step, reduceMotion)) { shown = value }
                }
            }
    }
}
