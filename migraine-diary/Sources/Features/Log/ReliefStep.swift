import SwiftUI

/// Other things tried, then a quick rating for each of those and each medication. The rating is
/// the person's own sense of it, used for "what you marked as helpful".
struct ReliefStep: View {
    @Bindable var draft: LogDraft

    var body: some View {
        StepPage(question: ItemKind.relief.question, hint: "Then mark how each one went for you.") {
            ItemGrid(kind: .relief, draft: draft)
            if !draft.medications.isEmpty || !draft.reliefs.isEmpty {
                Text("How did it go?")
                    .font(Theme.Typeface.title3)
                    .foregroundStyle(Theme.ink)
                    .padding(.top, Theme.Spacing.xs)
                ForEach(draft.medications) { med in
                    RatingPicker(name: med.item.name, symbol: med.item.symbol, rating: med.rating) {
                        draft.rate(medication: med.item.uid, $0)
                    }
                }
                ForEach(draft.reliefs) { relief in
                    RatingPicker(name: relief.item.name, symbol: relief.item.symbol, rating: relief.rating) {
                        draft.rate(relief: relief.item.uid, $0)
                    }
                }
            }
        }
        .motion(Motion.quick, value: draft.reliefs.count)
    }
}
