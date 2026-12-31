import SwiftUI

/// One answer: a dark rounded card with an optional leading icon, a label, an optional trailing
/// hint and, for multi-select, a round check. Selected = mint border, mint label, mint tint. The row sits on a thicker bottom edge.
struct OptionCard: View {
    let title: String
    var detail: String?
    var trailing: String?
    var symbol: String?
    var image: String?
    let isSelected: Bool
    var showsCheck = false
    let action: () -> Void

    var body: some View {
        LeadingOptionCard(title: title, detail: detail, trailing: trailing, isSelected: isSelected, showsCheck: showsCheck,
                          action: action) {
            if let image {
                Image(image)
                    .resizable()
                    .scaledToFit()
                    .frame(width: Theme.Size.optionIcon, height: Theme.Size.optionIcon)
            } else if let symbol {
                Image(systemName: symbol)
                    .font(Theme.Icon.row.weight(.semibold))
                    .foregroundStyle(isSelected ? Theme.select : Theme.muted)
                    .frame(width: Theme.Size.optionIcon, height: Theme.Size.optionIcon)
            }
        }
    }
}
