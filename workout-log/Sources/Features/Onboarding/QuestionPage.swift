import SwiftUI

/// The body of a question page: small Kip with the question in a bubble, an optional accent
/// title, then the answers. Scrolls so the largest text sizes still fit.
struct QuestionPage<Content: View>: View {
    let bubble: String
    var title: String?
    var pose: MascotPose = .think
    @ViewBuilder let content: Content

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                MascotBubble(text: bubble, pose: pose)
                if let title {
                    Text(title)
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.accent)
                        .accessibilityAddTraits(.isHeader)
                }
                content
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.xs)
        }
        .scrollIndicators(.hidden)
        .scrollDismissesKeyboard(.interactively)
    }
}
