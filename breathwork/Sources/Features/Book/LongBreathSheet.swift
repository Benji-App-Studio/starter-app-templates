import SwiftData
import SwiftUI

/// The long breath out again, from the book. The time is kept only when you say so.
struct LongBreathSheet: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var measure = LongBreath()
    @State private var isKept = false

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            HStack {
                Spacer()
                SheetCloseButton { dismiss() }
            }
            LongBreathInstrument(measure: measure, paper: .waves)
                .frame(minHeight: 90, maxHeight: 220)
            LongBreathPanel(measure: measure)
                .layoutPriority(1)
            Spacer(minLength: 0)
            if measure.step == .done {
                PrimaryButton(title: "Keep it") {
                    guard !isKept else { return }
                    isKept = true
                    context.insert(BreathTest(date: .now, seconds: measure.seconds))
                    try? context.save()
                    dismiss()
                }
                Button("Try again") { measure.begin() }
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                    .frame(minWidth: 120, minHeight: Theme.Size.tap)
            } else if measure.step == .ready {
                PrimaryButton(title: "Begin") { measure.begin() }
            } else if measure.step != .breatheIn {
                LongBreathPad(measure: measure)
            }
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.vertical, Theme.Spacing.md)
        .presentationBackground(Theme.page)
        .dynamicTypeSize(...Theme.pageTypeLimit)
        .interactiveDismissDisabled(measure.step == .out)
    }
}
