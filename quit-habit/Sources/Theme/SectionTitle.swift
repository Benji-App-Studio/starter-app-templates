import SwiftUI

/// A section heading with an optional quiet accessory on the right ("12 so far"), which moves under
/// the title when both no longer fit on one line.
struct SectionTitle: View {
    let title: String
    var accessory: String?

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.sm) {
                SectionTitleText(title: title)
                Spacer(minLength: Theme.Spacing.sm)
                SectionTitleAccessory(text: accessory)
            }
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                SectionTitleText(title: title)
                SectionTitleAccessory(text: accessory)
            }
        }
    }
}
