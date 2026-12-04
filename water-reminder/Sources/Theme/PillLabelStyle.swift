import SwiftUI

struct PillLabelStyle: LabelStyle {
    let showsIcon: Bool

    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: Theme.Spacing.xs) {
            if showsIcon { configuration.icon }
            configuration.title
        }
    }
}
