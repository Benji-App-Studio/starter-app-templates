import SwiftUI

/// How much Noa says and how loud. It works at once, so you can set it in the middle of a class.
struct VoiceSheet: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        @Bindable var model = model
        ScrollView {
            VStack(spacing: Theme.Spacing.md) {
                SheetHeader(title: "Noa's voice") { dismiss() }
                VStack(spacing: 0) {
                    ForEach(VoiceLevel.allCases) { level in
                        row(level)
                        if level != VoiceLevel.allCases.last {
                            Divider().padding(.horizontal, Theme.Spacing.md)
                        }
                    }
                }
                .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
                HStack(spacing: Theme.Spacing.sm) {
                    Image(systemName: "speaker.fill").accessibilityHidden(true)
                    Slider(value: $model.voiceVolume, in: 0.1...1) { Text("Voice volume") }
                    Image(systemName: "speaker.wave.3.fill").accessibilityHidden(true)
                }
                .foregroundStyle(Theme.secondary)
                .card()
                .disabled(model.voiceLevel == .off)
                .opacity(model.voiceLevel == .off ? 0.45 : 1)
                Text("Your own music gets quieter while Noa talks, and comes back after.")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.lg)
        }
        .scrollBounceBehavior(.basedOnSize)
        .presentationBackground(Theme.background)
        .presentationDetents([.height(470), .large])
        .presentationDragIndicator(.visible)
        .animation(Motion.quick, value: model.voiceLevel)
    }

    private func row(_ level: VoiceLevel) -> some View {
        let isChosen = model.voiceLevel == level
        return Button { model.voiceLevel = level } label: {
            HStack(spacing: Theme.Spacing.sm) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(level.title)
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.ink)
                    Text(level.detail)
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                }
                .multilineTextAlignment(.leading)
                Spacer(minLength: 0)
                Image(systemName: isChosen ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(isChosen ? Theme.accent : Theme.outline)
                    .accessibilityHidden(true)
            }
            .padding(Theme.Spacing.md)
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityAddTraits(isChosen ? .isSelected : [])
    }
}
