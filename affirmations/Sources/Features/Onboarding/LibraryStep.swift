import SwiftUI

/// What is inside: a card of topic paintings and a link to the full list. Nothing is sold here;
/// the page only shows that the whole library ships with the app.
struct LibraryStep: View {
    let step: OnboardingStep
    @State private var showsTopics = false
    @State private var shown = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let preview = ["self-love", "gratitude", "confidence", "rest", "growth", "friendship", "letting-go", "morning"]
    private let columns = Array(repeating: GridItem(.flexible(), spacing: Theme.Spacing.xs), count: 4)

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.xl) {
                StepHeading(title: step.title, subtitle: step.subtitle)

                VStack(spacing: Theme.Spacing.md) {
                    Text("\(LibraryCategory.all.count) topics inside")
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.ink)
                    LazyVGrid(columns: columns, spacing: Theme.Spacing.xs) {
                        ForEach(Array(preview.enumerated()), id: \.element) { index, id in
                            Image("tile-\(id)")
                                .resizable()
                                .aspectRatio(1, contentMode: .fit)
                                .clipShape(.rect(cornerRadius: Theme.Radius.chip))
                                .opacity(shown ? 1 : 0)
                                .scaleEffect(shown || reduceMotion ? 1 : 0.9)
                                .animation(reduceMotion ? Motion.quick : Motion.staggered(index), value: shown)
                        }
                    }
                    .accessibilityHidden(true)
                }
                .padding(Theme.Spacing.md)
                .background(Theme.surface.opacity(0.8), in: .rect(cornerRadius: Theme.Radius.card))
                .overlay {
                    RoundedRectangle(cornerRadius: Theme.Radius.card).strokeBorder(Theme.hairline)
                }

                Button { showsTopics = true } label: {
                    Label("Browse the topics", systemImage: "square.grid.2x2")
                        .font(Theme.Typeface.callout.weight(.medium))
                        .foregroundStyle(Theme.ink)
                        .padding(.horizontal, Theme.Spacing.md)
                        .frame(minHeight: Theme.Size.tapTarget)
                        .contentShape(.rect)
                }
                .buttonStyle(PressStyle())
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.md)
            .padding(.bottom, Theme.Spacing.xl)
        }
        .scrollBounceBehavior(.basedOnSize)
        .scrollIndicators(.hidden)
        .sheet(isPresented: $showsTopics) {
            TopicListSheet()
        }
        .onAppear { shown = true }
    }
}
