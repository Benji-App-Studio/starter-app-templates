import SwiftUI

/// The leading mark of an onboarding option, tinted when selected.
struct OptionGlyph: View {
    let option: OnboardingOption
    let questionID: String
    let isSelected: Bool

    private var tint: Color { isSelected ? Theme.accent : Theme.secondary }

    var body: some View {
        Group {
            if questionID == OnboardingConfig.QuestionID.sessionLength, let minutes = Int(option.id) {
                MiniDial(minutes: minutes, tint: tint)
            } else if questionID == OnboardingConfig.QuestionID.dailyGoal, let count = Int(option.id) {
                DotGrid(count: count, tint: tint)
            } else if let symbol = option.symbol {
                Image(systemName: symbol)
                    .font(Theme.Typeface.body)
                    .foregroundStyle(tint)
            }
        }
        .frame(width: Theme.Size.miniDial, height: Theme.Size.miniDial)
        .accessibilityHidden(true)
    }
}
