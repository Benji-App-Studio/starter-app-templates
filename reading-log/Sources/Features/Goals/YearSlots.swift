import SwiftUI

/// The yearly goal as slots: a cover for every book finished in the period, a number for each
/// one still to go.
struct YearSlots: View {
    let finished: [Book]
    let target: Int

    private let width = Theme.Size.rowCoverWidth * 1.4

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            SectionLabel(title: "Books for this goal")
            ScrollView(.horizontal) {
                HStack(spacing: Theme.Spacing.sm) {
                    ForEach(0..<max(target, finished.count), id: \.self) { index in
                        if index < finished.count {
                            BookCover(book: finished[index], width: width)
                        } else {
                            RoundedRectangle(cornerRadius: Theme.Radius.cover)
                                .fill(Theme.well)
                                .frame(width: width, height: width / Theme.coverRatio)
                                .overlay {
                                    Text("\(index + 1)")
                                        .font(Theme.Typeface.stat)
                                        .foregroundStyle(Theme.muted)
                                }
                                .overlay {
                                    RoundedRectangle(cornerRadius: Theme.Radius.cover)
                                        .strokeBorder(Theme.hairline, style: StrokeStyle(lineWidth: Theme.Stroke.hairline, dash: [5, 4]))
                                }
                                .accessibilityLabel("Book \(index + 1), not finished yet")
                        }
                    }
                }
            }
            .scrollIndicators(.hidden)
        }
        .card(padding: Theme.Spacing.lg)
    }
}
