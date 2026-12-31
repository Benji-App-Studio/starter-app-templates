import SwiftUI

/// The days with study, month by month. Months slide past each other. The arrows turn them:
/// a swipe would be taken by the system as "back".
struct MonthCalendar: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let streak: Streak
    @State private var month = Calendar.current.dateInterval(of: .month, for: .now)?.start ?? .now
    @State private var isForward = true

    private let calendar = Calendar.current

    private var isThisMonth: Bool { calendar.isDate(month, equalTo: .now, toGranularity: .month) }

    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
            HStack {
                arrow("Previous month", symbol: "chevron.left", by: -1)
                Spacer()
                VStack(spacing: 0) {
                    Text(month.formatted(.dateTime.month(.wide).year()))
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.ink)
                    Text(activeDays == 1 ? "1 day with study" : "\(activeDays) days with study")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                }
                .contentTransition(.opacity)
                Spacer()
                arrow("Next month", symbol: "chevron.right", by: 1)
                    .disabled(isThisMonth)
                    .opacity(isThisMonth ? 0.3 : 1)
            }
            weekdays
            ZStack(alignment: .top) {
                MonthGrid(month: month, streak: streak)
                    .id(month)
                    .transition(reduceMotion ? AnyTransition.opacity
                        : .asymmetric(insertion: .move(edge: isForward ? .trailing : .leading), removal: .move(edge: isForward ? .leading : .trailing)))
            }
            .frame(maxWidth: .infinity)
            .clipped()
        }
        // Fixed day cells: past this size the numbers would not fit their places.
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        .haptic(.selection, trigger: month)
    }

    private var weekdays: some View {
        let symbols = calendar.veryShortWeekdaySymbols
        let first = calendar.firstWeekday - 1
        return HStack(spacing: 0) {
            ForEach(0..<7, id: \.self) { index in
                Text(symbols[(index + first) % 7])
                    .font(Theme.Typeface.caption.weight(.semibold))
                    .foregroundStyle(Theme.secondary)
                    .frame(maxWidth: .infinity)
            }
        }
        .accessibilityHidden(true)
    }

    private func arrow(_ title: String, symbol: String, by value: Int) -> some View {
        Button { shift(value) } label: {
            Label(title, systemImage: symbol)
                .labelStyle(.iconOnly)
                .font(.system(size: 17, weight: .bold))
                .foregroundStyle(Theme.accent)
                .frame(width: Theme.Size.tap, height: Theme.Size.tap)
                .contentShape(.rect)
        }
    }

    private var activeDays: Int {
        streak.activeDays.count { calendar.isDate($0, equalTo: month, toGranularity: .month) }
    }

    private func shift(_ value: Int) {
        guard let next = calendar.date(byAdding: .month, value: value, to: month) else { return }
        isForward = value > 0
        Task {
            // The month that leaves learns its way first.
            try? await Task.sleep(for: Motion.frame)
            withAnimation(Motion.tab) { month = next }
        }
    }
}
