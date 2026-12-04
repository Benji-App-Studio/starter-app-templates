import SwiftUI

/// A Yes / No question. Either answer is saved and moves on.
struct StatementStep: View {
    let id: String
    let title: String
    let statement: String?
    let onNext: () -> Void

    @Environment(AppModel.self) private var model

    var body: some View {
        StepScaffold(title: title, centered: true) {
            VStack(spacing: Theme.Spacing.lg) {
                Mascot(pose: .think, size: Theme.Size.stepArt)
                if let statement {
                    Text("“\(statement)”")
                        .font(Theme.Typeface.title2)
                        .foregroundStyle(Theme.ink)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity)
                        .card(padding: Theme.Spacing.lg)
                }
            }
        } footer: {
            HStack(spacing: Theme.Spacing.sm) {
                PrimaryButton(title: "No", fill: Theme.surface, ink: Theme.ink) { answer("no") }
                PrimaryButton(title: "Yes") { answer("yes") }
            }
        }
    }

    private func answer(_ value: String) {
        model.setAnswer(value, for: id)
        onNext()
    }
}
