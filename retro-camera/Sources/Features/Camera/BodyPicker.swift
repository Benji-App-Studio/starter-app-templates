import SwiftUI

/// The row of camera bodies. The chosen one sits on a lit shelf; Pro bodies carry a lock.
struct BodyPicker: View {
    let selected: CameraBody
    let entitled: Bool
    let onSelect: (CameraBody) -> Void

    @Namespace private var shelf

    var body: some View {
        HStack(spacing: Theme.Spacing.xs) {
            ForEach(CameraBody.allCases) { body in
                Button { onSelect(body) } label: {
                    VStack(spacing: Theme.Spacing.xxs) {
                        Image(body.imageName)
                            .resizable()
                            .scaledToFit()
                            .frame(height: 48)
                            .frame(maxWidth: .infinity)
                            .overlay(alignment: .topTrailing) {
                                if body.isPro && !entitled { ProBadge().offset(x: 4, y: -4) }
                            }
                        Text(body.name)
                            .font(Theme.Typeface.label)
                            .foregroundStyle(body == selected ? Theme.Darkroom.ink : Theme.Darkroom.secondary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                    }
                    .padding(.vertical, Theme.Spacing.xs)
                    .padding(.horizontal, Theme.Spacing.xxs)
                    .background {
                        if body == selected {
                            RoundedRectangle(cornerRadius: Theme.Radius.control)
                                .fill(Theme.Darkroom.control)
                                .strokeBorder(Theme.Darkroom.accent, lineWidth: 1.5)
                                .matchedGeometryEffect(id: "shelf", in: shelf)
                        }
                    }
                    .contentShape(.rect)
                }
                .buttonStyle(PressStyle())
                .accessibilityLabel(body.name)
                .accessibilityValue(body.isPro && !entitled ? "Pro" : "")
                .accessibilityAddTraits(body == selected ? .isSelected : [])
            }
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .animation(Motion.quick, value: selected)
        // Four bodies share one row, so the names stop growing with the text.
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
    }
}
