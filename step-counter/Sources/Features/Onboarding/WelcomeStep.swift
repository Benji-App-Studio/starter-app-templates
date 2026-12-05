import SwiftUI

struct WelcomeStep: View {
    var body: some View {
        VStack(spacing: Theme.Spacing.xl) {
            Image(decorative: "TrailHero")
                .resizable()
                .scaledToFill()
                .frame(maxWidth: .infinity)
                .frame(maxHeight: .infinity)
                .clipped()
                .mask {
                    UnevenRoundedRectangle(bottomLeadingRadius: 36, bottomTrailingRadius: 36)
                }
                .ignoresSafeArea(edges: .top)
                .accessibilityHidden(true)
            StepTitle(title: "Every step counts",
                      detail: "Stridely counts your steps on this phone, sets a goal that fits you and keeps you walking with streaks and awards.",
                      alignment: .center)
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.md)
        }
    }
}
