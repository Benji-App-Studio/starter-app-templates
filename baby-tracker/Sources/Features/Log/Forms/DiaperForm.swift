import SwiftUI

/// Time, wet / dirty / dry, texture and color for dirty diapers, blowout and rash.
struct DiaperForm: View {
    @Bindable var draft: LogDraft
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var isDirty: Bool { draft.tags.contains(DiaperKind.dirty.rawValue) }

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            HStack(alignment: .top) {
                ForEach(DiaperKind.allCases) { kind in
                    ChoiceCircle(title: kind.title, icon: kind.icon, usesSymbol: false, isOn: draft.tags.contains(kind.rawValue)) {
                        toggle(kind)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .padding(.horizontal, Theme.Spacing.md)
            .sensoryFeedback(.selection, trigger: draft.tags)

            FormGroup { DateRow(label: "Time", date: $draft.start) }

            if isDirty {
                VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                    SectionLabel(text: "Texture & Color")
                    ChipGroup(options: DiaperDetail.textures, selection: detailBinding(DiaperDetail.textures), single: true)
                    ChipGroup(options: DiaperDetail.colors, selection: detailBinding(DiaperDetail.colors), single: true)
                }
                .transition(Motion.stepTransition(reduceMotion: reduceMotion))
            }

            FormGroup {
                ToggleRow(label: "Blowout", isOn: $draft.flagA)
                ToggleRow(label: "Diaper Rash", isOn: $draft.flagB)
            }
        }
        .animation(Motion.card, value: isDirty)
    }

    /// Dry means neither wet nor dirty, so it clears them and they clear it.
    private func toggle(_ kind: DiaperKind) {
        if let index = draft.tags.firstIndex(of: kind.rawValue) {
            draft.tags.remove(at: index)
            if kind == .dirty { draft.tags.removeAll { DiaperDetail.textures.contains($0) || DiaperDetail.colors.contains($0) } }
            return
        }
        if kind == .dry {
            draft.tags.removeAll { $0 == DiaperKind.wet.rawValue || $0 == DiaperKind.dirty.rawValue }
            draft.tags.removeAll { DiaperDetail.textures.contains($0) || DiaperDetail.colors.contains($0) }
        } else {
            draft.tags.removeAll { $0 == DiaperKind.dry.rawValue }
        }
        draft.tags.append(kind.rawValue)
    }

    private func detailBinding(_ group: [String]) -> Binding<[String]> {
        $draft.tags[subset: group]
    }
}
