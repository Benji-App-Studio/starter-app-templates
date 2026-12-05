import SwiftUI

struct BodyStep: View {
    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.lg) {
                StepTitle(title: "A little about you",
                          detail: "Your height sets your step length, and your weight the calories. Both stay on this phone.")
                BodyFields()
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.md)
        }
    }
}
