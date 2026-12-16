import SwiftData
import SwiftUI

/// The rows of a checklist lesson, then the footer (the lesson's "Was it helpful?"). Ticks are
/// saved as they change.
struct ChecklistPage<Footer: View>: View {
    let lesson: Lesson
    @ViewBuilder var footer: Footer

    @Environment(\.modelContext) private var context
    @Query private var ticks: [ChecklistTick]
    @State private var changes = 0

    private var ticked: Set<String> {
        Set(ticks.filter { $0.lessonID == lesson.id }.map(\.item))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                Text(lesson.title)
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                Text("\(ticked.count) of \(lesson.checklist?.count ?? 0) ready")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.muted)
                    .contentTransition(.numericText())
                VStack(spacing: Theme.Spacing.xs) {
                    ForEach(lesson.checklist ?? [], id: \.self) { item in
                        let isOn = ticked.contains(item)
                        Button { toggle(item) } label: {
                            HStack(spacing: Theme.Spacing.sm) {
                                CheckMark(isOn: isOn, isSquare: true)
                                Text(item)
                                    .font(Theme.Typeface.body)
                                    .foregroundStyle(Theme.ink)
                                    .strikethrough(isOn, color: Theme.muted)
                                    .multilineTextAlignment(.leading)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }
                            .padding(Theme.Spacing.md)
                            .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.row))
                            .contentShape(.rect(cornerRadius: Theme.Radius.row))
                        }
                        .buttonStyle(PressStyle())
                        .accessibilityAddTraits(isOn ? .isSelected : [])
                    }
                }
                footer
                    .padding(.top, Theme.Spacing.md)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.md)
            .animation(Motion.quick, value: ticked)
        }
        .scrollIndicators(.hidden)
        .sensoryFeedback(.selection, trigger: changes)
    }

    private func toggle(_ item: String) {
        if let tick = ticks.first(where: { $0.lessonID == lesson.id && $0.item == item }) {
            context.delete(tick)
        } else {
            context.insert(ChecklistTick(lessonID: lesson.id, item: item))
        }
        changes += 1
    }
}
