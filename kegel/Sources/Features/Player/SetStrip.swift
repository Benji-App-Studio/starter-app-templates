import SwiftUI

/// The row of set tiles under the pulse: what has been done, what is on now and what comes next.
/// It keeps the current set in view as the session moves on.
struct SetStrip: View {
    let sets: [RoutineSet]
    let index: Int

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var current: Int? {
        sets.first { $0.range.contains(index) }?.id ?? (index == 0 ? nil : sets.last?.id)
    }

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView(.horizontal) {
                HStack(spacing: Theme.Spacing.xs) {
                    ForEach(sets) { set in
                        tile(set)
                            .id(set.id)
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
            }
            .scrollIndicators(.hidden)
            .onChange(of: current) { _, id in
                guard let id else { return }
                withAnimation(Motion.animation(Motion.quick, reduceMotion: reduceMotion)) {
                    proxy.scrollTo(id, anchor: .center)
                }
            }
        }
        .padding(.horizontal, -Theme.Spacing.gutter)
        .dynamicTypeSize(...Theme.denseTypeLimit)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityText)
    }

    private func tile(_ set: RoutineSet) -> some View {
        let isNow = set.id == current
        let isDone = set.range.upperBound < index
        return VStack(spacing: Theme.Spacing.xxs) {
            SetGlyph(set: set, tint: isNow ? Theme.onAccent : (set.kind == .rest ? Theme.muted : Theme.accent))
                .frame(height: Theme.Spacing.md)
            Text(set.kind == .rest ? "Rest" : set.name)
                .font(Theme.Typeface.small.weight(.semibold))
                .lineLimit(2)
                .multilineTextAlignment(.center)
                .minimumScaleFactor(0.8)
            Text(set.kind == .rest || set.kind == .work ? "\(set.totalSeconds)s" : "×\(set.reps)")
                .font(Theme.Typeface.small.monospacedDigit())
                .opacity(0.75)
        }
        .foregroundStyle(isNow ? Theme.onAccent : Theme.ink)
        .padding(Theme.Spacing.xs)
        .frame(width: Theme.Size.setTile + Theme.Spacing.lg, height: Theme.Size.setTile + Theme.Spacing.lg)
        .background(isNow ? Theme.accent : Theme.well, in: .rect(cornerRadius: Theme.Radius.row))
        .opacity(isDone ? 0.45 : 1)
        .motion(Motion.quick, value: isNow)
    }

    private var accessibilityText: String {
        guard let current, sets.indices.contains(current) else { return "\(sets.count) sets" }
        let set = sets[current]
        return "Set \(current + 1) of \(sets.count): \(set.name)"
    }
}
