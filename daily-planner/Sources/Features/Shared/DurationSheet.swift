import SwiftUI

/// "Need a different duration?": hours and minutes wheels.
struct DurationSheet: View {
    @Binding var duration: Int
    @Environment(\.dismiss) private var dismiss
    @State private var hours = 0
    @State private var minutes = 0

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            Text("How long?")
                .font(Theme.Typeface.title3)
                .foregroundStyle(Theme.ink)
            HStack(spacing: 0) {
                Picker("Hours", selection: $hours) {
                    ForEach(0..<13) { Text("\($0) hr").tag($0) }
                }
                Picker("Minutes", selection: $minutes) {
                    ForEach(Array(stride(from: 0, through: 55, by: 5)), id: \.self) { Text("\($0) min").tag($0) }
                }
            }
            .pickerStyle(.wheel)
            PrimaryButton(title: "Set \(DurationText.long(max(hours * 60 + minutes, 1)))") {
                duration = max(hours * 60 + minutes, 1)
                dismiss()
            }
        }
        .padding(Theme.Spacing.gutter)
        .presentationDetents([.height(380)])
        .onAppear {
            hours = duration / 60
            minutes = (duration % 60) / 5 * 5
        }
    }
}
