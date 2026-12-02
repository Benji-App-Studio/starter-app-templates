import SwiftUI

/// The twelve tags, wrapping onto as many rows as the width needs.
struct TagPicker: View {
    @Binding var selection: Set<String>
    let tint: Color

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            SectionLabel(title: "What shaped it", detail: selection.isEmpty ? nil : "\(selection.count) picked")
            FlowLayout(spacing: Theme.Spacing.xs) {
                ForEach(JournalConfig.tags) { tag in
                    TagChip(tag: tag, isSelected: selection.contains(tag.label), tint: tint) {
                        toggle(tag.label)
                    }
                }
            }
        }
        .sensoryFeedback(.selection, trigger: selection)
    }

    private func toggle(_ label: String) {
        if selection.contains(label) {
            selection.remove(label)
        } else {
            selection.insert(label)
        }
    }
}
