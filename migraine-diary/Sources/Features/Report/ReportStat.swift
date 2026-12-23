import SwiftUI

/// A number and its label in the report's top band.
struct ReportStat: View {
    let value: String
    let label: String

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Print.gapTight) {
            Text(value)
                .font(Theme.Print.stat)
                .foregroundStyle(Theme.Print.ink)
            Text(label)
                .font(Theme.Print.small)
                .foregroundStyle(Theme.Print.muted)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
