import SwiftUI

/// A titled list of names with a count, for triggers, symptoms and medication.
struct ReportList: View {
    let title: String
    let lines: [(String, String)]
    var empty = "Nothing logged"

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Print.gapLine) {
            Text(title)
                .font(Theme.Print.section)
                .foregroundStyle(Theme.Print.ink)
            if lines.isEmpty {
                Text(empty).font(Theme.Print.item).foregroundStyle(Theme.Print.muted)
            }
            ForEach(Array(lines.enumerated()), id: \.offset) { _, line in
                HStack {
                    Text(line.0).foregroundStyle(Theme.Print.ink)
                    Spacer()
                    Text(line.1).foregroundStyle(Theme.Print.muted)
                }
                .font(Theme.Print.item)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
