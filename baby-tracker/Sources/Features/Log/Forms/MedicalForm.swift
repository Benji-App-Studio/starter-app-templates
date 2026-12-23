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
            ValueRow(label: "Medication", value: draft.medications.isEmpty ? nil : "Edit") { pickingMedication = true }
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
            PickList(title: draft.kind.title, tint: draft.kind.tint, addPrompt: "Add Symptom", section: "Symptoms",
                     items: HealthConfig.symptoms.map { PickItem(name: $0) }, selection: $draft.tags)
        }
        .navigationDestination(isPresented: $pickingMedication) {
            PickList(title: draft.kind.title, tint: draft.kind.tint, addPrompt: "Add Medication", section: "Medications",
                     items: HealthConfig.commonMedicines.map { PickItem(name: $0) }, selection: medicationNames)
        }
    }

    /// Picked medicine names, kept in step with the doses (a medicine keeps its dose while it stays picked).
    private var medicationNames: Binding<[String]> {
        Binding {
            draft.medications.map(\.name)
        } set: { names in
            draft.medications.removeAll { !names.contains($0.name) }
            for name in names where !draft.medications.contains(where: { $0.name == name }) {
                draft.medications.append(MedicationDose(name: name, dose: ""))
            }
        }
    }
}
