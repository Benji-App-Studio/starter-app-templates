import SwiftUI

struct GenderView: View {
    @Environment(AppModel.self) private var model

    private let options = [("female", "Female"), ("male", "Male"), ("other", "Other")]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                Text("A few affirmations are written for women or for men. Everything else is the same for everyone.")
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.secondary)
                VStack(spacing: Theme.Spacing.sm) {
                    ForEach(options, id: \.0) { option in
                        ChoiceTile(title: option.1, isSelected: model.profile.gender == option.0) {
                            model.profile.gender = model.profile.gender == option.0 ? nil : option.0
                        }
                    }
                }
                TextLinkButton(title: model.profile.gender == "none" ? "Prefer not to say (selected)" : "Prefer not to say") {
                    model.profile.gender = "none"
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.md)
        }
        .background(Theme.background)
        .navigationTitle("Gender identity")
        .navigationBarTitleDisplayMode(.inline)
        .sensoryFeedback(.selection, trigger: model.profile.gender)
    }
}
