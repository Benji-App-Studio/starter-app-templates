import SwiftData
import SwiftUI

/// The rows of a checklist lesson in one card, then the footer (the lesson's "Was it helpful?"). Ticks
/// are saved as they change.
struct ChecklistPage<Footer: View>: View {
    let lesson: Lesson
    @ViewBuilder var footer: Footer

    @Environment(\.modelContext) private var context
    @Query private var ticks: [ChecklistTick]
    @State private var changes = 0

    private var items: [String] { lesson.checklist ?? [] }
    private var ticked: Set<String> { Set(ticks.filter { $0.lessonID == lesson.id }.map(\.item)) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                HStack(alignment: .firstTextBaseline) {
                    Text(lesson.title)
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)
                    Spacer(minLength: Theme.Spacing.xs)
                    Text("\(ticked.count) of \(items.count)")
                        .font(Theme.Typeface.callout.weight(.semibold).monospacedDigit())
                        .foregroundStyle(ticked.count == items.count ? Theme.mint : Theme.muted)
                        .contentTransition(.numericText(value: Double(ticked.count)))
                        .fixedSize()
                }
                .comesIn(0)
                VStack(spacing: 0) {
                    ForEach(items, id: \.self) { item in
                        if item != items.first {
                            Divider().overlay(Theme.hairline).padding(.leading, Theme.Size.check + Theme.Spacing.sm)
                        }
                        row(item, isOn: ticked.contains(item))
                    }
                }
                .padding(.horizontal, Theme.Spacing.md)
                .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
                .comesIn(1)
                footer
                    .padding(.top, Theme.Spacing.xs)
                    .comesIn(2)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.xl)
            .padding(.bottom, Theme.Spacing.md)
            .animation(Motion.quick, value: ticked)
        }
        .scrollIndicators(.hidden)
        .sensoryFeedback(.selection, trigger: changes)
    }

    private func row(_ item: String, isOn: Bool) -> some View {
        Button { toggle(item) } label: {
            HStack(spacing: Theme.Spacing.sm) {
                CheckMark(isOn: isOn, isSquare: true)
                Text(item)
                    .font(Theme.Typeface.body)
                    .foregroundStyle(isOn ? Theme.muted : Theme.ink)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.vertical, Theme.Spacing.md)
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }

    private func toggle(_ item: String) {
        let same = ticks.filter { $0.lessonID == lesson.id && $0.item == item }
        if same.isEmpty {
            context.insert(ChecklistTick(lessonID: lesson.id, item: item))
        } else {
            same.forEach(context.delete)
        }
        changes += 1
    }
}
