import SwiftUI

/// A Yes / No question. Either answer is saved and moves on.
/// - quote: "Do you relate to the statement below?" with the statement in a tinted card, a big
///   quote mark and Pip acting it out, answered with two equal buttons.
/// - wish: "Do you want …?" with a large scene, a narrow outlined No and a wide Yes.
struct StatementStep: View {
    enum Style { case quote, wish }

    let id: String
    let title: String
    let statement: String?
    let pose: MascotPose
    let style: Style
    let onNext: () -> Void

    @Environment(AppModel.self) private var model
    @Environment(\.dynamicTypeSize) private var typeSize

    /// The quote cards take turns on three soft tints so consecutive statements feel distinct.
    private var tint: Color {
        let tints = [Theme.apricotSoft, Theme.accentSoft, Theme.successSoft]
        let number = Int(id.filter(\.isNumber)) ?? 0
        return tints[number % tints.count]
    }

    var body: some View {
        StepScaffold(title: title, placement: style == .quote ? .top : .center) {
            switch style {
            case .quote: quoteCard
            case .wish: Mascot(pose: pose, size: Theme.Size.sceneArt)
            }
        } footer: {
            if style == .wish && !typeSize.isAccessibilitySize {
                HStack(spacing: Theme.Spacing.sm) {
                    OutlineButton(title: "No") { answer("no") }
                        .frame(width: Theme.Size.narrowButton)
                    PrimaryButton(title: "Yes") { answer("yes") }
                }
            } else {
                HStack(spacing: Theme.Spacing.sm) {
                    OutlineButton(title: "No") { answer("no") }
                    PrimaryButton(title: "Yes") { answer("yes") }
                }
            }
        }
    }

    private var quoteCard: some View {
        VStack(spacing: Theme.Spacing.sm) {
            Image(systemName: "quote.opening")
                .font(.system(size: Theme.Size.quoteMark, weight: .heavy))
                .foregroundStyle(Theme.accent.opacity(0.85))
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityHidden(true)
            if let statement {
                Text(statement)
                    .font(Theme.Typeface.title2)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity)
            }
            Mascot(pose: pose, size: Theme.Size.stepArt)
                .padding(.top, Theme.Spacing.xs)
        }
        .padding(Theme.Spacing.lg)
        .background(tint, in: .rect(cornerRadius: Theme.Radius.card))
    }

    private func answer(_ value: String) {
        model.setAnswer(value, for: id)
        onNext()
    }
}
