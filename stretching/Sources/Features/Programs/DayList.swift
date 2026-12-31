import SwiftUI

/// The days of a program as one long mat down the left side: full colour where you have been, pale
/// where you still have to go. Each day opens its class.
struct DayList: View {
    let program: StretchProgram
    let completed: Set<Int>
    @Environment(AppModel.self) private var model
    @Environment(\.dynamicTypeSize) private var typeSize

    private static let band: CGFloat = 26

    var body: some View {
        let next = program.nextDay(after: completed)?.number
        VStack(spacing: 0) {
            ForEach(program.days, id: \.number) { day in
                if let item = day.stretchClass {
                    NavigationLink(value: ClassRoute(classID: item.id, programID: program.id, day: day.number)) {
                        row(day.number, item, isDone: completed.contains(day.number), isNext: day.number == next)
                    }
                    .buttonStyle(PressStyle())
                }
            }
        }
        .background(Theme.surface)
        .clipShape(.rect(cornerRadius: Theme.Radius.card))
    }

    private func row(_ number: Int, _ item: StretchClass, isDone: Bool, isNext: Bool) -> some View {
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.xxs))
            : AnyLayout(HStackLayout(spacing: Theme.Spacing.sm))
        return HStack(spacing: Theme.Spacing.sm) {
            layout {
                Text("Day \(number)")
                    .font(Theme.Typeface.badge)
                    .foregroundStyle(isNext ? Theme.accent : Theme.secondary)
                    .frame(minWidth: 46, alignment: .leading)
                VStack(alignment: .leading, spacing: 2) {
                    Text(item.title)
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.ink)
                    Text("\(item.minutes(at: model.level)) min")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                }
                .multilineTextAlignment(.leading)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Image(systemName: isDone ? "checkmark" : "chevron.right")
                .font(.footnote.weight(.bold))
                .foregroundStyle(isDone ? Theme.done : Theme.muted)
                .accessibilityHidden(true)
        }
        .padding(.vertical, Theme.Spacing.sm)
        .padding(.leading, Self.band + Theme.Spacing.sm)
        .padding(.trailing, Theme.Spacing.md)
        .frame(minHeight: 60)
        .background(isNext ? Theme.accentSoft : .clear)
        .overlay(alignment: .bottom) {
            if number < program.dayCount {
                Theme.hairline.frame(height: 1).padding(.leading, Self.band + Theme.Spacing.sm)
            }
        }
        .overlay(alignment: .leading) {
            WovenMat(stripes: [MatStripe(color: isDone ? item.category.thread : item.category.thread.mix(with: MatStripe.undyed, by: 0.74), weight: 1)], fringe: 0)
                .frame(width: Self.band)
        }
        .contentShape(.rect)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Day \(number), \(item.title), \(item.minutes(at: model.level)) minutes\(isDone ? ", done" : isNext ? ", next" : "")")
    }
}
