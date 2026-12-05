import SwiftUI

/// The passport: the dog's name, the issue date and one stamp per course, filled when it is done.
struct PassportView: View {
    let progress: TrainingProgress
    let issued: Date

    @Environment(AppModel.self) private var model

    private let columns = [GridItem(.adaptive(minimum: 96), spacing: Theme.Spacing.sm)]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text("\(model.dog.name)'s training passport")
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.ink)
                    Text("Issued \(issued.formatted(date: .long, time: .omitted))")
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.muted)
                }
                LazyVGrid(columns: columns, spacing: Theme.Spacing.md) {
                    ForEach(Library.courses) { course in
                        stamp(course, done: progress.isDone(course))
                    }
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.section)
        }
        .background(Theme.background)
        .navigationTitle("Passport")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func stamp(_ course: Course, done: Bool) -> some View {
        VStack(spacing: Theme.Spacing.xs) {
            ArtTile(pose: course.pose, fill: done ? course.kind.fill : Theme.well, size: 80)
                .saturation(done ? 1 : 0)
                .opacity(done ? 1 : 0.5)
                .overlay(alignment: .topTrailing) {
                    if done {
                        Image(systemName: "checkmark.seal.fill")
                            .font(.title3)
                            .foregroundStyle(Theme.mint)
                            .background(Theme.surface, in: .circle)
                    }
                }
            Text(course.title)
                .font(Theme.Typeface.small.weight(.semibold))
                .foregroundStyle(done ? Theme.ink : Theme.muted)
                .multilineTextAlignment(.center)
                .lineLimit(2)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(course.title), \(done ? "stamped" : "not yet")")
    }
}
