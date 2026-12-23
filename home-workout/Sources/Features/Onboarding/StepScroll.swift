import SwiftUI

/// The body every question step shares: the question near the top, the control centred in the
/// space that is left, and a grey caption under the control. When the text is large it scrolls.
struct StepScroll<Content: View>: View {
    var title: String?
    var subtitle: String?
    var caption: String?
    @ViewBuilder let content: Content

    var body: some View {
        GeometryReader { proxy in
            ScrollView {
                VStack(spacing: 0) {
                    if let title {
                        StepTitle(title: title, subtitle: subtitle)
                            .padding(.top, Theme.Spacing.xl)
                    }
                    Spacer(minLength: Theme.Spacing.xl)
                    VStack(spacing: Theme.Spacing.lg) {
                        content
                        if let caption {
                            Text(caption)
                                .font(Theme.Typeface.callout)
                                .foregroundStyle(Theme.secondary)
                                .multilineTextAlignment(.center)
                                .frame(maxWidth: .infinity)
                                .fixedSize(horizontal: false, vertical: true)
                                .contentTransition(.opacity)
                        }
                    }
                    Spacer(minLength: Theme.Spacing.xl)
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .frame(minHeight: proxy.size.height)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
    }
}
