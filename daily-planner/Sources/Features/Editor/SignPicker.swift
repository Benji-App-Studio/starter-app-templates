import SwiftUI

/// All signs. The first ones are free, the others open the plans.
struct SignPicker: View {
    @Binding var draft: TaskDraft
    let onLocked: () -> Void
    @Environment(AppModel.self) private var model

    var body: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 46), spacing: Theme.Spacing.xs)], spacing: Theme.Spacing.xs) {
            ForEach(TaskSymbols.all, id: \.self) { symbol in
                let locked = !model.entitled && !TaskSymbols.isFree(symbol)
                let chosen = draft.symbol == symbol
                Button {
                    if locked { onLocked() } else {
                        draft.symbol = symbol
                        draft.symbolPicked = true
                    }
                } label: {
                    Image(systemName: symbol)
                        .font(.body.weight(.semibold))
                        .foregroundStyle(chosen ? Theme.onAccent : locked ? Theme.muted : Theme.ink)
                        .frame(maxWidth: .infinity, minHeight: 46)
                        .background(chosen ? draft.color.color : Theme.sunk, in: .rect(cornerRadius: Theme.Radius.chip))
                        .overlay(alignment: .topTrailing) {
                            if locked {
                                Image(systemName: "lock.fill").font(.system(size: 9)).foregroundStyle(Theme.muted).padding(4)
                            }
                        }
                }
                .buttonStyle(PressStyle(scale: 0.92))
                .accessibilityLabel(symbol.replacing(".fill", with: "").replacing(".", with: " "))
                .accessibilityValue(locked ? "Pro" : "")
                .accessibilityAddTraits(chosen ? .isSelected : [])
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .card(padding: Theme.Spacing.sm)
        .sensoryFeedback(.selection, trigger: draft.symbol)
    }
}
