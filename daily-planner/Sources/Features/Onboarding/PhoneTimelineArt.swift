import SwiftUI

/// "A Timeline of your day": a phone outline holding a small week strip and three done tasks,
/// drawn with the app's own pieces so it always matches the real timeline.
struct PhoneTimelineArt: View {
    @Environment(AppModel.self) private var model

    private let rows: [(symbol: String, title: String, color: TaskColor, time: String, minutes: Int)] = [
        ("cart.fill", "Buy Groceries", .apricot, "12:00–12:15 PM", 15),
        ("frying.pan.fill", "Prepare Food", .coral, "12:15–12:30 PM", 15),
        ("fork.knife", "Eat Lunch", .plum, "12:30–1:00 PM", 30),
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            HStack(spacing: 0) {
                ForEach(1...7, id: \.self) { day in
                    VStack(spacing: 3) {
                        Text("\(day)")
                            .font(.system(size: 9, weight: day == 4 ? .bold : .regular))
                            .foregroundStyle(day == 4 ? Theme.onAccent : Theme.secondary)
                            .frame(width: 16, height: 16)
                            .background(day == 4 ? model.tint : .clear, in: .circle)
                        HStack(spacing: -2) {
                            ForEach(0..<3, id: \.self) { dot in
                                Circle()
                                    .fill([TaskColor.coral, .apricot, .indigo][dot].color)
                                    .frame(width: 5, height: 5)
                            }
                        }
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            ForEach(Array(rows.enumerated()), id: \.offset) { index, row in
                HStack(alignment: .top, spacing: Theme.Spacing.sm) {
                    VStack(spacing: 0) {
                        Capsule()
                            .fill(row.color.color)
                            .frame(width: 30, height: 30 + CGFloat(row.minutes - 15))
                            .overlay(alignment: .top) {
                                Image(systemName: row.symbol)
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundStyle(Theme.onAccent)
                                    .frame(height: 30)
                            }
                        if index < rows.count - 1 {
                            DashedConnector(color: row.color.color.opacity(0.6))
                                .frame(width: 30, height: 24)
                        }
                    }
                    VStack(alignment: .leading, spacing: 1) {
                        Text("\(row.time) (\(row.minutes) min)")
                            .font(.system(size: 8))
                            .foregroundStyle(Theme.muted)
                        Text(row.title)
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(Theme.muted)
                            .strikethrough(color: Theme.muted)
                    }
                    Spacer(minLength: 0)
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 14))
                        .foregroundStyle(row.color.color)
                }
            }
            Spacer(minLength: 0)
        }
        .padding(Theme.Spacing.md)
        .padding(.top, Theme.Spacing.lg)
        .frame(height: 390)
        .background(Theme.surface, in: .rect(cornerRadius: 34))
        .overlay(RoundedRectangle(cornerRadius: 34).strokeBorder(Theme.ink.opacity(0.85), lineWidth: 7))
        .overlay(alignment: .top) {
            Capsule().fill(Theme.ink.opacity(0.85)).frame(width: 56, height: 12).padding(.top, 12)
        }
        .overlay(alignment: .bottomTrailing) {
            Image(systemName: "plus")
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(Theme.onAccent)
                .frame(width: 26, height: 26)
                .background(model.tint, in: .circle)
                .padding(Theme.Spacing.md)
        }
        .shadow(color: .black.opacity(0.15), radius: 18, y: 10)
        .dynamicTypeSize(.large)
        .accessibilityElement(children: .ignore)
        .accessibilityHidden(true)
    }
}
