import SwiftUI

/// The shared page shape: scrolling content above the progress dots and one pinned main button,
/// inset from the edges and sitting on a soft halo.
struct OnboardingPage<Content: View>: View {
    let button: String
    var isEnabled = true
    var centred = false
    /// A picture across the top of the page, up under the status bar, fading out into the paper.
    var hero: String?
    /// Small print under the button (the welcome page's legal line).
    var footer: Text?
    let action: () -> Void
    @ViewBuilder var content: Content
    @Environment(\.onboardingDots) private var dots

    var body: some View {
        VStack(spacing: 0) {
            GeometryReader { proxy in
                ScrollView {
                    VStack(spacing: Theme.Spacing.lg) {
                        if let hero {
                            heroImage(hero, height: (proxy.size.height + proxy.safeAreaInsets.top) * Theme.Size.welcomeShare)
                        }
                        Group(subviews: content) { parts in
                            ForEach(parts.indices, id: \.self) { index in
                                parts[index].reveal(index)
                            }
                        }
                    }
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .padding(.top, hero == nil ? Theme.Spacing.lg : 0)
                    .padding(.bottom, Theme.Spacing.lg)
                    .frame(maxWidth: .infinity)
                    // Short pages float in the middle when `centred`; long ones (large text) scroll.
                    .frame(minHeight: centred ? proxy.size.height : 0)
                }
                .scrollBounceBehavior(.basedOnSize)
                .ignoresSafeArea(edges: hero == nil ? [] : .top)
            }
            VStack(spacing: Theme.Spacing.sm) {
                if let dots {
                    ProgressDots(count: dots.count, current: dots.current)
                }
                PrimaryButton(title: button, isEnabled: isEnabled, halo: true, action: action)
                    .padding(.horizontal, Theme.Size.onboardingButtonInset)
                if let footer {
                    footer
                        .font(Theme.Typeface.tiny.weight(.regular))
                        .foregroundStyle(Theme.secondary)
                        .tint(Theme.plum)
                        .multilineTextAlignment(.center)
                        .dynamicTypeSize(...Theme.Size.fixedPageType)
                        .padding(.horizontal, Theme.Spacing.section)
                }
            }
            .padding(.bottom, Theme.Spacing.md)
        }
    }

    private func heroImage(_ name: String, height: CGFloat) -> some View {
        Color.clear
            .frame(height: height)
            .overlay {
                Image(name)
                    .resizable()
                    .scaledToFill()
            }
            .clipped()
            .mask {
                LinearGradient(stops: [.init(color: .black, location: 0.72), .init(color: .clear, location: 1)],
                               startPoint: .top, endPoint: .bottom)
            }
            .padding(.horizontal, -Theme.Spacing.gutter)
            .accessibilityHidden(true)
    }
}
