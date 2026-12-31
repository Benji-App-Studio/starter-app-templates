import SwiftUI

/// A page of stamps, six courses on each: an empty ring until the course is done, then Biscuit in ink
/// with the day.
struct PassportStamps: View {
    let courses: [Course]
    let days: [String: Date]
    let pressed: Set<String>
    let isFirst: Bool

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        PassportPaper(title: isFirst ? "Stamps" : "More stamps") {
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: Theme.Spacing.md, alignment: .top), count: 2), spacing: Theme.Spacing.md) {
                ForEach(courses) { course in
                    let isOn = pressed.contains(course.id)
                    VStack(spacing: Theme.Spacing.xs) {
                        ZStack {
                            Circle()
                                .strokeBorder(Theme.outline, style: StrokeStyle(lineWidth: 1.5, dash: [4, 5]))
                            if isOn {
                                CourseStamp(course: course, day: days[course.id])
                                    .rotationEffect(.degrees(angle(course)))
                                    .transition(reduceMotion ? AnyTransition.opacity : AnyTransition(Stamped()))
                            }
                        }
                        .frame(width: Theme.Size.stamp, height: Theme.Size.stamp)
                        Text(course.title)
                            .font(Theme.Typeface.small.weight(.medium))
                            .foregroundStyle(isOn ? Theme.ink : Theme.muted)
                            .multilineTextAlignment(.center)
                            .lineLimit(2, reservesSpace: true)
                    }
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(course.title)
                    .accessibilityValue(days[course.id].map { "Stamped \($0.formatted(date: .abbreviated, time: .omitted))" } ?? "Not yet")
                }
            }
        }
    }

    /// Nobody stamps quite straight.
    private func angle(_ course: Course) -> Double {
        let place = Library.courses.firstIndex { $0.id == course.id } ?? 0
        return [-11, 7, -5, 13, -8, 4][place % 6]
    }
}

/// The ink a finished course leaves: a double ring, Biscuit, and the day under him.
private struct CourseStamp: View {
    let course: Course
    let day: Date?

    private var ink: Color {
        switch TileTint.of(course) {
        case .peach: Theme.accent
        case .mint: Theme.mint
        case .butter: Theme.caramel
        case .sky: Theme.skyInk
        }
    }

    var body: some View {
        ZStack {
            Circle().fill(ink.opacity(0.13))
            Circle().strokeBorder(ink, lineWidth: 3)
            Circle().strokeBorder(ink, lineWidth: 1).padding(6)
            Mascot(pose: course.pose, size: Theme.Size.stamp * 0.72)
                .offset(y: -7)
            if let day {
                Text(day, format: .dateTime.day().month(.abbreviated))
                    .font(Theme.Typeface.badge)
                    .foregroundStyle(ink)
                    .padding(.horizontal, 6)
                    .background(Theme.surface, in: .capsule)
                    .offset(y: Theme.Size.stamp * 0.36)
            }
        }
    }
}
