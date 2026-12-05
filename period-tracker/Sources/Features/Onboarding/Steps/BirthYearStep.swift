import SwiftUI

/// "What's your birth year?": a wheel of years.
struct BirthYearStep: View {
    let onNext: () -> Void
    @Environment(AppModel.self) private var model
    @State private var year = AppModel.Defaults.birthYear

    private var years: [Int] {
        let current = Calendar.current.component(.year, from: .now)
        return Array((current - 70)...(current - 9))
    }

    var body: some View {
        StepScaffold(primaryTitle: "Next", onPrimary: next) {
            VStack(spacing: Theme.Spacing.xl) {
                StepTitle(
                    title: "What's your birth year?",
                    subtitle: "Cycles change with age, so this helps us tune predictions."
                )
                Picker("Birth year", selection: $year) {
                    ForEach(years, id: \.self) { Text(String($0)).tag($0) }
                }
                .pickerStyle(.wheel)
                .frame(maxWidth: 240)
            }
        }
        .sensoryFeedback(.selection, trigger: year)
        .onAppear { year = model.birthYear }
    }

    private func next() {
        model.birthYear = year
        onNext()
    }
}
