import SwiftUI

/// A pill that can be selected. Two looks:
/// - `answer` (quiz, health check, breeds, captions): an outline on the page; selected lifts onto a
///   white pill with a soft shadow. `showsCheck` adds a ring that fills with a tick, for
///   "mark all that apply" pickers.
/// - `filter` (list filters, the sleep timer): white pills; the selected one turns solid ink.
struct Chip: View {
    enum Look {
        case answer
        case filter
    }

    let title: String
    var symbol: String?
    let isSelected: Bool
    var look: Look = .answer
    var showsCheck = false
    /// Fills its column (chip grids in the editors) instead of hugging the title.
    var fillsWidth = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.xs) {
                if let symbol {
                    Image(systemName: symbol)
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(look == .filter && isSelected ? Theme.background : Theme.accent)
                        .accessibilityHidden(true)
                }
                Text(title)
                    .font(Theme.Typeface.callout.weight(.medium))
                    .foregroundStyle(textColor)
                    .lineLimit(fillsWidth ? 2 : nil)
                    .multilineTextAlignment(.center)
                if showsCheck {
                    CheckMark(isOn: isSelected, size: Theme.Size.chipCheck)
                }
            }
            .padding(.leading, Theme.Spacing.md)
            .padding(.trailing, showsCheck ? Theme.Spacing.xs : Theme.Spacing.md)
            .frame(maxWidth: fillsWidth ? .infinity : nil, minHeight: Theme.Size.tapTarget)
            .modifier(ChipBackground(look: look, isSelected: isSelected))
            .contentShape(.capsule)
        }
        .buttonStyle(PressStyle())
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private var textColor: Color {
        switch look {
        case .answer: Theme.ink
        case .filter: isSelected ? Theme.background : Theme.ink
        }
    }
}
