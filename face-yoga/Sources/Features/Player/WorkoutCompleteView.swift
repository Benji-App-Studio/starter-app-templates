import SwiftUI

/// "Amazing Job!": the high five, steps, time and points for the routine, and an optional
/// "how did it feel?" answer that is stored with the session.
struct WorkoutCompleteView: View {
    let session: WorkoutSession
    let onDone: () -> Void

    @State private var celebrated = 0
    @State private var feelingChanges = 0

    private static let feelings: [(value: Int, title: String, symbol: String)] = [
        (1, "Easy", "leaf"), (2, "Just right", "hand.thumbsup"), (3, "Tough", "flame"),
    ]

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.xl) {
                ArtImage(name: Art.highFive)
                    .frame(width: Theme.Size.stepArt * 0.75, height: Theme.Size.stepArt * 0.75)
                    .background { Circle().fill(Tint.blush.color).padding(-Theme.Spacing.md) }
                    .overlay { ConfettiBurst().frame(width: Theme.Size.heroArt, height: Theme.Size.heroArt) }
                    .padding(.top, Theme.Spacing.section)
                VStack(spacing: Theme.Spacing.xs) {
                    Text("Amazing Job!")
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)
                    Text("\(session.title) is done. That is how habits are made.")
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.muted)
                        .multilineTextAlignment(.center)
                }
                HStack(spacing: Theme.Spacing.sm) {
                    StatTile(title: "Steps", value: "\(session.exerciseCount)", symbol: "heart.circle.fill", tint: .blush)
                    StatTile(title: "Time", value: TrainingStats.clock(session.seconds), symbol: "clock.fill", tint: .sky)
                    StatTile(title: "Points", value: "\(PointsKind.workout.points)", symbol: "star.circle.fill", tint: .butter)
                }
                VStack(spacing: Theme.Spacing.sm) {
                    Text("How do you feel about this workout?")
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.ink)
                    HStack(spacing: Theme.Spacing.sm) {
                        ForEach(Self.feelings, id: \.value) { item in
                            FeelingChip(title: item.title, symbol: item.symbol, isSelected: session.feeling == item.value) {
                                session.feeling = session.feeling == item.value ? nil : item.value
                                feelingChanges += 1
                            }
                        }
                    }
                }
                Label("You earned \(PointsKind.workout.points) point for this routine", systemImage: "star.circle.fill")
                    .font(Theme.Typeface.caption.weight(.medium))
                    .foregroundStyle(Theme.gold)
                    .padding(.horizontal, Theme.Spacing.md)
                    .padding(.vertical, Theme.Spacing.xs)
                    .background(Theme.goldSoft, in: .capsule)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.xl)
        }
        .scrollBounceBehavior(.basedOnSize)
        .scrollIndicators(.hidden)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            PrimaryButton(title: "Continue", action: onDone)
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.sm)
                .padding(.bottom, Theme.Spacing.xs)
                .background(Theme.background)
        }
        .background(Theme.background.ignoresSafeArea())
        .sensoryFeedback(.success, trigger: celebrated)
        .sensoryFeedback(.selection, trigger: feelingChanges)
        .onAppear { celebrated += 1 }
    }
}
