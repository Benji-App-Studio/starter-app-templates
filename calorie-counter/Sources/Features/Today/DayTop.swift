import SwiftUI

/// Above the plate: the day, the row of days logged, and the week as seven small donuts.
struct DayTop: View {
    static let height: CGFloat = 116

    let day: Int
    let today: Int
    let streak: Int
    /// The share eaten for each day of the week that is shown.
    let week: [(day: Int, eaten: Double)]
    let onDay: (Int) -> Void
    @State private var picksDate = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var title: String { DayKey.title(for: day, today: today) }

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: Theme.Spacing.xs) {
                Button { picksDate = true } label: {
                    HStack(spacing: 6) {
                        Text(title)
                            .font(Theme.Typeface.title)
                            .id(title)
                            .transition(Motion.turn(forward: true, reduceMotion: reduceMotion))
                        Image(systemName: "chevron.down").font(.system(.footnote, design: .rounded).weight(.heavy))
                    }
                    .foregroundStyle(Theme.ink)
                    .frame(height: 48)
                    .contentShape(.rect)
                }
                .buttonStyle(.press)
                .accessibilityHint("Opens the calendar")
                Spacer(minLength: 0)
                if day != today {
                    Button("Today") { onDay(today) }.buttonStyle(.strongChip)
                } else if streak > 0 {
                    Label(streak.counted("day"), systemImage: "leaf.fill")
                        .font(Theme.Typeface.calloutStrong)
                        .foregroundStyle(Theme.ink)
                        .padding(.horizontal, Theme.Spacing.sm)
                        .frame(height: 34)
                        .background(Theme.card, in: .capsule)
                        .accessibilityLabel("\(streak.counted("day")) in a row")
                }
            }
            .frame(height: 48)
            HStack(spacing: 0) {
                ForEach(week, id: \.day) { entry in dayButton(entry.day, entry.eaten) }
            }
            .frame(height: 68)
        }
        .frame(height: Self.height)
        .padding(.horizontal, Theme.Spacing.gutter)
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        .sheet(isPresented: $picksDate) { DatePickSheet(day: day, today: today, onDay: onDay) }
    }

    private func dayButton(_ key: Int, _ eaten: Double) -> some View {
        let date = DayKey.date(for: key)
        let isFuture = key > today
        return Button { onDay(key) } label: {
            VStack(spacing: 3) {
                Text(date, format: .dateTime.weekday(.narrow))
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(key == day ? Theme.onButton : Theme.body)
                    .frame(width: 20, height: 20)
                    .background(key == day ? Theme.button : .clear, in: .circle)
                MiniDonut(eaten: isFuture ? 0 : eaten, size: 34)
                    .opacity(isFuture ? 0.35 : 1)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .contentShape(.rect)
        }
        .buttonStyle(.press)
        .disabled(isFuture)
        .accessibilityLabel(date.formatted(.dateTime.weekday(.wide).month().day()))
        .accessibilityValue(isFuture ? "" : "\(Int((eaten * 100).rounded())) percent eaten")
        .accessibilityAddTraits(key == day ? .isSelected : [])
    }
}

/// The calendar for days that are further back.
private struct DatePickSheet: View {
    let today: Int
    let onDay: (Int) -> Void
    @State private var date: Date
    @Environment(\.dismiss) private var dismiss

    init(day: Int, today: Int, onDay: @escaping (Int) -> Void) {
        self.today = today
        self.onDay = onDay
        _date = State(initialValue: DayKey.date(for: day))
    }

    var body: some View {
        DatePicker("Day", selection: $date, in: ...DayKey.date(for: today), displayedComponents: .date)
            .datePickerStyle(.graphical)
            .tint(Theme.accentInk)
            .padding(Theme.Spacing.md)
            .frame(maxHeight: .infinity, alignment: .top)
            .presentationDetents([.medium, .large])
            .presentationBackground(Theme.page)
            .presentationDragIndicator(.visible)
            .onChange(of: date) { _, next in
                onDay(DayKey.key(for: next))
                dismiss()
            }
    }
}
