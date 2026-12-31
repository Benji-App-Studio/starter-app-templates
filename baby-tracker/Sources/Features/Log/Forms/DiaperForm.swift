import SwiftUI

/// Time, wet / dirty / dry, texture and color for dirty diapers, blowout and rash.
struct DiaperForm: View {
    @Bindable var draft: LogDraft
    @State private var showsDetail = true

    private var isDirty: Bool { draft.tags.contains(DiaperKind.dirty.rawValue) }

    var body: some View {
        FormGroup {
            LogDateRow(label: "Time", date: $draft.start)
            HStack(alignment: .top, spacing: Theme.Spacing.md) {
                ForEach(DiaperKind.allCases) { kind in
                    ChoiceCircle(title: kind.title, icon: kind.icon, isOn: draft.tags.contains(kind.rawValue)) { toggle(kind) }
                        .frame(maxWidth: .infinity)
                }
            }
            .formBlock()
            .sensoryFeedback(.selection, trigger: draft.tags)

            if isDirty {
                VStack(spacing: 0) {
                    Button {
                        withAnimation(Motion.card) { showsDetail.toggle() }
                    } label: {
                        FormRow(label: "Texture and color") {
                            Image(systemName: "chevron.down")
                                .font(.footnote.weight(.medium))
                                .foregroundStyle(Theme.ink)
                                .rotationEffect(.degrees(showsDetail ? 180 : 0))
                        }
                        .contentShape(.rect)
                    }
                    .buttonStyle(PressStyle())
                    .accessibilityValue(showsDetail ? "Open" : "Closed")
                    if showsDetail {
                        VStack(spacing: Theme.Spacing.md) {
                            swatches(DiaperDetail.textures) { SwatchChoice(title: $0, isOn: $1, face: .art(DiaperSwatch.art($0)), action: $2) }
                            swatches(DiaperDetail.colors) { SwatchChoice(title: $0, isOn: $1, face: .color(DiaperSwatch.color($0)), action: $2) }
                        }
                        .padding(.horizontal, Theme.Spacing.sm)
                        .padding(.bottom, Theme.Spacing.lg)
                        .transition(Unfold())
                    }
                }
                .clipped()
                .transition(Unfold())
            }

            ToggleRow(label: "Blowout", isOn: $draft.flagA)
            ToggleRow(label: "Diaper rash", isOn: $draft.flagB)
        }
        .animation(Motion.card, value: isDirty)
    }

    /// One row of single-choice swatches backed by the tags in `group`.
    private func swatches(_ group: [String], swatch: @escaping (String, Bool, @escaping () -> Void) -> SwatchChoice) -> some View {
        HStack(alignment: .top, spacing: 0) {
            ForEach(group, id: \.self) { name in
                let isOn = draft.tags.contains(name)
                swatch(name, isOn) {
                    draft.tags[subset: group] = isOn ? [] : [name]
                }
            }
        }
        .sensoryFeedback(.selection, trigger: draft.tags[subset: group])
    }

    /// Dry means neither wet nor dirty, so it clears them and they clear it.
    private func toggle(_ kind: DiaperKind) {
        if let index = draft.tags.firstIndex(of: kind.rawValue) {
            draft.tags.remove(at: index)
            if kind == .dirty { clearDetail() }
            return
        }
        if kind == .dry {
            draft.tags.removeAll { $0 == DiaperKind.wet.rawValue || $0 == DiaperKind.dirty.rawValue }
            clearDetail()
        } else {
            draft.tags.removeAll { $0 == DiaperKind.dry.rawValue }
        }
        draft.tags.append(kind.rawValue)
    }

    private func clearDetail() {
        draft.tags.removeAll { DiaperDetail.textures.contains($0) || DiaperDetail.colors.contains($0) }
    }
}
