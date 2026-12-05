import SwiftUI

/// Previous and next week. The next arrow is off in the current week; moving forward never lands
/// on a day after today.
struct WeekArrows: View {
    @Binding var selected: Date

    private let calendar = Calendar.current
    private var today: Date { calendar.startOfDay(for: .now) }
    private var isCurrentWeek: Bool { calendar.isDate(selected, equalTo: today, toGranularity: .weekOfYear) }

    var body: some View {
        HStack(spacing: 0) {
            arrow("chevron.left", "Previous week") { shift(-7) }
            arrow("chevron.right", "Next week") { shift(7) }
                .disabled(isCurrentWeek)
        }
    }

    private func arrow(_ symbol: String, _ label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.body.weight(.semibold))
                .foregroundStyle(Theme.ink)
                .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(label)
    }

    private func shift(_ value: Int) {
        guard let moved = calendar.date(byAdding: .day, value: value, to: selected) else { return }
        selected = min(moved, today)
    }
}
