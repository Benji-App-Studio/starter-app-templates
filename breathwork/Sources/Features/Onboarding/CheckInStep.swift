import SwiftUI

/// Step 6: a local check-in on how you feel right now.
struct CheckInStep: View {
    @Binding var feeling: Feeling?

    var body: some View {
        VStack(spacing: Theme.Spacing.xl) {
            StepText(emphasis: "How do you feel right now?",
                     detail: "Just for you. It stays on this phone and shows in Progress.")
            VStack(spacing: Theme.Spacing.sm) {
                ForEach(Feeling.allCases) { option in
                    DuskOptionRow(title: option.title, icon: option.icon, isSelected: feeling == option) {
                        feeling = option
                    }
                }
            }
        }
        .sensoryFeedback(.selection, trigger: feeling)
    }
}
