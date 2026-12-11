import SwiftData
import SwiftUI

/// A course: what it is, its focus areas and its lessons. A lesson's play button starts it;
/// Start Training starts the first lesson that has not been done.
struct CourseDetailView: View {
    let course: Course

    @Query private var sessions: [WorkoutSession]
    @State private var playing: Workout?

    private var doneIDs: Set<String> { Set(sessions.map(\.workoutID)) }
    private var next: Workout? { course.lessons.first { !doneIDs.contains($0.id) } ?? course.lessons.first }

    var body: some View {
        DetailPage(title: course.title, pill: "\(course.lessons.count) lessons | \(course.minutes) min", art: course.art,
                   tint: course.tint, about: course.about, benefits: course.benefits, onStart: { playing = next }) {
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                Text("Focus Areas").font(Theme.Typeface.title3).foregroundStyle(Theme.ink)
                HStack(spacing: Theme.Spacing.md) {
                    ArtCircle(name: Art.miraFront, size: Theme.Size.thumb + Theme.Spacing.md, tint: course.tint)
                    Text(course.areas.map(\.title).joined(separator: ", "))
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.ink)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(Theme.Spacing.sm)
                .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.row))
                .accessibilityElement(children: .combine)
            }
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                Text("Course List").font(Theme.Typeface.title3).foregroundStyle(Theme.ink)
                ForEach(course.lessons) { lesson in
                    Button { playing = lesson } label: {
                        HStack(spacing: Theme.Spacing.sm) {
                            ArtImage(name: lesson.art)
                                .frame(width: Theme.Size.thumb, height: Theme.Size.thumb)
                                .background(lesson.tint.color, in: .rect(cornerRadius: Theme.Radius.small))
                            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                                Text(lesson.title)
                                    .font(Theme.Typeface.headline)
                                    .foregroundStyle(Theme.ink)
                                    .multilineTextAlignment(.leading)
                                Label("\(lesson.minutes) min", systemImage: "clock")
                                    .font(Theme.Typeface.caption)
                                    .foregroundStyle(Theme.muted)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            Image(systemName: doneIDs.contains(lesson.id) ? "checkmark" : "play.fill")
                                .font(.footnote.weight(.bold))
                                .foregroundStyle(Theme.onAccent)
                                .frame(width: 32, height: 32)
                                .background(doneIDs.contains(lesson.id) ? Theme.sage : Theme.accent, in: .circle)
                                .contentTransition(.symbolEffect(.replace))
                        }
                        .padding(Theme.Spacing.sm)
                        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.row))
                        .contentShape(.rect(cornerRadius: Theme.Radius.row))
                    }
                    .buttonStyle(PressStyle())
                    .accessibilityElement(children: .combine)
                    .accessibilityValue(doneIDs.contains(lesson.id) ? "Done" : "")
                    .accessibilityHint("Starts the lesson")
                }
            }
        }
        .fullScreenCover(item: $playing) { PlayerView(workout: $0) }
    }
}
