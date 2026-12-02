import SwiftUI

/// A secondary action in the log sheet: icon and label inside a thin ink rule.
struct OutlineButton: View {
    let title: String
    let systemImage: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Label(title, systemImage: systemImage)
                .font(Theme.Typeface.callout.weight(.semibold))
                .foregroundStyle(Theme.ink)
                .frame(maxWidth: .infinity, minHeight: Theme.Size.outlineButton)
                .overlay {
                    RoundedRectangle(cornerRadius: Theme.Radius.control)
                        .strokeBorder(Theme.ink, lineWidth: Theme.Rule.hair)
                }
        }
        .buttonStyle(PressStyle())
    }
}
