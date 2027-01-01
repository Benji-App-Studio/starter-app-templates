import SwiftUI

/// One lesson, and the small thing to do today.
struct LessonSheet: View {
    let lesson: Lesson
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        SheetPage(title: lesson.topic.title) {
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                Text(lesson.title)
                    .font(Theme.Typeface.hero)
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                ForEach(lesson.text, id: \.self) { paragraph in
                    Text(paragraph).font(Theme.Typeface.lead).foregroundStyle(Theme.body).lineSpacing(4)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .fixedSize(horizontal: false, vertical: true)
            HStack(alignment: .bottom, spacing: Theme.Spacing.sm) {
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text("Try it today").font(Theme.Typeface.heading).foregroundStyle(Theme.ink)
                    Text(lesson.today).font(Theme.Typeface.body).foregroundStyle(Theme.ink)
                }
                .padding(.vertical, Theme.Spacing.lg)
                Spacer(minLength: 0)
                BerryView(mood: .point, height: 112).padding(.bottom, Theme.Spacing.xs)
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.leading, Theme.Spacing.lg)
            .background { TableCloth(scalloped: false) }
            .clipShape(.rect(cornerRadius: Theme.Radius.card, style: .continuous))
        } foot: {
            Button(model.readLessons.contains(lesson.id) ? "Close" : "Done") {
                withAnimation(Motion.step) { _ = model.readLessons.insert(lesson.id) }
                dismiss()
            }
            .buttonStyle(.primary)
        }
    }
}
