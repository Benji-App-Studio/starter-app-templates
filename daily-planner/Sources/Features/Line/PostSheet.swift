import SwiftData
import SwiftUI

/// Moves one end of the day, for every day, and sets its alert.
struct PostSheet: View {
    let anchor: TaskAnchor
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var time = Date.now
    @State private var alert = false

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.md) {
                HStack {
                    Text(anchor == .rise ? "I get up at" : "I go to bed at")
                        .font(Theme.Typeface.title2)
                        .foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)
                    Spacer()
                    SheetCloseButton { dismiss() }
                }
                DatePicker("Time", selection: $time, displayedComponents: .hourAndMinute)
                    .datePickerStyle(.wheel)
                    .labelsHidden()
                    .frame(maxWidth: .infinity)
                    .card()
                AlertPermission(isOn: alert) {
                    Toggle("Remind me at this time", isOn: $alert)
                }
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.ink)
                .card()
            }
            .padding(Theme.Spacing.gutter)
        }
        .safeAreaInset(edge: .bottom) {
            PrimaryButton(title: "Save for every day", action: save).padding(Theme.Spacing.gutter)
        }
        .background(Theme.background)
        .dynamicTypeSize(...Theme.pageTypeLimit)
        .presentationDetents([.fraction(0.72), .large])
        .onAppear {
            let all = (try? context.fetch(FetchDescriptor<PlannerTask>())) ?? []
            let post = all.first { $0.anchor == anchor }
            time = TimeText.date(post?.startMinute ?? (anchor == .rise ? model.wakeMinute : model.bedMinute))
            alert = post.map { !$0.alerts.isEmpty } ?? false
        }
    }

    private func save() {
        DayEnds.set(anchor, clock: PlanDay.minuteOfDay(time), alerts: alert ? [.atStart] : [], model: model, context: context)
        dismiss()
    }
}
