import SwiftUI

/// "How do you feel?": a centred card with POSITIVE / NEGATIVE words, a pencil that opens the
/// Feelings list, and Save. Shown with `floatingCard`.
struct FeelingsCard: View {
    @Environment(FeelingStore.self) private var store
    @Binding var selected: [String]
    let edit: () -> Void
    let close: () -> Void
    @State private var picked: [String] = []
    @State private var group = FeelingStore.Group.positive

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            FloatingCardHeader(title: "How do you feel?", edit: edit)
            SegmentToggle(options: FeelingStore.Group.allCases.map { ($0, $0.title) }, selection: $group)
                .padding(.horizontal, Theme.Spacing.lg)
            ScrollView {
                FlowLayout(spacing: Theme.Spacing.xs, alignment: .center) {
                    ForEach(store.words(group), id: \.self) { word in
                        Chip(title: word, isOn: picked.contains(word), style: .card) { toggle(word) }
                    }
                }
                .padding(.horizontal, Theme.Spacing.md)
                .padding(.bottom, Theme.Spacing.xl)
                .id(group)
                .transition(.opacity)
            }
            .scrollIndicators(.visible)
            .overlay(alignment: .bottom) { FadeEdge() }
            FloatingCardButton(title: "Save") {
                selected = picked
                close()
            }
        }
        .animation(Motion.quick, value: group)
        .sensoryFeedback(.selection, trigger: picked)
        .onAppear { picked = selected }
    }

    private func toggle(_ word: String) {
        if let index = picked.firstIndex(of: word) { picked.remove(at: index) } else { picked.append(word) }
    }
}
