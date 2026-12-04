import SwiftData
import SwiftUI

/// After "I smoked" restarted the counter: Undo for a few seconds puts the old quit date back.
struct UndoBar: View {
    @Environment(AppModel.self) private var model
    @Environment(Router.self) private var router
    @Environment(\.modelContext) private var context
    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOver
    let undo: SlipUndo

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Text("Counter restarted. Every attempt teaches you something.")
                .font(Theme.Typeface.label)
                .foregroundStyle(Theme.onAccent)
                .frame(maxWidth: .infinity, alignment: .leading)
            Button("Undo", action: revert)
                .font(Theme.Typeface.labelStrong)
                .foregroundStyle(Theme.onAccent)
                .frame(minWidth: Theme.Size.tapTarget, minHeight: Theme.Size.tapTarget)
                .buttonStyle(PressStyle())
        }
        .padding(.horizontal, Theme.Spacing.md)
        .padding(.vertical, Theme.Spacing.xs)
        .background(Theme.accent, in: .rect(cornerRadius: Theme.Radius.control))
        .task(id: undo.id) {
            try? await Task.sleep(for: voiceOver ? Motion.undoWindowAssistive : Motion.undoWindow)
            if router.pendingUndo == undo { router.pendingUndo = nil }
        }
    }

    private func revert() {
        model.profile.quitDate = undo.previousQuitDate
        let date = undo.slipDate
        try? context.delete(model: Slip.self, where: #Predicate { $0.date == date })
        try? context.save()
        router.pendingUndo = nil
    }
}
