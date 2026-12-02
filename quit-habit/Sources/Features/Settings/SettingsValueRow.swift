import SwiftUI

/// A Settings row that shows a value and opens a sheet to change it.
struct SettingsValueRow: View {
    let title: String
    var subtitle: String?
    let symbol: String
    let value: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            LabeledContent {
                Text(value)
                    .monospacedDigit()
                    .foregroundStyle(Theme.secondary)
            } label: {
                Label {
                    Text(title)
                        .foregroundStyle(Theme.ink)
                    if let subtitle {
                        Text(subtitle)
                    }
                } icon: {
                    Image(systemName: symbol)
                }
            }
        }
    }
}
