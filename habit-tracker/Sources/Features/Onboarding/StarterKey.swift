import SwiftUI

/// One starter habit on the plan board. Before the plan has built it is an empty socket; kept keys
/// are filled with the accent, left-out keys are plain.
struct StarterKey: View {
    let starter: Starter
    let isBuilt: Bool
    let isKept: Bool
    let action: () -> Void

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: Theme.Radius.card)
                .fill(Theme.sunken)
                .strokeBorder(Theme.track, style: StrokeStyle(lineWidth: Theme.Line.mark, dash: Theme.Line.socketDash))
                .opacity(isBuilt ? 0 : 1)

            if isBuilt {
                Button(action: action) {
                    VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                        HStack(alignment: .top) {
                            Image(systemName: starter.symbol)
                                .font(.title3)
                                .foregroundStyle(isKept ? Theme.onAccent : Theme.accent)
                            Spacer(minLength: Theme.Spacing.xs)
                            Image(systemName: isKept ? "checkmark.circle.fill" : "circle")
                                .font(.title3)
                                .foregroundStyle(isKept ? Theme.onAccent : Theme.track)
                                .contentTransition(.symbolEffect(.replace))
                        }
                        .accessibilityHidden(true)
                        Spacer(minLength: Theme.Spacing.xs)
                        Text(starter.name)
                            .font(Theme.Typeface.label)
                            .lineLimit(2, reservesSpace: true)
                            .multilineTextAlignment(.leading)
                    }
                    .padding(Theme.Spacing.md)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                }
                .buttonStyle(KeyButtonStyle(isSelected: isKept))
                .accessibilityAddTraits(isKept ? .isSelected : [])
                .accessibilityHint(isKept ? "Tap to leave it out" : "Tap to keep it")
                .transition(.opacity)
            }
        }
        .frame(minHeight: Theme.Size.choiceKey)
    }
}
