import SwiftUI

/// The Home tips as paged cards with dots, Next and "Don't show again".
struct CoachMarkSheet: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let finish: () -> Void

    @State private var page = 0

    private var isLast: Bool { page == CoachMark.all.count - 1 }

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            TabView(selection: $page) {
                ForEach(Array(CoachMark.all.enumerated()), id: \.element.id) { index, mark in
                    VStack(spacing: Theme.Spacing.md) {
                        Image(systemName: mark.symbol)
                            .font(.system(size: Theme.Size.habitIconLarge))
                            .foregroundStyle(Theme.accent)
                            .frame(width: Theme.Size.illustrationSmall * 0.75, height: Theme.Size.illustrationSmall * 0.75)
                            .background(Theme.wash, in: .circle)
                            .accessibilityHidden(true)
                        Text(mark.title)
                            .font(Theme.Typeface.title)
                            .foregroundStyle(Theme.ink)
                            .multilineTextAlignment(.center)
                        Text(mark.message)
                            .font(Theme.Typeface.body)
                            .foregroundStyle(Theme.secondary)
                            .multilineTextAlignment(.center)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(.horizontal, Theme.Spacing.xl)
                    .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .animation(reduceMotion ? nil : Motion.page, value: page)

            HStack(spacing: Theme.Spacing.xs) {
                ForEach(CoachMark.all.indices, id: \.self) { index in
                    Capsule()
                        .fill(index == page ? Theme.accent : Theme.track)
                        .frame(width: index == page ? Theme.Spacing.lg : Theme.Spacing.xs, height: Theme.Spacing.xs)
                }
            }
            .animation(Motion.quick, value: page)
            .accessibilityElement()
            .accessibilityLabel("Tip \(page + 1) of \(CoachMark.all.count)")

            VStack(spacing: Theme.Spacing.xs) {
                PrimaryButton(title: isLast ? "Got it" : "Next") {
                    if isLast { finish() } else { page += 1 }
                }
                Button(action: finish) {
                    Text("Don't show again")
                        .font(Theme.Typeface.label)
                        .foregroundStyle(Theme.secondary)
                        .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget)
                        .contentShape(.rect)
                }
                .buttonStyle(PressStyle())
            }
            .padding(.horizontal, Theme.Spacing.gutter)
        }
        .padding(.top, Theme.Spacing.xl)
        .padding(.bottom, Theme.Spacing.sm)
        .background(Theme.background)
        .presentationDetents([.medium])
        .presentationDragIndicator(.visible)
        .interactiveDismissDisabled()
        .sensoryFeedback(.selection, trigger: page)
    }
}
