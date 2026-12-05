import SwiftData
import SwiftUI

/// Add a walk by hand, or edit one: name, start time, and duration and distance on wheels.
struct WalkEditor: View {
    let walk: Walk?

    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @State private var name = "Morning walk"
    @State private var startedAt = Date.now.addingTimeInterval(-1800)
    @State private var minutes = 30
    /// Tenths of a kilometre or mile.
    @State private var tenths = 20
    @State private var saved = 0

    private var trimmed: String { name.trimmingCharacters(in: .whitespaces) }
    private var unitMeters: Double { model.usesKilometres ? 1000 : 1609.344 }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Name", text: $name)
                    DatePicker("Start", selection: $startedAt, in: ...Date.now)
                }
                Section("Duration and distance") {
                    HStack(spacing: 0) {
                        Picker("Minutes", selection: $minutes) {
                            ForEach(Array(stride(from: 5, through: 300, by: 5)), id: \.self) { Text("\($0) min").tag($0) }
                        }
                        Picker("Distance", selection: $tenths) {
                            ForEach(0...300, id: \.self) { value in
                                Text("\((Double(value) / 10).formatted(.number.precision(.fractionLength(1)))) \(model.usesKilometres ? "km" : "mi")")
                                    .tag(value)
                            }
                        }
                    }
                    .pickerStyle(.wheel)
                    .frame(height: Theme.Size.chart)
                }
            }
            .scrollContentBackground(.hidden)
            .background(Theme.background)
            .navigationTitle(walk == nil ? "Add walking" : "Edit walk")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", action: save).disabled(trimmed.isEmpty)
                }
            }
            .onAppear(perform: load)
        }
        .tint(Theme.accent)
        .sensoryFeedback(.success, trigger: saved)
    }

    private func load() {
        guard let walk else { return }
        name = walk.name
        startedAt = walk.startedAt
        minutes = max(5, (walk.seconds / 60 + 2) / 5 * 5)
        tenths = Int((walk.meters / unitMeters * 10).rounded())
    }

    private func save() {
        let meters = Double(tenths) / 10 * unitMeters
        if let walk {
            walk.name = trimmed
            walk.startedAt = startedAt
            walk.seconds = minutes * 60
            walk.meters = meters
        } else {
            context.insert(Walk(name: trimmed, startedAt: startedAt, seconds: minutes * 60, meters: meters))
        }
        saved += 1
        dismiss()
    }
}
