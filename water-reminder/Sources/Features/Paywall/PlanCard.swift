import SwiftUI

/// A plan to pick. The title is big and coloured; chosen, the card gets an accent outline and a
/// check disc on its left edge, and shows its extra lines (the trial terms). A sale badge hangs
/// from the top right corner like a tab.
struct PlanCard<Extra: View>: View {
    let title: String
    let price: String
    var compareAt: String?
    var note: String?
    var badge: String?
    let isSelected: Bool
    let action: () -> Void
    @ViewBuilder var extra: Extra

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button(action: action) {
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text(title)
                        .font(Theme.Typeface.title2)
                        .foregroundStyle(Theme.accentInk.opacity(isSelected ? 1 : 0.4))
                        .padding(.trailing, badge == nil ? 0 : Theme.Spacing.section * 2.5)
                    HStack(spacing: Theme.Spacing.xs) {
                        if let compareAt {
                            Text(compareAt)
                                .strikethrough(color: Theme.sale)
                                .foregroundStyle(Theme.sale)
                        }
                        Text(price)
                            .foregroundStyle(isSelected ? Theme.ink : Theme.secondary)
                    }
                    .font(Theme.Typeface.body)
                    if let note {
                        Text(note)
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(isSelected ? Theme.ink : Theme.secondary)
                    }
                }
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
            .accessibilityAddTraits(isSelected ? .isSelected : [])
            .accessibilityValue(badge ?? "")
            if isSelected {
                extra
                    .padding(.top, Theme.Spacing.sm)
                    .transition(.opacity)
            }
        }
        .frame(maxWidth: .infinity, minHeight: Theme.Size.planCard, alignment: .leading)
        .padding(.horizontal, Theme.Spacing.lg)
        .padding(.vertical, Theme.Spacing.md)
        .background(isSelected ? Theme.background : Theme.surface, in: .rect(cornerRadius: Theme.Radius.plan))
        .overlay {
            RoundedRectangle(cornerRadius: Theme.Radius.plan)
                .strokeBorder(isSelected ? Theme.accent : .clear, lineWidth: Theme.Stroke.plan)
        }
        .overlay(alignment: .topTrailing) {
            if let badge {
                Text(badge)
                    .font(Theme.Typeface.tinyLabel)
                    .tracking(0.6)
                    .foregroundStyle(.white)
                    .padding(.horizontal, Theme.Spacing.sm)
                    .padding(.vertical, Theme.Spacing.xs)
                    .background(Theme.sale, in: UnevenRoundedRectangle(
                        bottomLeadingRadius: Theme.Radius.control, topTrailingRadius: Theme.Radius.plan))
                    .accessibilityHidden(true)
            }
        }
        .overlay(alignment: .leading) {
            if isSelected {
                Image(systemName: "checkmark")
                    .font(Theme.Typeface.caption.weight(.heavy))
                    .foregroundStyle(.white)
                    .frame(width: Theme.Size.planCheck, height: Theme.Size.planCheck)
                    .background(Theme.accent, in: .circle)
                    .overlay { Circle().strokeBorder(Theme.background, lineWidth: 2) }
                    .offset(x: -Theme.Size.planCheck / 2)
                    .transition(.scale.combined(with: .opacity))
                    .accessibilityHidden(true)
            }
        }
        .animation(Motion.quick, value: isSelected)
    }
}

extension PlanCard where Extra == EmptyView {
    init(title: String, price: String, compareAt: String? = nil, note: String? = nil, badge: String? = nil,
         isSelected: Bool, action: @escaping () -> Void) {
        self.init(title: title, price: price, compareAt: compareAt, note: note, badge: badge,
                  isSelected: isSelected, action: action) { EmptyView() }
    }
}
