import SwiftUI

/// The hours the reminder can come at, the current one ticked.
struct HourList: View {
    let current: Int
    /// True while a pick is being saved; the list ignores further taps.
    let isWorking: Bool
    let onChoose: (Int) -> Void

    var body: some View {
        List(JournalConfig.reminderHourChoices, id: \.self) { hour in
            Button {
                onChoose(hour)
            } label: {
                HStack {
                    Text(DayKey.hour(hour))
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.ink)
                        .monospacedDigit()
                    Spacer()
                    if hour == current {
                        Image(systemName: "checkmark")
                            .font(Theme.Typeface.label)
                            .foregroundStyle(Theme.accent)
                            .accessibilityHidden(true)
                    }
                }
                .frame(minHeight: Theme.Size.tapTarget)
                .contentShape(.rect)
            }
            .disabled(isWorking)
            .accessibilityAddTraits(hour == current ? .isSelected : [])
            .listRowBackground(Theme.lifted)
        }
        .scrollContentBackground(.hidden)
        .background(Theme.paper)
        .sensoryFeedback(.selection, trigger: current)
    }
}
