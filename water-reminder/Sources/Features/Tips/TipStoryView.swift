import SwiftUI

/// A tip as a short story on its own colour: tap the right side to go on, the left to go back.
/// The last page says "Tip learned!" and marks the tip as read.
struct TipStoryView: View {
    let tip: Tip

    @Environment(Rewards.self) private var rewards
    @Environment(HydrationSettings.self) private var settings
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var index = 0
    @State private var confetti = 0

    private let ink = Color(light: 0x13253F, dark: 0x13253F)
    private var finished: Bool { index >= tip.pages.count }

    var body: some View {
        ZStack {
            Color(light: tip.tint, dark: tip.tint).ignoresSafeArea()
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                HStack {
                    TextAction(title: "LEAVE", color: ink.opacity(0.7)) { dismiss() }
                    Spacer()
                }
                StoryProgress(count: tip.pages.count, index: index)
                if finished { done } else { page }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.sm)
            ConfettiBurst(trigger: confetti, enabled: settings.animations).ignoresSafeArea()
        }
        .animation(reduceMotion ? nil : Motion.step, value: index)
        .haptic(.impact(weight: .light), trigger: index, enabled: settings.haptics)
        .presentationDetents([.large])
        .presentationCornerRadius(Theme.Radius.sheet)
        .presentationDragIndicator(.hidden)
    }

    private var page: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            if index == 0 {
                Text(tip.title)
                    .font(Theme.Typeface.display)
                    .foregroundStyle(ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Text(tip.pages[index])
                .font(index == 0 ? Theme.Typeface.body : Theme.Typeface.title2)
                .foregroundStyle(ink.opacity(index == 0 ? 0.8 : 1))
                .fixedSize(horizontal: false, vertical: true)
                .id(index)
                .transition(Motion.stepTransition(reduceMotion: reduceMotion))
            Spacer(minLength: 0)
            Image(decorative: tip.art)
                .resizable()
                .scaledToFit()
                .clipShape(.rect(cornerRadius: Theme.Radius.card))
                .frame(maxWidth: .infinity)
        }
        .contentShape(.rect)
        .overlay {
            HStack(spacing: 0) {
                Color.clear.contentShape(.rect).onTapGesture(perform: back)
                    .accessibilityLabel("Previous page").accessibilityAddTraits(.isButton)
                Color.clear.contentShape(.rect).onTapGesture(perform: next)
                    .accessibilityLabel("Next page").accessibilityAddTraits(.isButton)
            }
        }
    }

    private var done: some View {
        VStack(spacing: Theme.Spacing.lg) {
            Text("Tip learned!")
                .font(Theme.Typeface.display)
                .foregroundStyle(ink)
            TipCard(tip: tip, isRead: true)
                .frame(width: Theme.Size.tipDoneWidth, height: Theme.Size.tipDoneHeight)
                .overlay {
                    RoundedRectangle(cornerRadius: Theme.Radius.card)
                        .strokeBorder(.white, lineWidth: Theme.Stroke.plan * 2)
                }
                .shadow(color: ink.opacity(0.18), radius: Theme.Spacing.md, y: Theme.Spacing.xs)
                .overlay(alignment: .bottomTrailing) {
                    Image(decorative: "trophy")
                        .resizable()
                        .scaledToFit()
                        .frame(width: Theme.Size.trophy)
                        .offset(x: Theme.Spacing.section, y: Theme.Spacing.lg)
                        .accessibilityHidden(true)
                }
            Spacer()
            ShareLink(item: "\(tip.title): a hydration tip from \(AppConfig.name).") {
                Label("TELL FRIENDS", systemImage: "hands.clap.fill")
                    .font(Theme.Typeface.buttonLarge)
                    .tracking(0.6)
                    .foregroundStyle(.white)
                    .padding(.horizontal, Theme.Spacing.xl)
                    .frame(minWidth: Theme.Size.pillWidth + Theme.Spacing.section, minHeight: Theme.Size.pillButtonLarge)
                    .background(ink, in: .capsule)
            }
            .buttonStyle(PressStyle())
            TextAction(title: "DONE", color: ink.opacity(0.7)) { dismiss() }
        }
        .frame(maxWidth: .infinity)
        .padding(.bottom, Theme.Spacing.md)
        .transition(.opacity)
        .onAppear {
            rewards.markRead(tip)
            confetti += 1
        }
    }

    private func next() { index = min(tip.pages.count, index + 1) }
    private func back() { index = max(0, index - 1) }
}
