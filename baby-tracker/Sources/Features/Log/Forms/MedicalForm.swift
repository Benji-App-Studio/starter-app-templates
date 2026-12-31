import SwiftUI

/// Baby's medical entry (time, temperature, medicine) and the parent's Health entry (adds symptoms).
/// Symptoms and medicines are picked on lists pushed inside the sheet and listed here, removable.
struct MedicalForm: View {
    @Bindable var draft: LogDraft
    var showsSymptoms = false
    @State private var pickingSymptoms = false
    @State private var pickingMedication = false

    var body: some View {
        FormGroup {
            LogDateRow(label: "Time", date: $draft.start)
            TemperatureRow(celsius: $draft.temperatureC)
            if showsSymptoms {
                ValueRow(label: "Symptoms", value: draft.tags.isEmpty ? nil : "Edit") { pickingSymptoms = true }
                ForEach(draft.tags, id: \.self) { symptom in
                    RemovableRow(title: symptom) { draft.tags.removeAll { $0 == symptom } }
                }
            }
            ValueRow(label: "Medicine", value: draft.medications.isEmpty ? nil : "Edit") { pickingMedication = true }
            ForEach(draft.medications) { dose in
                RemovableRow(title: dose.name) {
                    draft.medications.removeAll { $0.id == dose.id }
                } trailing: {
                    TextField("", text: $draft.medications[id: dose.id, fallback: dose].dose,
                              prompt: Text("Add dose").foregroundStyle(Theme.ink))
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.secondary)
                        .multilineTextAlignment(.trailing)
                        .frame(maxWidth: 140)
                        .accessibilityLabel("\(dose.name) dose")
                }
            }
        }
        .animation(Motion.card, value: draft.medications)
        .animation(Motion.card, value: draft.tags)
        .navigationDestination(isPresented: $pickingSymptoms) {
            PickList(title: draft.kind.title, addPrompt: "Add symptom", section: "Symptoms",
                     items: HealthConfig.symptoms.map { PickItem(name: $0) }, selection: $draft.tags)
        }
        .navigationDestination(isPresented: $pickingMedication) {
            PickList(title: draft.kind.title, addPrompt: "Add medicine", section: "Medicines",
                     items: HealthConfig.commonMedicines.map { PickItem(name: $0) }, selection: $draft.medicineNames)
        }
    }
}
