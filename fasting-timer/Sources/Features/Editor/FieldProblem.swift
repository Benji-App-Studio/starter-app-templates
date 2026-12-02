import SwiftUI

/// A plain sentence under a field: what is wrong with it and how to fix it.
struct FieldProblem: View {
    let text: String

    var body: some View {
        Label(text, systemImage: "exclamationmark.circle")
            .font(Theme.Typeface.caption)
            .foregroundStyle(Theme.danger)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityLabel("Problem: \(text)")
    }
}
