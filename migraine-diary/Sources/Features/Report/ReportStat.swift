import SwiftUI

/// A number and its label in the report's top band.
struct ReportStat: View {
    let value: String
    let label: String

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(value)
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundStyle(Theme.Print.ink)
            Text(label)
                .font(.system(size: 8))
                .foregroundStyle(Theme.Print.muted)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
