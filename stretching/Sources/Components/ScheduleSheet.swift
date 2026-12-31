import SwiftData
import SwiftUI

/// Plan a class for a day and a time, with a reminder if you want one. The sheet is as high as its
/// content.
struct ScheduleSheet: View {
    let item: StretchClass
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var date = Calendar.current.date(byAdding: .hour, value: 1, to: .now) ?? .now
    @State private var remind = true
    @State private var isSaving = false
    @State private var height: CGFloat = 380

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.lg) {
                SheetHeader(title: "Plan this class") { dismiss() }
                Text(item.title)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.center)
                VStack(spacing: Theme.Spacing.xs) {
                    // Only times that are still to come can be chosen.
                    DatePicker("Day", selection: $date, in: Date.now..., displayedComponents: .date)
                        .frame(minHeight: Theme.Size.tapTarget)
                    Divider().overlay(Theme.hairline)
                    DatePicker("Time", selection: $date, in: Date.now..., displayedComponents: .hourAndMinute)
                        .frame(minHeight: Theme.Size.tapTarget)
                    Divider().overlay(Theme.hairline)
                    Toggle("Remind me", isOn: $remind)
                        .frame(minHeight: Theme.Size.tapTarget)
                }
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.ink)
                .card()
                PrimaryButton(title: "Add to my classes", isLoading: isSaving, action: save)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.xs)
            .padding(.bottom, Theme.Spacing.md)
            .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { height = $0 + 12 }
        }
        .scrollBounceBehavior(.basedOnSize)
        .presentationBackground(Theme.background)
        .presentationDetents([.height(height), .large])
        .presentationDragIndicator(.visible)
    }

    private func save() {
        isSaving = true
        Task {
            // Only a reminder that iOS allows is promised.
            let mayRemind = remind ? await Reminders.requestPermission() == .granted : false
            context.insert(ScheduledClass(classID: item.id, date: date, remind: mayRemind))
            try? context.save()
            let day = date.spokenDay
            model.showToast(remind && !mayRemind
                ? "Planned for \(day), without a reminder. Notifications are off in Settings."
                : "\(item.title): \(day)")
            dismiss()
        }
    }
}
