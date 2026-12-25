import SwiftUI

/// The passport, paged like a booklet: a cover with the dog's name, the stamps (one per course,
/// filled when it is done), and an ID page with the dog's details.
struct PassportView: View {
    let progress: TrainingProgress
    let issued: Date

    @Environment(AppModel.self) private var model
    @State private var page = 0

    private let columns = [GridItem(.adaptive(minimum: 96), spacing: Theme.Spacing.sm, alignment: .top)]
    private var stamped: Int { Library.courses.filter { progress.isDone($0) }.count }

    var body: some View {
        TabView(selection: $page) {
            cover.tag(0)
            stamps.tag(1)
            identity.tag(2)
        }
        .tabViewStyle(.page(indexDisplayMode: .never))
        .safeAreaInset(edge: .bottom, spacing: 0) {
            PageProgress(count: 3, current: page)
                .frame(maxWidth: Theme.Size.centeredCard / 2)
                .padding(.vertical, Theme.Spacing.sm)
                .accessibilityHidden(true)
        }
        .background(Theme.background)
        .navigationTitle("Passport")
        .navigationBarTitleDisplayMode(.inline)
        .sensoryFeedback(.selection, trigger: page)
    }

    private var cover: some View {
        VStack(spacing: Theme.Spacing.lg) {
            Spacer(minLength: 0)
            Image(systemName: "pawprint.fill")
                .font(.system(size: 34, weight: .bold))
                .foregroundStyle(Theme.sun)
                .accessibilityHidden(true)
            Text("TRAINING PASSPORT")
                .font(Theme.Typeface.badge)
                .tracking(2)
                .foregroundStyle(.white.opacity(0.85))
            DogAvatar(size: Theme.Size.bigAvatar)
            Text(model.dog.name)
                .font(Theme.Typeface.display)
                .foregroundStyle(.white)
                .lineLimit(2)
                .minimumScaleFactor(0.7)
                .accessibilityAddTraits(.isHeader)
            Text("\(stamped) of \(Library.courses.count) stamps")
                .font(Theme.Typeface.callout.weight(.semibold).monospacedDigit())
                .foregroundStyle(Theme.onSun)
                .padding(.horizontal, Theme.Spacing.sm)
                .padding(.vertical, Theme.Spacing.xxs + 2)
                .background(Theme.sun, in: .capsule)
            Spacer(minLength: 0)
            Text("Swipe to open")
                .font(Theme.Typeface.caption)
                .foregroundStyle(.white.opacity(0.85))
        }
        .multilineTextAlignment(.center)
        .padding(Theme.Spacing.xl)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.sectionSky, in: .rect(cornerRadius: Theme.Radius.card))
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.vertical, Theme.Spacing.md)
        .dynamicTypeSize(...Theme.illustrationTypeLimit)
    }

    private var stamps: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text("Stamps")
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)
                    Text("One for each course \(model.dog.name) finishes.")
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
            .padding(.vertical, Theme.Spacing.md)
        }
        .scrollIndicators(.hidden)
    }

    private var identity: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                Text("ID")
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                    HStack(spacing: Theme.Spacing.md) {
                        DogAvatar(size: Theme.Size.thumb)
                        field("Name", model.dog.name)
                    }
                    field("Breed", model.dog.breed.isEmpty ? "Not set" : model.dog.breed)
                    HStack(alignment: .top, spacing: Theme.Spacing.md) {
                        field("Gender", model.dog.gender == "girl" ? "Girl" : "Boy")
                        field("Age", model.dog.ageText)
                    }
                    field("Issued", issued.formatted(date: .long, time: .omitted))
                }
                .padding(Theme.Spacing.lg)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Theme.well, in: .rect(cornerRadius: Theme.Radius.card))
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.md)
        }
        .scrollIndicators(.hidden)
    }

    private func field(_ label: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
            Text(label.uppercased())
                .font(Theme.Typeface.badge)
                .tracking(1)
                .foregroundStyle(Theme.muted)
            Text(value)
                .font(Theme.Typeface.title3)
                .foregroundStyle(Theme.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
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
