import SwiftUI

/// Medicines given, each with a dose. "Add Medication" offers common generic names or a typed one.
struct MedicationList: View {
    @Binding var medications: [MedicationDose]
    @State private var naming = false
    @State private var newName = ""
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            SectionLabel(text: "Medication")
            ForEach(medications) { dose in
                HStack(spacing: Theme.Spacing.sm) {
                    Image(systemName: "pills")
                        .foregroundStyle(Theme.accent)
                    Text(dose.name)
                        .foregroundStyle(Theme.ink)
                    Spacer()
                    TextField("Add dose", text: $medications[id: dose.id, fallback: dose].dose)
                        .multilineTextAlignment(.trailing)
                        .frame(maxWidth: 120)
                    Button {
                        withAnimation(Motion.card) { medications.removeAll { $0.id == dose.id } }
                    } label: {
                        Image(systemName: "minus.circle.fill")
                            .foregroundStyle(Theme.muted)
                            .frame(width: Theme.Size.minTap, height: Theme.Size.minTap)
                    }
                    .accessibilityLabel("Remove \(dose.name)")
                }
                .padding(.leading, Theme.Spacing.md)
                .frame(minHeight: 52)
                .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
                .transition(Motion.rowTransition(reduceMotion: reduceMotion))
            }
            Menu {
                ForEach(HealthConfig.commonMedicines, id: \.self) { name in
                    Button(name) { add(name) }
                }
                Divider()
                Button("Other…", systemImage: "pencil") { naming = true }
            } label: {
                Label("Add Medication", systemImage: "plus")
                    .font(Theme.Typeface.callout.weight(.semibold))
                    .foregroundStyle(Theme.accent)
                    .frame(minHeight: Theme.Size.minTap)
            }
        }
        .alert("Add Medication", isPresented: $naming) {
            TextField("Name", text: $newName)
            Button("Cancel", role: .cancel) { newName = "" }
            Button("Add") {
                add(newName)
                newName = ""
            }
        }
    }

    private func add(_ name: String) {
        let trimmed = name.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }
        withAnimation(Motion.card) { medications.append(MedicationDose(name: trimmed, dose: "")) }
    }
}
