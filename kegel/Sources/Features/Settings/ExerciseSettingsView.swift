import SwiftUI

/// Exercise settings: how long the rest between sets lasts, and whether the player taps on each
/// squeeze and release. Rest is picked from a short list and kept only on Save.
struct ExerciseSettingsView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @State private var rest = AppModel.defaultRest
    @State private var saved = 0

    var body: some View {
        @Bindable var model = model
        List {
            Section {
                ForEach(AppModel.restChoices, id: \.self) { seconds in
                    Button { rest = seconds } label: {
                        HStack {
                            Text("\(seconds) seconds")
                                .foregroundStyle(Theme.ink)
                            if seconds == AppModel.defaultRest {
                                Text("Default")
                                    .font(Theme.Typeface.caption)
                                    .foregroundStyle(Theme.muted)
                            }
                            Spacer()
                            Image(systemName: rest == seconds ? "largecircle.fill.circle" : "circle")
                                .font(Theme.Typeface.title3)
                                .foregroundStyle(rest == seconds ? Theme.accent : Theme.faint)
                                .contentTransition(.symbolEffect(.replace))
                                .accessibilityHidden(true)
                        }
                        .frame(minHeight: Theme.Size.tapTarget)
                        .contentShape(.rect)
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(rest == seconds ? .isSelected : [])
                }
            } header: {
                Text("Rest between sets")
            } footer: {
                Text("Used in Kegel sessions and the core routine. A longer rest helps when holds still feel hard.")
            }

            Section {
                Toggle(isOn: $model.haptics) {
                    Label("Vibrations", systemImage: "iphone.radiowaves.left.and.right")
                }
            } footer: {
                Text("A firm tap on each squeeze and a soft one on each release, so you can train with your eyes closed.")
            }
        }
        .navigationTitle("Exercise settings")
        .navigationBarTitleDisplayMode(.inline)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            BottomBar {
                PrimaryButton(title: rest == model.restSeconds ? "Saved" : "Save", isEnabled: rest != model.restSeconds) {
                    model.restSeconds = rest
                    saved += 1
                }
            }
        }
        .sensoryFeedback(.selection, trigger: rest)
        .sensoryFeedback(.success, trigger: saved)
        .onAppear { rest = model.restSeconds }
    }
}
