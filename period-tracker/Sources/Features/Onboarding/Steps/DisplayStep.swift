import SwiftUI

/// "Customise what you see": the two lines Today can show. Both on by default.
struct DisplayStep: View {
    let onNext: () -> Void
    @Environment(AppModel.self) private var model

    var body: some View {
        @Bindable var model = model
        StepScaffold(primaryTitle: "Next", onPrimary: onNext) {
            VStack(spacing: Theme.Spacing.lg) {
                StepTitle(title: "Customise what you see", subtitle: "Show or hide these on your home screen.")
                Mascot(pose: .think, size: Theme.Size.stepArt)
                VStack(spacing: 0) {
                    Toggle("Chance of getting pregnant", isOn: $model.showsFertility)
                        .padding(Theme.Spacing.md)
                    Divider().overlay(Theme.hairline).padding(.leading, Theme.Spacing.md)
                    Toggle("Ovulation prediction", isOn: $model.showsOvulation)
                        .padding(Theme.Spacing.md)
                }
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.ink)
                .tint(Theme.violet)
                .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.row))
                if model.onBirthControl {
                    Text("You said you're on birth control, so the chance of getting pregnant stays hidden.")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                        .multilineTextAlignment(.center)
                }
            }
        }
        .sensoryFeedback(.impact(weight: .light), trigger: model.showsFertility)
        .sensoryFeedback(.impact(weight: .light), trigger: model.showsOvulation)
    }
}
