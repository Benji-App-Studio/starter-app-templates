import SwiftUI

/// The limitations, editable after onboarding, as the same switches onboarding uses. Every workout
/// updates at once.
struct LimitationsSettings: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        @Bindable var model = model
        Form {
            Section {
                ForEach(Limitation.allCases) { limitation in
                    Toggle(isOn: $model.limitations[contains: limitation]) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(limitation.title)
                            Text(limitation.detail)
                                .font(Theme.Typeface.caption)
                                .foregroundStyle(Theme.secondary)
                        }
                    }
                }
            } footer: {
                Text("Moves that strain these are swapped for gentler ones in every workout.")
            }
            .listRowBackground(Theme.surface)
        }
        .scrollContentBackground(.hidden)
        .background(Theme.background)
        .navigationTitle("Work around")
        .sensoryFeedback(.selection, trigger: model.limitations)
    }
}
