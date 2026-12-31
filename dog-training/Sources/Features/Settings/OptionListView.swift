import SwiftUI

/// A Settings choice on its own page (Distance, Theme): outlined rows, the picked one a white card
/// with a filled check, as onboarding's answers look.
struct OptionListView<Value: Hashable>: View {
    let title: String
    let options: [(value: Value, title: String)]
    @Binding var selection: Value
    var note: String?

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.sm) {
                ForEach(options, id: \.value) { option in
                    let isOn = selection == option.value
                    Button { selection = option.value } label: {
                        HStack(spacing: Theme.Spacing.sm) {
                            Text(option.title)
                                .font(Theme.Typeface.headline)
                                .foregroundStyle(Theme.ink)
                                .frame(maxWidth: .infinity, alignment: .leading)
                            CheckMark(isOn: isOn)
                        }
                        .padding(.horizontal, Theme.Spacing.md)
                        .frame(minHeight: Theme.Size.settingsRow)
                        .selectableSurface(isSelected: isOn, cornerRadius: Theme.Radius.card)
                        .contentShape(.rect(cornerRadius: Theme.Radius.card))
                    }
                    .buttonStyle(PressStyle())
                    .accessibilityAddTraits(isOn ? .isSelected : [])
                }
                if let note {
                    Text(note)
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                        .multilineTextAlignment(.center)
                        .padding(.top, Theme.Spacing.xs)
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.md)
        }
        .background(Theme.background)
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        .sensoryFeedback(.selection, trigger: selection)
    }
}
