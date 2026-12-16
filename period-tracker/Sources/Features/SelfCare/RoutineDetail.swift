import SwiftUI

/// A routine before you start: what it is, the poses and their times, and Start.
struct RoutineDetail: View {
    let routine: Routine
    @State private var isPlaying = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                Mascot(pose: .yoga, size: Theme.Size.stepArt)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, Theme.Spacing.md)
                    .background(routine.color, in: .rect(cornerRadius: Theme.Radius.card))
                    .dynamicTypeSize(...Theme.illustrationTypeLimit)
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text(routine.title)
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.ink)
                    Label("\(routine.minutes) min · \(routine.poses.count) poses", systemImage: "clock")
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.muted)
                    Text(routine.summary)
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.ink)
                    Text(routine.note)
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.muted)
                }
                VStack(spacing: 0) {
                    ForEach(Array(routine.poses.enumerated()), id: \.offset) { index, pose in
                        if index > 0 { Divider().overlay(Theme.hairline) }
                        HStack(alignment: .top, spacing: Theme.Spacing.sm) {
                            Text("\(index + 1)")
                                .font(Theme.Typeface.headline)
                                .foregroundStyle(Theme.accent)
                                .frame(width: Theme.Size.iconWell, height: Theme.Size.iconWell)
                                .background(Theme.accentSoft, in: .circle)
                            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                                Text(pose.name)
                                    .font(Theme.Typeface.headline)
                                    .foregroundStyle(Theme.ink)
                                Text(pose.cue)
                                    .font(Theme.Typeface.callout)
                                    .foregroundStyle(Theme.muted)
                            }
                            Spacer(minLength: 0)
                            Text(Duration.seconds(pose.seconds).formatted(.time(pattern: .minuteSecond)))
                                .font(Theme.Typeface.callout.monospacedDigit())
                                .foregroundStyle(Theme.muted)
                        }
                        .padding(.vertical, Theme.Spacing.sm)
                    }
                }
                .card()
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.section)
        }
        .background(Theme.background)
        .navigationTitle(routine.section)
        .toolbarVisibility(.hidden, for: .tabBar)
        .navigationBarTitleDisplayMode(.inline)
        .safeAreaInset(edge: .bottom) {
            PrimaryButton(title: "Start") { isPlaying = true }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.sm)
                .padding(.bottom, Theme.Spacing.xs)
                .background(Theme.background)
        }
        .fullScreenCover(isPresented: $isPlaying) {
            RoutinePlayer(routine: routine)
        }
    }
}
