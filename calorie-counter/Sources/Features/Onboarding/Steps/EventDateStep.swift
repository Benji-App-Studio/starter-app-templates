import SwiftUI

/// "Exciting! When is the vacation?": a date field that opens a wheel picker in a sheet.
struct EventDateStep: View {
    let context: QuizContext
    @State private var date = Calendar.current.date(byAdding: .month, value: 2, to: .now) ?? .now
    @State private var hasDate = false
    @State private var picking = false

    private var eventName: String {
        let id = context.values["event"] ?? "other"
        return id == "other" ? "your event" : "the \(id)"
    }

    var body: some View {
        QuizPage(section: context.step.section, progress: context.progress) {
            QuizHeading(lead: "Exciting!", title: "When is \(eventName)?", serifLead: true)
            Button { picking = true } label: {
                HStack {
                    Text(hasDate ? date.formatted(date: .long, time: .omitted) : "Select a date")
                        .font(Theme.Typeface.lead)
                        .foregroundStyle(hasDate ? Theme.ink : Theme.muted)
                    Spacer()
                    Image(systemName: "calendar")
                        .foregroundStyle(Theme.muted)
                }
                .padding(.horizontal, Theme.Spacing.md)
                .frame(minHeight: Theme.Size.option)
                .background(hasDate ? (context.step.section ?? .profile).selected : Theme.card,
                            in: .rect(cornerRadius: Theme.Radius.field))
            }
            .buttonStyle(PressStyle())
            Art("spot-calendar", height: 160)
                .frame(maxWidth: .infinity)
        } bar: {
            BottomActionBar(title: "Next", isEnabled: hasDate, onBack: context.back) {
                context.answers.wrappedValue["eventDate"] = String(date.timeIntervalSince1970)
                context.next()
            }
        }
        .sheet(isPresented: $picking) {
            VStack(spacing: Theme.Spacing.md) {
                DatePicker("Event date", selection: $date, in: Date.now..., displayedComponents: .date)
                    .datePickerStyle(.wheel)
                    .labelsHidden()
                Button("Confirm") {
                    hasDate = true
                    picking = false
                }
                .buttonStyle(.primary)
            }
            .padding(Theme.Spacing.lg)
            .presentationDetents([.medium])
            .presentationCornerRadius(Theme.Radius.panel)
        }
        .onAppear {
            if let saved = context.values.eventDate {
                date = saved
                hasDate = true
            }
        }
    }
}
