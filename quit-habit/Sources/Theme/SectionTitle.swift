import SwiftUI

/// A section heading with an optional trailing button ("See all") or quiet text.
/// At accessibility text sizes the accessory drops under the title so neither is squeezed.
struct SectionTitle: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    let title: String
    var accessory: String?
    var action: (() -> Void)?

    private var layout: AnyLayout {
        dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.xxs))
            : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: Theme.Spacing.sm))
    }

    var body: some View {
        layout {
            SectionTitleText(title: title)
            if !dynamicTypeSize.isAccessibilitySize {
                Spacer(minLength: Theme.Spacing.sm)
            }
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
