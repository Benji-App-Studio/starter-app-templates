import SwiftUI

/// Everything recorded: the time and pain on one card at the top, then a card per step with the
/// pictures of what was picked. Tap a card to change it. Below: duplicate, delete and
/// the screens to track.
struct LogSummaryView: View {
    let draft: LogDraft
    let onEdit: (LogStep) -> Void
    let onDelete: () -> Void
    let onDuplicate: () -> Void
    let onChooseScreens: () -> Void

    @Environment(AppModel.self) private var model

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                HStack(alignment: .center, spacing: Theme.Spacing.md) {
                    Image(decorative: "pose-thumbs")
                        .resizable()
                        .scaledToFit()
                        .frame(width: Theme.Size.smallArt, height: Theme.Size.smallArt)
                    VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                        Text(draft.isNew ? "Nicely done" : "Your record")
                            .font(Theme.Typeface.title2)
                            .foregroundStyle(Theme.ink)
                        Text("Check it over, then save. You can change it anytime.")
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.muted)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .padding(.bottom, Theme.Spacing.xs)
                SummaryHero(start: draft.start, end: draft.end, pain: draft.pain,
                            onEditTime: { onEdit(.time) }, onEditPain: { onEdit(.pain) })
                ForEach(model.visibleSteps.filter { $0 != .time && $0 != .pain }) { step in
                    SummaryRow(step: step, value: value(for: step), items: items(for: step)) {
                        onEdit(step)
                    }
                }
                actions
                    .padding(.top, Theme.Spacing.md)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.md)
        }
    }

    private var actions: some View {
        VStack(spacing: 0) {
            actionRow("Choose what you track", "slider.horizontal.3", Theme.ink, onChooseScreens)
            Divider().overlay(Theme.hairline)
            if !draft.isNew {
                actionRow("Duplicate as a new record", "plus.square.on.square", Theme.ink, onDuplicate)
                Divider().overlay(Theme.hairline)
            }
            actionRow(draft.isNew ? "Discard this record" : "Delete this record", "trash", Theme.negative, onDelete)
        }
        .padding(.horizontal, Theme.Spacing.md)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
    }

    private func actionRow(_ title: String, _ symbol: String, _ color: Color, _ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(title, systemImage: symbol)
                .font(Theme.Typeface.callout.weight(.semibold))
                .foregroundStyle(color)
                .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget + Theme.Spacing.xs, alignment: .leading)
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
    }

    /// The picked items of a grid step, for their pictures.
    private func items(for step: LogStep) -> [ItemRef] {
        switch step {
        case .symptoms: draft.symptoms
        case .triggers: draft.triggers
        case .medication: draft.medications.map(\.item)
        case .reliefs: draft.reliefs.map(\.item)
        default: []
        }
    }

    private func value(for step: LogStep) -> String {
        switch step {
        case .time: RecordText.time(start: draft.start, end: draft.end)
        case .pain: RecordText.pain(draft.pain)
        case .location: RecordText.zones(PainZone.allCases.filter(draft.zones.contains))
        case .symptoms: RecordText.items(draft.symptoms, none: draft.answeredNone.contains(.symptom), kind: .symptom)
        case .triggers: RecordText.items(draft.triggers, none: draft.answeredNone.contains(.trigger), kind: .trigger)
        case .medication: RecordText.medications(draft.medications, none: draft.answeredNone.contains(.medication))
        case .reliefs: RecordText.reliefs(draft.reliefs, none: draft.answeredNone.contains(.relief))
        case .notes: draft.notes.isEmpty ? "No notes" : draft.notes
        }
    }
}
