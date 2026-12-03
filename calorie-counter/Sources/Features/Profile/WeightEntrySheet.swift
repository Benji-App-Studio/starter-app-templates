import SwiftData
import SwiftUI

/// Add a weigh-in: a date and a value in the person's units.
struct WeightEntrySheet: View {
    let imperial: Bool
    let initial: Double
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @State private var date = Date.now
    @State private var value = ""

    var body: some View {
        NavigationStack {
            Form {
                DatePicker("Date", selection: $date, in: ...Date.now, displayedComponents: .date)
                HStack {
                    TextField("Weight", text: $value)
                        .keyboardType(.decimalPad)
                    Text(imperial ? "lb" : "kg").foregroundStyle(Theme.muted)
                }
            }
            .navigationTitle("Add a weight entry")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Theme.mint, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        guard let number = Double(value.replacingOccurrences(of: ",", with: ".")) else { return }
                        context.insert(WeightEntry(date: date, kg: imperial ? number / Units.poundsPerKilo : number))
                        dismiss()
                    }
                    .disabled(Double(value.replacingOccurrences(of: ",", with: ".")) == nil)
                }
            }
            .onAppear {
                value = (imperial ? initial * Units.poundsPerKilo : initial).formatted(.number.precision(.fractionLength(1)))
            }
        }
        .presentationDetents([.medium])
    }
}
