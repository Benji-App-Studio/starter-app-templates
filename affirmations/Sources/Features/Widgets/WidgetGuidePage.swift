import SwiftUI

struct WidgetGuidePage: View {
    let guide: WidgetGuide
    let screen: WidgetMock.Screen
    let line: String
    /// The numbered steps are shown in Profile; the tour keeps to the picture.
    var showsSteps = false

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.xl) {
                StepHeading(title: guide.title, subtitle: guide.subtitle)
                WidgetMock(screen: screen, line: line)
                if showsSteps {
                    VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                        ForEach(Array(guide.steps.enumerated()), id: \.offset) { index, step in
                            Label {
                                Text(step).foregroundStyle(Theme.ink)
                            } icon: {
                                Image(systemName: "\(index + 1).circle.fill").foregroundStyle(Theme.accent)
                            }
                            .font(Theme.Typeface.body)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.section)
            .padding(.bottom, Theme.Spacing.xl)
        }
        .scrollBounceBehavior(.basedOnSize)
        .scrollIndicators(.hidden)
    }
}
