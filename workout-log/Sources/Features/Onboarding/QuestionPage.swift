import SwiftUI

/// The body of a question page: small Kip with the question in a bubble, an optional accent title, then
/// the answers in the middle of the page. Kip stands still while the questions go by.
struct QuestionPage<Content: View>: View {
    let bubble: String
    var title: String?
    var pose: MascotPose = .think
    var centers = true
    @ViewBuilder let content: Content

    var body: some View {
        FilledPage(centers: centers) {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                MascotBubble(text: bubble, pose: pose)
                if let title {
                    Text(title)
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.accent)
                        .accessibilityAddTraits(.isHeader)
                        .racked(1)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        } content: {
            content
        }
    }
}
