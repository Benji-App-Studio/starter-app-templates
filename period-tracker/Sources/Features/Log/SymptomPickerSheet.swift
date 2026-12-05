import SwiftUI

/// "Add symptoms": every symptom in groups, each with four stars.
struct SymptomPickerSheet: View {
    @Bindable var log: DayLog
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                    Text("Tap the stars to say how strong it is. Tap again to remove.")
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.muted)
                    ForEach(CycleConfig.symptomGroups) { group in
                        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                            Text(group.title)
                                .font(Theme.Typeface.headline)
                                .foregroundStyle(Theme.ink)
                                .accessibilityAddTraits(.isHeader)
                            ForEach(group.symptoms) { symptom in
                                SymptomRow(symptom: symptom, level: log.level(of: symptom.id)) { level in
                                    log.setLevel(level, for: symptom.id)
                                }
                            }
                        }
                        .card()
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.section)
            }
            .background(Theme.background)
            .navigationTitle("Symptoms")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .fontWeight(.semibold)
                }
            }
        }
    }
}
