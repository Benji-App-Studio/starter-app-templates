import SwiftData
import SwiftUI

/// The day's health check: mood, activity, symptoms and feeding as chips, and a note. Saved as it
/// changes, one check per day. A second tap clears a chip; a check with nothing in it is removed.
struct HealthCheckEditor: View {
    let day: Date

    @Environment(\.modelContext) private var context
    @Query private var checks: [HealthCheck]
    @State private var mood = ""
    @State private var activity = ""
    @State private var symptoms: Set<String> = []
    @State private var feeding = ""
    @State private var note = ""
    @State private var loaded = false
    @State private var changes = 0
    @FocusState private var writesNote: Bool

    private var existing: HealthCheck? {
        checks.first { Calendar.current.isDate($0.day, inSameDayAs: day) }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            group("Mood") {
                ForEach(HealthConfig.moods) { option in
                    Chip(title: option.title, isSelected: mood == option.id) { set { mood = mood == option.id ? "" : option.id } }
                }
            }
            group("Activity") {
                ForEach(HealthConfig.activity) { option in
                    Chip(title: option.title, isSelected: activity == option.id) { set { activity = activity == option.id ? "" : option.id } }
                }
            }
            group("Symptoms") {
                ForEach(HealthConfig.symptoms) { option in
                    Chip(title: option.title, isSelected: symptoms.contains(option.id)) { set { toggleSymptom(option.id) } }
                }
            }
            group("Feeding") {
                ForEach(HealthConfig.feeding) { option in
                    Chip(title: option.title, isSelected: feeding == option.id) { set { feeding = feeding == option.id ? "" : option.id } }
                }
            }
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                HStack {
                    Text("Note").font(Theme.Typeface.headline).foregroundStyle(Theme.ink)
                    Spacer()
                    // Return makes a new line in the note, so the keyboard needs its own way out.
                    // Here and not on the keyboard, where a floating button covers the field.
                    if writesNote {
                        Button("Done") { writesNote = false }
                            .font(Theme.Typeface.headline)
                            .foregroundStyle(Theme.accent)
                            .transition(WordSwap())
                    }
                }
                .animation(Motion.quick, value: writesNote)
                TextField("Anything unusual today?", text: $note, axis: .vertical)
                    .lineLimit(2...5)
                    .padding(Theme.Spacing.md)
                    .background(Theme.well, in: .rect(cornerRadius: Theme.Radius.row))
                    .focused($writesNote)
                    .onChange(of: note) { save() }
            }
            .card()
            Label(HealthConfig.disclaimer, systemImage: "info.circle")
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.muted)
                .padding(.top, Theme.Spacing.xs)
        }
        .sensoryFeedback(.selection, trigger: changes)
        .onAppear(perform: load)
    }

    private func group<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Text(title).font(Theme.Typeface.headline).foregroundStyle(Theme.ink)
            FlowLayout(spacing: Theme.Spacing.xs) { content() }
        }
        .card()
    }

    private func set(_ change: () -> Void) {
        change()
        changes += 1
        save()
    }

    private func toggleSymptom(_ id: String) {
        if id == "none" {
            symptoms = symptoms.contains("none") ? [] : ["none"]
        } else if symptoms.contains(id) {
            symptoms.remove(id)
        } else {
            symptoms.remove("none")
            symptoms.insert(id)
        }
    }

    private func load() {
        guard let existing else {
            loaded = true
            return
        }
        mood = existing.mood
        activity = existing.activity
        symptoms = Set(existing.symptoms.split(separator: ",").map(String.init))
        feeding = existing.feeding
        note = existing.note
        loaded = true
    }

    private func save() {
        guard loaded else { return }
        let symptomText = HealthConfig.symptoms.map(\.id).filter(symptoms.contains).joined(separator: ",")
        let isEmpty = mood.isEmpty && activity.isEmpty && symptoms.isEmpty && feeding.isEmpty && note.isEmpty
        if let existing {
            if isEmpty {
                context.delete(existing)
            } else {
                existing.mood = mood
                existing.activity = activity
                existing.symptoms = symptomText
                existing.feeding = feeding
                existing.note = note
            }
        } else if !isEmpty {
            context.insert(HealthCheck(day: Calendar.current.startOfDay(for: day), mood: mood, activity: activity,
                                       symptoms: symptomText, feeding: feeding, note: note))
        }
    }
}
