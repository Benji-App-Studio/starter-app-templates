import SwiftUI

/// The top of the Exercise tab: the title, the seven day chips and a paging row of day cards.
/// The chips and the cards stay in step.
struct ProgramSection: View {
    let title: String
    let days: [Workout]
    let doneIDs: Set<String>
    let isLocked: (Workout) -> Bool
    let onOpen: (Workout) -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var day: Int? = 0
    @State private var didAim = false

    private var selected: Int { day ?? 0 }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            Text(title)
                .font(Theme.Typeface.title)
                .foregroundStyle(Theme.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
                .padding(.horizontal, Theme.Spacing.gutter)
            HStack(spacing: 0) {
                ForEach(days.indices, id: \.self) { index in
                    DayChip(number: index + 1, isSelected: index == selected, isDone: doneIDs.contains(days[index].id),
                            isLocked: isLocked(days[index])) {
                        withAnimation(Motion.screen) { day = index }
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .padding(.horizontal, Theme.Spacing.sm)
            .dynamicTypeSize(...Theme.denseTypeLimit)
            ScrollView(.horizontal) {
                LazyHStack(spacing: Theme.Spacing.sm) {
                    ForEach(days.indices, id: \.self) { index in
                        ProgramCard(workout: days[index], dayLabel: "Day \(index + 1) of \(days.count)",
                                    isDone: doneIDs.contains(days[index].id), isLocked: isLocked(days[index])) {
                            onOpen(days[index])
                        }
                        .containerRelativeFrame(.horizontal) { width, _ in width - Theme.Spacing.xl }
                        .id(index)
                        .scrollTransition(axis: .horizontal) { [shrink = reduceMotion ? 1 : 0.94] content, phase in
                            content.scaleEffect(phase.isIdentity ? 1 : shrink)
                        }
                    }
                }
                .scrollTargetLayout()
            }
            .safeAreaPadding(.horizontal, Theme.Spacing.gutter)
            .scrollTargetBehavior(.viewAligned)
            .scrollPosition(id: $day)
            .scrollIndicators(.hidden)
        }
        .padding(.top, Theme.Spacing.md)
        .padding(.bottom, Theme.Spacing.lg)
        .sensoryFeedback(.selection, trigger: day)
        .onAppear(perform: aim)
    }

    /// Opens on the first day that is not done yet and can be played; failing that, the first
    /// that is not done.
    private func aim() {
        guard !didAim else { return }
        didAim = true
        day = days.firstIndex { !doneIDs.contains($0.id) && !isLocked($0) }
            ?? days.firstIndex { !doneIDs.contains($0.id) } ?? 0
    }
}
