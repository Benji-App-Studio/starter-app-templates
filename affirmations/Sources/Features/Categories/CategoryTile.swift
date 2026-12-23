import SwiftUI

/// A topic as a painted square with its name on a small paper label.
struct CategoryTile: View {
    let title: String
    let image: String
    let isSelected: Bool
    var isLocked = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(image)
                .resizable()
                .aspectRatio(1, contentMode: .fit)
                .overlay(alignment: .bottomLeading) {
                    Text(title)
                        .font(Theme.Typeface.subheadline.weight(.semibold))
                        .foregroundStyle(Color(hex: 0x1D2B22))
                        .multilineTextAlignment(.leading)
                        .lineLimit(2)
                        .padding(.horizontal, Theme.Spacing.xs)
                        .padding(.vertical, Theme.Spacing.xxs + 2)
                        .background(Color(hex: 0xFFFDF6).opacity(0.92), in: .rect(cornerRadius: Theme.Radius.chip))
                        .padding(Theme.Spacing.xs)
                        .padding(.trailing, Theme.Spacing.section)
                }
                .overlay(alignment: .topTrailing) {
                    if isSelected {
                        SelectionMark(isSelected: true)
                            .padding(Theme.Spacing.xs)
                            .transition(.scale(scale: 0.6).combined(with: .opacity))
                    } else if isLocked {
                        LockBadge().padding(Theme.Spacing.xs)
                    }
                }
                .clipShape(.rect(cornerRadius: Theme.Radius.control))
                .overlay {
                    RoundedRectangle(cornerRadius: Theme.Radius.control)
                        .strokeBorder(isSelected ? Theme.action : Theme.hairline, lineWidth: isSelected ? 3 : 1)
                }
        }
        .buttonStyle(PressStyle())
        .animation(Motion.quick, value: isSelected)
        .dynamicTypeSize(...Theme.denseTypeLimit)
        .accessibilityLabel("\(title)\(isLocked ? ", Premium" : "")")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
