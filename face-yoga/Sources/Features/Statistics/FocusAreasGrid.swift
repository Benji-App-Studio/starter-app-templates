import SwiftUI

/// The seven areas with the minutes trained on each. The person's focus areas carry a small star.
struct FocusAreasGrid: View {
    let stats: TrainingStats
    let focus: Set<FaceArea>

    @Environment(\.dynamicTypeSize) private var typeSize

    /// Two across; one at large text sizes so area names and "min" never break inside a word.
    private var columns: [GridItem] {
        Array(repeating: GridItem(.flexible(), spacing: Theme.Spacing.sm), count: typeSize.isAccessibilitySize ? 1 : 2)
    }

    var body: some View {
        LazyVGrid(columns: columns, alignment: .leading, spacing: Theme.Spacing.md) {
            ForEach(FaceArea.allCases) { area in
                HStack(spacing: Theme.Spacing.sm) {
                    ArtCircle(name: area.art, size: Theme.Size.thumb, tint: area.tint)
                        .overlay(alignment: .topTrailing) {
                            if focus.contains(area) {
                                Image(systemName: "star.circle.fill")
                                    .foregroundStyle(Theme.onAccent, Theme.accent)
                                    .dynamicTypeSize(...Theme.illustrationTypeLimit)
                                    .offset(x: 4, y: -4)
                            }
                        }
                    VStack(alignment: .leading, spacing: 2) {
                        Text(area.title).font(Theme.Typeface.caption).foregroundStyle(Theme.muted)
                        HStack(alignment: .firstTextBaseline, spacing: 2) {
                            Text("\(stats.minutes(for: area))")
                                .font(Theme.Typeface.stat)
                                .foregroundStyle(Theme.ink)
                                .contentTransition(.numericText())
                            Text("min").font(Theme.Typeface.caption).foregroundStyle(Theme.muted)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(area.title): \(stats.minutes(for: area)) \(stats.minutes(for: area) == 1 ? "minute" : "minutes")\(focus.contains(area) ? ", focus area" : "")")
            }
        }
        .card()
    }
}
