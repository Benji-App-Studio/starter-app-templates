import SwiftUI

/// The check-in time as four keys, two to a row (one at accessibility sizes): the default
/// reminder time for new habits.
struct CheckinKeys: View {
    @Binding var selection: String

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        let columns = Array(
            repeating: GridItem(.flexible(), spacing: Theme.Spacing.sm),
            count: dynamicTypeSize.isAccessibilitySize ? 1 : 2
        )
        LazyVGrid(columns: columns, spacing: Theme.Spacing.sm) {
            ForEach(HabitStarters.checkinTimes) { time in
                SettingsChoiceKey(
                    label: time.label,
                    detail: time.formatted,
                    symbol: time.symbol,
                    isSelected: selection == time.id
                ) {
                    selection = time.id
                }
            }
        }
        .sensoryFeedback(.selection, trigger: selection)
    }
}
