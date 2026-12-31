import SwiftUI

/// The caramel note under a lesson's or an article's text.
struct TipNote: View {
    let text: String

    var body: some View {
        Label {
            Text(text).font(Theme.Typeface.callout).foregroundStyle(Theme.ink)
        } icon: {
            Image(systemName: "lightbulb.fill").foregroundStyle(Theme.caramel)
        }
        .padding(Theme.Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.caramelSoft, in: .rect(cornerRadius: Theme.Radius.row))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Tip: \(text)")
    }
}
