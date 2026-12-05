import SwiftUI

/// Hours, minutes and seconds wheels for correcting a timer by hand.
struct DurationSheet: View {
    let title: String
    let seconds: Int
    var showsHours = false
    let save: (Int) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var h = 0
    @State private var m = 0
    @State private var s = 0

    var body: some View {
        NavigationStack {
            HStack(spacing: 0) {
                if showsHours { wheel($h, range: 0..<24, unit: "h") }
                wheel($m, range: 0..<(showsHours ? 60 : 180), unit: "m")
                wheel($s, range: 0..<60, unit: "s")
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        save(h * 3600 + m * 60 + s)
                        dismiss()
                    }
                }
            }
        }
        .presentationDetents([.height(300)])
        .onAppear {
            h = showsHours ? seconds / 3600 : 0
            m = showsHours ? (seconds % 3600) / 60 : seconds / 60
            s = seconds % 60
        }
    }

    private func wheel(_ value: Binding<Int>, range: Range<Int>, unit: String) -> some View {
        Picker(unit, selection: value) {
            ForEach(range, id: \.self) { Text("\($0) \(unit)").tag($0) }
        }
        .pickerStyle(.wheel)
        .frame(maxWidth: .infinity)
    }
}
