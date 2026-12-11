import SwiftUI

/// A titled list of names with a count, for triggers, symptoms and medication.
struct ReportList: View {
    let title: String
    let lines: [(String, String)]
    var empty = "Nothing logged"

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title)
                .font(.system(size: 10, weight: .semibold))
                .foregroundStyle(Theme.Print.ink)
            if lines.isEmpty {
                Text(empty).font(.system(size: 9)).foregroundStyle(Theme.Print.muted)
            }
            ForEach(Array(lines.enumerated()), id: \.offset) { _, line in
                HStack {
                    Text(line.0).foregroundStyle(Theme.Print.ink)
                    Spacer()
                    Text(line.1).foregroundStyle(Theme.Print.muted)
                }
                .font(.system(size: 9))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
