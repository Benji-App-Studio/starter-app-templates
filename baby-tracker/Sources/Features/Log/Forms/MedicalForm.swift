import SwiftUI

/// Baby's medical entry (time, temperature, medicine) and the parent's Health entry (adds symptoms).
struct MedicalForm: View {
    @Bindable var draft: LogDraft
    var showsSymptoms = false

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            FormGroup {
                DateRow(label: "Time", date: $draft.start)
                TemperatureRow(celsius: $draft.temperatureC)
            }
            if showsSymptoms {
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    SectionLabel(text: "Symptoms")
                    ChipGroup(options: HealthConfig.symptoms, selection: $draft.tags)
                }
            }
            MedicationList(medications: $draft.medications)
        }
    }
}
