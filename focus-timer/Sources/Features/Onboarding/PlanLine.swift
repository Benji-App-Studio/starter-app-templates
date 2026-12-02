import SwiftUI

/// One line of the plan with its symbol in a fixed column.
struct PlanLine: View {
    let symbol: String
    let text: String

    var body: some View {
        Label {
            Text(text)
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.ink)
        } icon: {
            Image(systemName: symbol)
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.secondary)
                .frame(width: Theme.Size.miniDial)
        }
    }
}
