import SwiftUI

/// The date and the vaccines given that day.
struct VaccineForm: View {
    @Bindable var draft: LogDraft

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            FormGroup { DateRow(label: "Date", date: $draft.start, components: .date) }
            VStack(spacing: 0) {
                ForEach(HealthConfig.vaccines, id: \.short) { vaccine in
                    let isOn = draft.tags.contains(vaccine.short)
                    Button {
                        if isOn { draft.tags.removeAll { $0 == vaccine.short } } else { draft.tags.append(vaccine.short) }
                    } label: {
                        HStack(spacing: Theme.Spacing.sm) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(vaccine.short).font(Theme.Typeface.headline).foregroundStyle(Theme.ink)
                                Text(vaccine.name).font(Theme.Typeface.caption).foregroundStyle(Theme.secondary)
                            }
                            Spacer()
                            Image(systemName: isOn ? "checkmark.circle.fill" : "plus.circle")
                                .font(.title2)
                                .foregroundStyle(isOn ? Theme.accent : Theme.muted)
                                .contentTransition(.symbolEffect(.replace))
                        }
                        .padding(.horizontal, Theme.Spacing.md)
                        .frame(minHeight: 58)
                        .contentShape(.rect)
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(isOn ? .isSelected : [])
                    if vaccine.short != HealthConfig.vaccines.last?.short {
                        Divider().overlay(Theme.hairline).padding(.leading, Theme.Spacing.md)
                    }
                }
            }
            .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
            .sensoryFeedback(.selection, trigger: draft.tags)
            Text("Follow the schedule your pediatrician gives you.")
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.muted)
        }
    }
}
