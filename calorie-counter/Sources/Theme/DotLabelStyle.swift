import SwiftUI

/// A small coloured dot before a label, for chart legends.
struct DotLabelStyle: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 4) {
            configuration.icon.font(.system(size: 8))
            configuration.title.foregroundStyle(Theme.body)
        }
    }
}
