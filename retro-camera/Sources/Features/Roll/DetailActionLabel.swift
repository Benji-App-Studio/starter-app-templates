import SwiftUI

/// The look of one action under a print, also used by the share link.
struct DetailActionLabel: View {
    let title: String
    let symbol: String
    var isWorking = false

    var body: some View {
        VStack(spacing: Theme.Spacing.xxs) {
            ZStack {
                if isWorking {
                    ProgressView().tint(Theme.Darkroom.ink)
                } else {
                    Image(systemName: symbol).font(.title3)
                }
            }
            .frame(height: 28)
            Text(title).font(Theme.Typeface.label)
        }
        .foregroundStyle(Theme.Darkroom.ink)
        .frame(maxWidth: .infinity, minHeight: 56)
        .background(Theme.Darkroom.panel, in: .rect(cornerRadius: Theme.Radius.control))
    }
}
