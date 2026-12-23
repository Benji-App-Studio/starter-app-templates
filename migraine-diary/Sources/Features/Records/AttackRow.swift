import SwiftUI

/// One record in a list: pain badge, date and length, and what was taken. Opens the record.
struct AttackRow: View {
    let attack: Attack
    @Environment(AppModel.self) private var model

    var body: some View {
        Button {
            model.startLog(LogRequest(attackID: attack.id, showSummary: attack.resumeStep == nil))
        } label: {
            HStack(spacing: Theme.Spacing.md) {
                PainBadge(pain: attack.pain)
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text(attack.start, format: .dateTime.weekday(.abbreviated).day().month(.abbreviated).hour().minute())
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.ink)
                    HStack(spacing: Theme.Spacing.xs) {
                        if attack.isOngoing {
                            StatusPill(text: "Still going", color: Theme.warm)
                        } else {
                            Text(DurationText.short(attack.duration()))
                        }
                        if attack.resumeStep != nil {
                            StatusPill(text: "Unfinished", color: Theme.muted)
                        }
                    }
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
                    if !attack.medications.isEmpty {
                        Label(attack.medications.map(\.item.name).joined(separator: ", "), systemImage: "pills")
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.muted)
                            .lineLimit(1)
                    }
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right")
                    .font(Theme.Typeface.caption.weight(.semibold))
                    .foregroundStyle(Theme.faint)
            }
            .card(padding: Theme.Spacing.sm)
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityElement(children: .combine)
    }
}
