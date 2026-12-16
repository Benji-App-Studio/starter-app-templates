import SwiftUI

/// "Start by logging your most recent meal": three outlined rows on the camp scene, Berry peeking
/// over the first one, and a quiet link for anyone who hasn't eaten yet.
struct FirstMealView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.lg) {
                Text("Start by logging your most recent meal")
                    .font(Theme.Typeface.display)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.center)
                    .padding(.top, Theme.Spacing.xxl)
                    .accessibilityAddTraits(.isHeader)
                VStack(spacing: Theme.Spacing.sm) {
                    ForEach([Meal.breakfast, .lunch, .dinner]) { meal in
                        row(meal)
                            // Behind the row, so the card's edge hides Berry's lower half.
                            .background(alignment: .topTrailing) {
                                if meal == .breakfast {
                                    Art("berry-cheer", height: 80)
                                        .offset(x: -Theme.Spacing.md, y: -44)
                                        .breathing()
                                        .accessibilityHidden(true)
                                }
                            }
                    }
                }
                .padding(.top, Theme.Spacing.xxl)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            VStack(spacing: 0) {
                CampScene()
                    .frame(height: 100)
                Button("I haven't eaten yet today") { model.funnel = .app }
                    .font(Theme.Typeface.callout)
                    .underline()
                    .foregroundStyle(Theme.muted)
                    .frame(maxWidth: .infinity, minHeight: Theme.Size.target)
                    .background(Theme.paper)
            }
        }
        .background(LinearGradient(colors: [Theme.skyTint, Theme.blush, Theme.paper],
                                   startPoint: .top, endPoint: .bottom).ignoresSafeArea())
    }

    private func row(_ meal: Meal) -> some View {
        Button {
            model.pendingMeal = meal
            model.funnel = .app
        } label: {
            HStack(spacing: Theme.Spacing.sm) {
                Art("meal-\(meal.rawValue)", height: 36)
                    .frame(width: 36)
                Text(meal.label)
                    .font(Theme.Typeface.bodyBold)
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                Spacer(minLength: Theme.Spacing.xs)
                Image(systemName: "arrow.right")
                    .font(.body.weight(.semibold))
                    .foregroundStyle(Theme.ink)
            }
            .padding(.horizontal, Theme.Spacing.md)
            .frame(minHeight: 60)
            .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.field))
            .overlay(RoundedRectangle(cornerRadius: Theme.Radius.field).strokeBorder(Theme.hairline, lineWidth: 2))
            .contentShape(.rect(cornerRadius: Theme.Radius.field))
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel("Log \(meal.label)")
    }
}
