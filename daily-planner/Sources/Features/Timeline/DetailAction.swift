import SwiftUI

/// One of the three sunk buttons on the task card: icon over label, or a full-width row with the
/// icon beside the label at accessibility text sizes so the label never truncates.
struct DetailAction: View {
    let title: String
    let symbol: String
    let tint: Color
    let action: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        Button(action: action) {
            Group {
                if typeSize.isAccessibilitySize {
                    Label(title, systemImage: symbol)
                        .font(Theme.Typeface.headline)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .frame(maxWidth: .infinity, minHeight: 56, alignment: .leading)
                        .padding(.horizontal, Theme.Spacing.md)
                } else {
                    VStack(spacing: Theme.Spacing.xs) {
                        Image(systemName: symbol)
                            .font(.title3)
                        Text(title)
                            .font(Theme.Typeface.caption.weight(.medium))
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                    }
                    .frame(maxWidth: .infinity, minHeight: 76)
                }
            }
            .foregroundStyle(tint)
            .background(Theme.sunk, in: .rect(cornerRadius: Theme.Radius.control))
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
    }
}
