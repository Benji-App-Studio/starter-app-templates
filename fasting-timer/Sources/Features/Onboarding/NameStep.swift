import SwiftUI

/// The preferred name, up to 30 characters: centred text on an underline, the counter under it.
struct NameStep: View {
    let title: String
    let subtitle: String?
    let onNext: () -> Void

    @Environment(AppModel.self) private var model
    @State private var name = ""
    @FocusState private var focused: Bool

    private static let limit = 30
    private var trimmed: String { name.trimmingCharacters(in: .whitespaces) }

    var body: some View {
        StepScaffold(title: title, subtitle: subtitle, placement: .bottom) {
            VStack(spacing: Theme.Spacing.xs) {
                TextField("Your name", text: $name)
                    .font(Theme.Typeface.title2)
                    .multilineTextAlignment(.center)
                    .textContentType(.givenName)
                    .submitLabel(.continue)
                    .focused($focused)
                    .onSubmit { if !trimmed.isEmpty { onNext() } }
                    .padding(.vertical, Theme.Spacing.sm)
                Rectangle()
                    .fill(focused ? Theme.accent : Theme.hairline)
                    .frame(height: Theme.Stroke.selected)
                    .animation(Motion.quick, value: focused)
                Text("\(name.count)/\(Self.limit)")
                    .font(Theme.Typeface.caption.monospacedDigit())
                    .foregroundStyle(Theme.muted)
                    .frame(maxWidth: .infinity, alignment: .trailing)
                    .dynamicTypeSize(...Theme.denseTypeLimit)
                    .accessibilityLabel("\(name.count) of \(Self.limit) characters")
            }
            .padding(.bottom, Theme.Spacing.md)
        } footer: {
            PrimaryButton(title: "Continue", isEnabled: !trimmed.isEmpty, action: onNext)
        }
        .onAppear {
            name = model.answer(Profile.Key.name) ?? ""
            focused = true
        }
        .onChange(of: name) { _, value in
            if value.count > Self.limit { name = String(value.prefix(Self.limit)) }
            model.setAnswer(trimmed.isEmpty ? nil : trimmed, for: Profile.Key.name)
        }
    }
}
