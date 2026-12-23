import SwiftUI

/// The onboarding answers, editable: what to feel grateful for (it steers prompts) and why.
struct GoalsView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    SectionHeader(title: "Grateful for")
                    Text("Daily prompts lean on these.")
                        .font(Theme.Typeface.subheadline)
                        .foregroundStyle(Theme.secondary)
                    ForEach(Focus.allCases) { focus in
                        OptionRow(title: focus.title, art: focus.art, isSelected: model.focuses.contains(focus), isMulti: true) {
                            if let index = model.focuses.firstIndex(of: focus) {
                                model.focuses.remove(at: index)
                            } else {
                                model.focuses.append(focus)
                            }
                        }
                    }
                }
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    SectionHeader(title: "Why I journal")
                    ForEach(OnboardingConfig.reasons, id: \.self) { reason in
                        OptionRow(title: reason, isSelected: model.reasons.contains(reason), isMulti: true) {
                            if let index = model.reasons.firstIndex(of: reason) {
                                model.reasons.remove(at: index)
                            } else {
                                model.reasons.append(reason)
                            }
                        }
                    }
                }
            }
            .padding(Theme.Spacing.gutter)
        }
        .background(Backdrop())
        .navigationTitle("My goals")
        .navigationBarTitleDisplayMode(.inline)
        .sensoryFeedback(.selection, trigger: model.focuses)
        .sensoryFeedback(.selection, trigger: model.reasons)
    }
}
