import SwiftUI

/// The metric / imperial switch on the height and weight steps. Both steps share one answer.
struct UnitToggle: View {
    let metricTitle: String
    let imperialTitle: String

    @Environment(AppModel.self) private var model
    @State private var metric = true

    var body: some View {
        Picker("Units", selection: $metric) {
            Text(metricTitle).tag(true)
            Text(imperialTitle).tag(false)
        }
        .pickerStyle(.segmented)
        .controlSize(.extraLarge)
        .frame(maxWidth: 200)
        .frame(maxWidth: .infinity)
        .sensoryFeedback(.selection, trigger: metric)
        .onAppear { metric = model.profile.usesMetric }
        .onChange(of: metric) { _, value in
            model.setAnswer(value ? "metric" : "imperial", for: Profile.Key.units)
        }
    }
}
