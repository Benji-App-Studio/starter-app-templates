import SwiftUI

/// Seven days under the month on one card. The chosen day stands on the accent, today has a ring, and
/// days with entries a dot. Swipe or use the arrows to move by a week.
struct WeekStrip: View {
    @Binding var selection: Date
    let today: Date
    let marked: Set<Date>
    /// True above the 24-hour grid, which has a column of hour labels on the left.
    let alignsToGrid: Bool
    @Namespace private var field

    static func week(containing day: Date) -> [Date] {
        let calendar = Calendar.current
        let start = calendar.dateInterval(of: .weekOfYear, for: day)?.start ?? calendar.startOfDay(for: day)
        return (0..<7).compactMap { calendar.date(byAdding: .day, value: $0, to: start) }
    }

    var body: some View {
        let week = Self.week(containing: selection)
        let isLatest = week.last.map { $0 >= today } ?? true
        VStack(spacing: Theme.Spacing.xxs) {
            HStack(spacing: 0) {
                Text(selection.formatted(.dateTime.month(.wide).year()))
                    .font(Theme.Typeface.rowLabel)
                    .foregroundStyle(Theme.ink)
                    .contentTransition(.numericText())
                Spacer()
                if selection != today {
                    Button("Today") { selection = today }
                        .font(Theme.Typeface.callout.weight(.medium))
                        .foregroundStyle(Theme.accent)
                        .frame(minHeight: Theme.Size.minTap)
                        .padding(.trailing, Theme.Spacing.xs)
                }
                arrow("Previous week", "chevron.left") { shift(-7) }
                arrow("Next week", "chevron.right") { shift(7) }
                    .disabled(isLatest)
                    .opacity(isLatest ? 0.3 : 1)
            }
            .padding(.leading, Theme.Spacing.lg)
            .padding(.trailing, Theme.Spacing.xs)
            HStack(spacing: 0) {
                if alignsToGrid { Color.clear.frame(width: WeekGrid.labelWidth, height: 1) }
                ForEach(week, id: \.self) { dayButton($0) }
            }
            .padding(.horizontal, alignsToGrid ? 0 : Theme.Spacing.xs)
        }
        .padding(.top, Theme.Spacing.xs)
        .padding(.bottom, Theme.Spacing.sm)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
        .animation(Motion.card, value: selection)
        .contentShape(.rect)
        .gesture(
            DragGesture(minimumDistance: 30).onEnded { value in
                guard abs(value.translation.width) > max(60, abs(value.translation.height)) else { return }
                if value.translation.width > 0 { shift(-7) } else if !isLatest { shift(7) }
            }
        )
        .dynamicTypeSize(...Theme.Typeface.limit)
    }

    private func arrow(_ label: String, _ symbol: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(label, systemImage: symbol)
                .labelStyle(.iconOnly)
                .font(.footnote.weight(.semibold))
                .foregroundStyle(Theme.ink)
                .frame(width: Theme.Size.minTap, height: Theme.Size.minTap)
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
    }

    private func dayButton(_ day: Date) -> some View {
        let isOn = Calendar.current.isDate(day, inSameDayAs: selection), isFuture = day > today
        return Button { selection = day } label: {
            VStack(spacing: Theme.Spacing.xs) {
                Text(day.formatted(.dateTime.weekday(.narrow)))
                    .font(Theme.Typeface.micro.weight(.medium))
                    .foregroundStyle(Theme.secondary)
                Text(day.formatted(.dateTime.day()))
                    .font(Theme.Typeface.headline.weight(.medium).monospacedDigit())
                    .foregroundStyle(isOn ? Theme.onAccent : Theme.ink)
                    .frame(width: Theme.Size.day, height: Theme.Size.day)
                    .background {
                        if isOn {
                            Circle().fill(Theme.accent)
                                .matchedGeometryEffect(id: "field", in: field)
                                .transition(.identity)
                        } else if day == today {
                            Circle().strokeBorder(Theme.accent, lineWidth: 1.5)
                        }
                    }
                Circle()
                    .fill(marked.contains(day) ? Theme.apricot : .clear)
                    .frame(width: 5, height: 5)
            }
            .frame(maxWidth: .infinity)
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .disabled(isFuture)
        .opacity(isFuture ? 0.35 : 1)
        .accessibilityLabel(day.formatted(date: .complete, time: .omitted))
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }

    private func shift(_ days: Int) {
        guard let moved = Calendar.current.date(byAdding: .day, value: days, to: selection) else { return }
        selection = min(moved, today)
    }
}
