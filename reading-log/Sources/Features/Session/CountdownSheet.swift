import SwiftUI

/// Hours and minutes for the countdown, on two wheels. "No countdown" clears it.
struct CountdownSheet: View {
    /// Seconds to count down, or nil to clear.
    let onDone: (TimeInterval?) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var hours = 0
    @State private var minutes = 20

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            SheetHeader(title: "Countdown", symbol: "timer") { dismiss() }
            HStack(spacing: 0) {
                Picker("Hours", selection: $hours) {
                    ForEach(0..<6, id: \.self) { Text("\($0) hour\($0 == 1 ? "" : "s")").tag($0) }
                }
                Picker("Minutes", selection: $minutes) {
                    ForEach(0..<60, id: \.self) { Text("\($0) min").tag($0) }
                }
            }
            .pickerStyle(.wheel)
            .padding(.horizontal, Theme.Spacing.gutter)
            Spacer(minLength: 0)
            VStack(spacing: Theme.Spacing.xs) {
                PrimaryButton(title: "Done", isEnabled: hours + minutes > 0) {
                    onDone(TimeInterval(hours * 3600 + minutes * 60))
                    dismiss()
                }
                LinkButton(title: "No countdown") {
                    onDone(nil)
                    dismiss()
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.xs)
        }
        .background(Theme.surface.ignoresSafeArea())
        .presentationDetents([.fraction(0.62)])
        .presentationDragIndicator(.visible)
        .dynamicTypeSize(...Theme.typeLimit)
        .sensoryFeedback(.selection, trigger: hours)
        .sensoryFeedback(.selection, trigger: minutes)
    }
}
