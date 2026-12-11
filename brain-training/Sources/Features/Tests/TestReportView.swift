import SwiftUI

/// The report: the score on a gauge, the band it falls in, what it may mean, games that train the
/// same area, and the disclaimer.
struct TestReportView: View {
    let test: SelfTest
    let score: Int
    let onDone: () -> Void

    @State private var drawn = false

    private var band: ResultBand { test.band(for: score) }
    private var fraction: Double { test.maxScore == 0 ? 0 : Double(score) / Double(test.maxScore) }
    private var games: [GameKind] { GameKind.allCases.filter { $0.category == test.category } }

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.xl) {
                Text("Your \(test.title) report")
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.center)
                    .accessibilityAddTraits(.isHeader)
                ZStack {
                    Circle()
                        .trim(from: 0, to: 0.75)
                        .stroke(Theme.track, style: StrokeStyle(lineWidth: Theme.Stroke.ring, lineCap: .round))
                        .rotationEffect(.degrees(135))
                    Circle()
                        .trim(from: 0, to: drawn ? 0.75 * fraction : 0)
                        .stroke(test.category.color, style: StrokeStyle(lineWidth: Theme.Stroke.ring, lineCap: .round))
                        .rotationEffect(.degrees(135))
                    VStack(spacing: Theme.Spacing.xxs) {
                        Text("\(score)")
                            .font(Theme.Typeface.score)
                            .monospacedDigit()
                            .foregroundStyle(Theme.ink)
                            .accessibilityIdentifier("report-score")
                        Text("of \(test.maxScore)")
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.muted)
                        Text(test.scoreLabel)
                            .font(Theme.Typeface.small.weight(.semibold))
                            .foregroundStyle(test.category.color)
                    }
                    .dynamicTypeSize(...Theme.denseTypeLimit)
                }
                .frame(width: Theme.Size.ring + Theme.Spacing.section, height: Theme.Size.ring + Theme.Spacing.section)
                .accessibilityElement(children: .combine)
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    Text(band.title)
                        .font(Theme.Typeface.title2)
                        .foregroundStyle(Theme.ink)
                    Text(band.detail)
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .card(padding: Theme.Spacing.lg)
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    Text("Games for this area")
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.ink)
                    ForEach(games) { game in
                        HStack(spacing: Theme.Spacing.sm) {
                            GameArt(game: game, size: Theme.Size.iconWell)
                            VStack(alignment: .leading, spacing: 0) {
                                Text(game.title).font(Theme.Typeface.callout.weight(.semibold)).foregroundStyle(Theme.ink)
                                Text(game.tagline).font(Theme.Typeface.caption).foregroundStyle(Theme.muted)
                            }
                        }
                    }
                }
                .card()
                Text(SelfTest.disclaimer)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(Theme.Spacing.gutter)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            PrimaryButton(title: "Done", action: onDone)
                .accessibilityIdentifier("report-done")
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.sm)
                .dynamicTypeSize(...Theme.denseTypeLimit)
                .background(Theme.background)
        }
        .onAppear { drawn = true }
        .motion(Motion.draw, value: drawn)
    }
}
