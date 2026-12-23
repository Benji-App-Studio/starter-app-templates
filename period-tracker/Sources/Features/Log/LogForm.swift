import SwiftData
import SwiftUI

/// The sections of the day editor, bound to one day's log.
struct LogForm: View {
    @Bindable var log: DayLog
    let onEditPeriod: () -> Void
    @State private var showsSymptoms = false
    @FocusState private var focused: Bool

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            LogSection(title: "Period") {
                Toggle(isOn: $log.isPeriod.animation(Motion.quick)) {
                    Text("I have my period")
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.ink)
                }
                .tint(Theme.accent)
                if log.isPeriod {
                    FlowLayout {
                        ForEach(CycleConfig.flows) { option in
                            let level = Int(option.id) ?? 0
                            Chip(title: option.title, symbol: option.symbol, isSelected: log.flow == level) {
                                log.flow = log.flow == level ? 0 : level
                            }
                        }
                    }
                }
                Button("Edit period dates", action: onEditPeriod)
                    .font(Theme.Typeface.callout.weight(.semibold))
                    .foregroundStyle(Theme.accent)
                    .frame(minHeight: Theme.Size.tapTarget)
            }

            LogSection(title: "Symptoms") {
                if log.symptoms.isEmpty {
                    Text("Nothing logged yet.")
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.muted)
                } else {
                    ForEach(log.symptoms, id: \.id) { logged in
                        if let symptom = CycleConfig.symptom(logged.id) {
                            SymptomRow(symptom: symptom, level: logged.level) { level in
                                log.setLevel(level, for: symptom.id)
                            }
                        }
                    }
                }
                Button {
                    showsSymptoms = true
                } label: {
                    Label("Add symptoms", systemImage: "plus")
                        .font(Theme.Typeface.callout.weight(.semibold))
                        .foregroundStyle(Theme.onViolet)
                        .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget)
                        .background(Theme.violet, in: .capsule)
                }
                .buttonStyle(PressStyle())
            }

            LogSection(title: "Mood") {
                FlowLayout {
                    ForEach(CycleConfig.moods) { option in
                        Chip(title: option.title, symbol: option.symbol, isSelected: log.moods.contains(option.id)) {
                            log.toggle(option.id, in: \.moods)
                        }
                    }
                }
            }

            LogSection(title: "Sex life") {
                FlowLayout {
                    ForEach(CycleConfig.sexLife) { option in
                        Chip(title: option.title, isSelected: log.sexLife.contains(option.id)) {
                            log.toggle(option.id, in: \.sexLife)
                        }
                    }
                }
            }

            LogSection(title: "Water") {
                WaterCounter(glasses: $log.waterGlasses)
            }

            LogSection(title: "Body") {
                MeasureField(title: "Weight", unit: "kg", value: $log.weightKg, focused: $focused)
                Divider().overlay(Theme.hairline)
                MeasureField(title: "Temperature", unit: "°C", value: $log.temperatureC, focused: $focused)
            }

            if !log.workouts.isEmpty {
                LogSection(title: "Workouts") {
                    ForEach(log.workouts, id: \.self) { id in
                        Label(RoutineLibrary.routine(id)?.title ?? id, systemImage: "figure.mind.and.body")
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.ink)
                    }
                }
            }

            LogSection(title: "Note") {
                TextField("How was your day?", text: $log.note, axis: .vertical)
                    .font(Theme.Typeface.body)
                    .lineLimit(3...8)
                    .focused($focused)
            }
        }
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Done") { focused = false }
            }
        }
        .sheet(isPresented: $showsSymptoms) {
            SymptomPickerSheet(log: log)
        }
        .sensoryFeedback(.selection, trigger: log.moods)
        .sensoryFeedback(.selection, trigger: log.sexLife)
        .sensoryFeedback(.selection, trigger: log.flow)
        .sensoryFeedback(.impact(weight: .light), trigger: log.isPeriod)
    }
}
