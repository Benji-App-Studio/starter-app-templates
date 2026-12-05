import Charts
import SwiftUI

/// "Most read genres": a ring of the genres of started and finished books, with a legend.
struct GenreChart: View {
    let books: [Book]
    @Environment(\.palette) private var palette

    private struct Slice: Identifiable {
        var id: String { genre }
        let genre: String
        let count: Int
    }

    private var slices: [Slice] {
        let counts = Dictionary(grouping: books.filter { !$0.genre.isEmpty }, by: \.genre).mapValues(\.count)
        let sorted = counts.sorted { $0.value == $1.value ? $0.key < $1.key : $0.value > $1.value }
        let top = sorted.prefix(4).map { Slice(genre: $0.key, count: $0.value) }
        let rest = sorted.dropFirst(4).reduce(0) { $0 + $1.value }
        return rest > 0 ? top + [Slice(genre: "Other genres", count: rest)] : top
    }

    private var tints: [Color] {
        [Theme.accent, Theme.gold, Theme.forest, Theme.muted, Theme.track].map { $0.color(in: palette) }
    }

    var body: some View {
        if !slices.isEmpty {
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                SectionLabel(title: "Most read genres")
                HStack(spacing: Theme.Spacing.lg) {
                    Chart(slices) { slice in
                        SectorMark(angle: .value("Books", slice.count), innerRadius: .ratio(0.6), angularInset: 2)
                            .foregroundStyle(by: .value("Genre", slice.genre))
                    }
                    .chartForegroundStyleScale(domain: slices.map(\.genre), range: Array(tints.prefix(slices.count)))
                    .chartLegend(.hidden)
                    .frame(width: Theme.Size.smallArt, height: Theme.Size.smallArt)
                    .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                        ForEach(Array(slices.enumerated()), id: \.element.id) { index, slice in
                            HStack(spacing: Theme.Spacing.xs) {
                                Circle().fill(tints[index]).frame(width: Theme.Spacing.sm, height: Theme.Spacing.sm)
                                Text(slice.genre)
                                    .font(Theme.Typeface.callout)
                                    .foregroundStyle(Theme.ink)
                                Spacer(minLength: Theme.Spacing.xs)
                                Text("\(slice.count)")
                                    .font(Theme.Typeface.callout.weight(.semibold))
                                    .monospacedDigit()
                                    .foregroundStyle(Theme.muted)
                            }
                            .accessibilityElement(children: .combine)
                        }
                    }
                }
            }
            .card()
        }
    }
}
