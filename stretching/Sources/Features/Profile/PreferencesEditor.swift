import SwiftUI

/// The activities from the chat, as a checklist.
struct PreferencesEditor: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        List {
            ForEach(FitnessPreference.allCases) { preference in
                let isOn = model.preferences.contains(preference)
                Button {
                    if isOn { model.preferences.remove(preference) } else { model.preferences.insert(preference) }
                } label: {
                    HStack {
                        Text(preference.title).foregroundStyle(Theme.ink)
                        Spacer()
                        if isOn {
                            Image(systemName: "checkmark")
                                .font(.body.weight(.semibold))
                                .foregroundStyle(Theme.accent)
                        }
                    }
                    .contentShape(.rect)
                }
                .accessibilityAddTraits(isOn ? .isSelected : [])
            }
        }
        .scrollContentBackground(.hidden)
        .background(Theme.background)
        .navigationTitle("Activities")
        .sensoryFeedback(.selection, trigger: model.preferences)
    }
}
