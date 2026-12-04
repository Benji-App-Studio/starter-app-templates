import SwiftUI

/// A section heading with an optional trailing button ("See all") or quiet text.
struct SectionTitle: View {
    let title: String
    var accessory: String?
    var action: (() -> Void)?

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.sm) {
            SectionTitleText(title: title)
            Spacer(minLength: Theme.Spacing.sm)
            if let accessory {
                if let action {
                    Button(accessory, action: action)
                        .font(Theme.Typeface.label)
                        .foregroundStyle(Theme.accentInk)
                        .buttonStyle(PressStyle())
                } else {
                    SectionTitleAccessory(text: accessory)
                }
            }
        }
    }
}
