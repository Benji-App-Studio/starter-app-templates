import SwiftUI

/// The dog's name, up to 20 characters, with a counter inside the field.
struct NameStep: View {
    let title: String
    let subtitle: String?
    let onNext: () -> Void

    @Environment(AppModel.self) private var model
    @State private var name = ""
    @FocusState private var focused: Bool

    private static let limit = 20
    private var trimmed: String { name.trimmingCharacters(in: .whitespaces) }

    var body: some View {
        StepScaffold(title: title, subtitle: subtitle) {
            UnderlineField(placeholder: "Dog's name", text: $name, isFocused: focused) {
                Text("\(name.count)/\(Self.limit)")
                    .font(Theme.Typeface.caption.monospacedDigit())
                    .foregroundStyle(Theme.muted)
                    .dynamicTypeSize(...Theme.denseTypeLimit)
                    .accessibilityLabel("\(name.count) of \(Self.limit) characters")
            }
            .textInputAutocapitalization(.words)
            .submitLabel(.continue)
            .focused($focused)
            .onSubmit { if !trimmed.isEmpty { onNext() } }
        } footer: {
            PrimaryButton(title: "Continue", isEnabled: !trimmed.isEmpty, showsChevron: true, action: onNext)
        }
        .onAppear {
            name = model.answer(DogProfile.Key.name) ?? ""
            focused = true
        }
        .onChange(of: name) { _, value in
            if value.count > Self.limit { name = String(value.prefix(Self.limit)) }
            model.setAnswer(trimmed.isEmpty ? nil : trimmed, for: DogProfile.Key.name)
        }
    }
}
