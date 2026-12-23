import SwiftUI

/// Which activity families History shows. Changes apply when Apply is tapped.
struct HistoryFilterSheet: View {
    let cards: [CardKind]
    @Binding var hidden: Set<CardKind>
    @Environment(\.dismiss) private var dismiss
    @State private var draft: Set<CardKind> = []

    var body: some View {
        VStack(spacing: 0) {
            LogSheetHeader(title: "Filters", tint: Theme.raised, saveTitle: "Apply", canSave: true,
                           close: { dismiss() }, save: {
                               hidden = draft
                               dismiss()
                           })
            ScrollView {
                VStack(spacing: 0) {
                    ForEach(cards) { card in
                        let isOn = !draft.contains(card)
                        Button {
                            if isOn { draft.insert(card) } else { draft.remove(card) }
                        } label: {
                            HStack(spacing: Theme.Spacing.md) {
                                ArtIcon(name: card.icon, size: 36)
                                Text(card.title)
                                    .font(Theme.Typeface.rowLabel)
                                    .foregroundStyle(Theme.ink)
                                Spacer()
                                ZStack {
                                    Circle().strokeBorder(Theme.ink, lineWidth: 1.5)
                                        .opacity(isOn ? 0 : 1)
                                    Circle().fill(Theme.accent)
                                        .opacity(isOn ? 1 : 0)
                                    Image(systemName: "checkmark")
                                        .font(.footnote.weight(.bold))
                                        .foregroundStyle(Theme.onAccent)
                                        .opacity(isOn ? 1 : 0)
                                }
                                .frame(width: 32, height: 32)
                            }
                            .padding(.horizontal, Theme.Spacing.gutter)
                            .frame(minHeight: Theme.Size.row)
                            .background(Theme.surface)
                            .contentShape(.rect)
                        }
                        .buttonStyle(.plain)
                        .overlay(alignment: .bottom) { Rectangle().fill(Theme.hairline).frame(height: 1) }
                        .accessibilityAddTraits(isOn ? .isSelected : [])
                        .animation(Motion.quick, value: isOn)
                    }
                }
                .padding(.top, Theme.Spacing.md)
            }
        }
        .background(Theme.background)
        .sensoryFeedback(.selection, trigger: draft)
        .onAppear { draft = hidden }
        .presentationDetents([.medium, .large])
    }
}
