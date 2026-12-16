import SwiftUI

/// One program day: its number, class, length, difficulty and a done circle.
struct DayCard: View {
    let day: Int
    let item: StretchClass
    let isDone: Bool
    let isNext: Bool
    @Environment(AppModel.self) private var model

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            HStack {
                Text("Day \(day)")
                    .font(Theme.Typeface.badge)
                    .foregroundStyle(isNext ? Theme.onAccent : Theme.secondary)
                    .padding(.horizontal, Theme.Spacing.xs)
                    .padding(.vertical, 3)
                    .background(isNext ? Theme.accent : Theme.well, in: .capsule)
                Spacer()
                Image(systemName: isDone ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(isDone ? Theme.done : Theme.muted)
                    .font(.title3)
                    .contentTransition(.symbolEffect(.replace))
                    .animation(Motion.quick, value: isDone)
            }
            Image(item.art)
                .resizable()
                .scaledToFit()
                .frame(height: 80)
                .frame(maxWidth: .infinity)
                .accessibilityHidden(true)
            Text(item.title)
                .font(Theme.Typeface.callout.weight(.semibold))
                .foregroundStyle(Theme.ink)
                .lineLimit(2, reservesSpace: true)
                .multilineTextAlignment(.leading)
            HStack(spacing: Theme.Spacing.xs) {
                Text("\(item.minutes(at: model.level)) min").font(Theme.Typeface.caption).foregroundStyle(Theme.secondary)
                Bolts(level: item.difficulty)
            }
        }
        .padding(Theme.Spacing.sm)
        .frame(width: 168)
        .dynamicTypeSize(...Theme.denseTypeLimit)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
        .overlay {
            RoundedRectangle(cornerRadius: Theme.Radius.card)
                .strokeBorder(isNext ? Theme.accent : .clear, lineWidth: Theme.Stroke.selected)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Day \(day), \(item.title), \(item.minutes(at: model.level)) minutes\(isDone ? ", done" : "")\(isNext ? ", next" : "")")
    }
}
