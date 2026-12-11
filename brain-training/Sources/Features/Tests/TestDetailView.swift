import SwiftUI

/// About a self-check: what it asks, what you get, the disclaimer, and Start (or Unlock).
struct TestDetailView: View {
    let test: SelfTest

    @Environment(AppModel.self) private var model
    @State private var isRunning = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                HStack(spacing: Theme.Spacing.md) {
                    Image(systemName: test.symbol)
                        .font(.largeTitle.weight(.semibold))
                        .foregroundStyle(.white)
                        .frame(width: Theme.Size.smallArt, height: Theme.Size.smallArt)
                        .background(test.category.tileGradient, in: .rect(cornerRadius: Theme.Radius.card))
                        .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                        Text(test.title)
                            .font(Theme.Typeface.title)
                            .foregroundStyle(Theme.ink)
                        Text("\(test.questions.count) questions · \(test.minutes) min")
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.muted)
                    }
                }
                section("About") {
                    Text(test.about)
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
                section("What you get") {
                    VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                        ForEach(test.whatYouGet, id: \.self) { line in
                            Label {
                                Text(line).foregroundStyle(Theme.ink)
                            } icon: {
                                Image(systemName: "checkmark.circle.fill").foregroundStyle(Theme.success)
                            }
                            .font(Theme.Typeface.callout)
                        }
                    }
                }
                section("Please note") {
                    Text(SelfTest.disclaimer)
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .padding(Theme.Spacing.gutter)
        }
        .background(Theme.background)
        .navigationTitle(test.title)
        .navigationBarTitleDisplayMode(.inline)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            Group {
                if model.canTake(test) {
                    PrimaryButton(title: "Start") { isRunning = true }
                        .accessibilityIdentifier("test-start")
                } else {
                    PrimaryButton(title: "Unlock with Pro") { model.presentPaywall() }
                        .accessibilityIdentifier("test-unlock")
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.sm)
            .dynamicTypeSize(...Theme.denseTypeLimit)
            .background(Theme.background)
        }
        .fullScreenCover(isPresented: $isRunning) {
            TestRunView(test: test) { isRunning = false }
        }
    }

    private func section<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            SectionHeader(title: title)
            content().card()
        }
    }
}
