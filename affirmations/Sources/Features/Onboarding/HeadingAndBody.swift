import SwiftUI

/// A step with the heading at the top and its picture or grid resting lower on the page, the way
/// the icon and theme steps sit. When the content is too tall (large text), it scrolls instead.
struct HeadingAndBody<Content: View>: View {
    let title: String
    let subtitle: String
    @ViewBuilder let content: Content

    var body: some View {
        ViewThatFits(in: .vertical) {
            VStack(spacing: 0) {
                StepHeading(title: title, subtitle: subtitle)
                Spacer(minLength: Theme.Spacing.section)
                content
                Spacer(minLength: Theme.Spacing.lg)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.lg)

            ScrollView {
                VStack(spacing: Theme.Spacing.section) {
                    StepHeading(title: title, subtitle: subtitle)
                    content
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.lg)
                .padding(.bottom, Theme.Spacing.xl)
            }
            .scrollIndicators(.hidden)
        }
    }
}
