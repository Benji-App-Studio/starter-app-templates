import SwiftUI

/// The first page has no card yet: the open box, its cards coming up out of it, and what the app is for.
struct WelcomeStep: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isOpen = false

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.xl) {
                Image("art-box")
                    .resizable()
                    .scaledToFit()
                    // The picture takes its height from the page, so the words under it always fit.
                    .containerRelativeFrame(.vertical) { height, _ in min(330, height * 0.5) }
                    // The picture is uncovered from the box upward, as if the cards rose out of it.
                    .mask(alignment: .bottom) {
                        GeometryReader { proxy in
                            VStack(spacing: 0) {
                                Spacer(minLength: 0)
                                LinearGradient(colors: [.clear, .black], startPoint: .top, endPoint: .bottom).frame(height: 60)
                                Rectangle().frame(height: proxy.size.height * (isOpen ? 1 : 0.22))
                            }
                            .frame(height: proxy.size.height + (isOpen ? 120 : 0), alignment: .bottom)
                            .offset(y: isOpen ? -60 : 0)
                        }
                    }
                    .accessibilityHidden(true)
                VStack(spacing: Theme.Spacing.sm) {
                    Text("Learn it once. Keep it.")
                        .font(.system(size: 46, weight: .heavy).width(.condensed))
                        .accessibilityAddTraits(.isHeader)
                    Text("\(AppConfig.name) brings each card back on the day you would forget it. It works offline and needs no account.")
                        .font(Theme.Typeface.body)
                        .foregroundStyle(.white.opacity(0.9))
                }
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            }
            .foregroundStyle(.white)
            .padding(.horizontal, Theme.Spacing.xs)
            .frame(maxWidth: .infinity)
        }
        .defaultScrollAnchor(.center, for: .alignment)
        .scrollBounceBehavior(.basedOnSize)
        .scrollIndicators(.hidden)
        .task {
            try? await Task.sleep(for: Motion.beforeMoment)
            withAnimation(Motion.reduced(Motion.outOfBox, reduceMotion: reduceMotion)) { isOpen = true }
        }
    }
}
