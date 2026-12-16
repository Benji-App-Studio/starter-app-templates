import SwiftUI

/// "Your plan has been updated!": slides up after certain answers, tinted with the section colour.
struct FeedbackSheet: View {
    let feedback: QuizFeedback
    let section: QuizSection
    let answers: QuizAnswers
    let onNext: () -> Void
    @State private var height: CGFloat = 360

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            Image(systemName: feedback.systemImage)
                .font(.system(.largeTitle, design: .rounded).weight(.medium))
                .foregroundStyle(section.color)
                .frame(width: Theme.Size.feedbackBadge, height: Theme.Size.feedbackBadge)
                .background(Theme.surface, in: .circle)
                .overlay(Circle().strokeBorder(section.color, lineWidth: 4))
                .overlay(alignment: .topTrailing) {
                    Image(systemName: feedback.badge)
                        .font(.footnote.weight(.bold))
                        .foregroundStyle(.white)
                        .frame(width: 30, height: 30)
                        .background(Theme.tick, in: .circle)
                        .overlay(Circle().strokeBorder(Theme.surface, lineWidth: 2))
                }
                .frame(maxWidth: .infinity)
                .padding(.bottom, Theme.Spacing.lg)
                .accessibilityHidden(true)
            Text(feedback.title)
                .font(Theme.Typeface.displaySmall)
                .foregroundStyle(Theme.ink)
            Text(feedback.body(answers))
                .font(Theme.Typeface.lead)
                .foregroundStyle(Theme.body)
                .fixedSize(horizontal: false, vertical: true)
            Button("Next", action: onNext)
                .buttonStyle(.primary)
                .padding(.top, Theme.Spacing.sm)
        }
        .padding(Theme.Spacing.lg)
        .fixedSize(horizontal: false, vertical: true)
        .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { height = $0 }
        .frame(maxHeight: .infinity, alignment: .top)
        .presentationDetents([.height(height), .large])
        .presentationBackground(section.selected)
        .presentationCornerRadius(Theme.Radius.panel)
        .interactiveDismissDisabled()
    }
}
