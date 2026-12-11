import SwiftUI

/// "Reading formats": how the library splits between paper, e-books and audiobooks.
struct FormatChart: View {
    let books: [Book]

    var body: some View {
        if !books.isEmpty {
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                SectionLabel(title: "Reading formats")
                ForEach(BookFormat.allCases) { format in
                    let count = books.filter { $0.format == format }.count
                    let share = Double(count) / Double(books.count)
                    HStack(spacing: Theme.Spacing.sm) {
                        Label(format.title, systemImage: format.symbol)
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.ink)
                            .frame(width: Theme.Size.smallArt + Theme.Spacing.md, alignment: .leading)
                        GeometryReader { proxy in
                            ZStack(alignment: .leading) {
                                Capsule().fill(Theme.track)
                                Capsule().fill(Theme.accent)
                                    .frame(width: count == 0 ? 0 : max(Theme.Size.progressBar, proxy.size.width * share))
                            }
                        }
                        .frame(height: Theme.Size.progressBar)
                        Text("\(count)")
                            .font(Theme.Typeface.callout.weight(.semibold))
                            .monospacedDigit()
                            .foregroundStyle(Theme.muted)
                            .frame(minWidth: Theme.Spacing.xl, alignment: .trailing)
                    }
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("\(format.title): \(count) books")
                }
            }
            .card()
        }
    }
}
