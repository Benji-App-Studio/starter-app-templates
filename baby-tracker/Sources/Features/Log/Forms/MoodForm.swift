import SwiftUI

/// How the parent feels: eight faces and how strongly.
struct MoodForm: View {
    @Bindable var draft: LogDraft

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 4), spacing: Theme.Spacing.md) {
                ForEach(Mood.allCases) { mood in
                    ChoiceCircle(title: mood.title, icon: mood.icon, usesSymbol: false, isOn: draft.subtype == mood.rawValue, size: 62) {
                        draft.subtype = draft.subtype == mood.rawValue ? nil : mood.rawValue
                    }
                }
            }
            .sensoryFeedback(.selection, trigger: draft.subtype)
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                SectionLabel(text: "Intensity")
                SegmentedPicker(options: Intensity.allCases.map { ($0.rawValue, $0.title) }, selection: $draft.intensity[default: Intensity.mild.rawValue])
            }
            FormGroup { DateRow(label: "Time", date: $draft.start) }
        }
        .onAppear { if draft.intensity == nil { draft.intensity = Intensity.mild.rawValue } }
    }
}
