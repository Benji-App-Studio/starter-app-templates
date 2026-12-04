import SwiftUI

/// A small dot before the title, for ingredient lists.
struct BulletLabelStyle: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.sm) {
            configuration.icon
                .font(.system(size: 6))
                .foregroundStyle(Theme.apricot)
            configuration.title
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.ink)
        }
    }
}
