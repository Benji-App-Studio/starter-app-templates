import SwiftData
import SwiftUI

/// "Share": the session as a card. Sharing it the first time in a session earns leaves. The
/// switch under it turns this step off for next time.
struct ShareSessionStep: View {
    let outcome: SessionOutcome
    let onNext: () -> Void
    @Environment(AppModel.self) private var model
    @Environment(\.palette) private var palette
    @Environment(\.displayScale) private var displayScale
    @Query private var books: [Book]
    @State private var rendered: Image?
    @State private var rewarded = false

    static let reward = 25

    private var finished: Int { books.filter { $0.status == .finished }.count }

    private var coverImage: Image? {
        if let file = outcome.book.coverFile, let image = CoverStore.image(named: file) { return Image(uiImage: image) }
        if let sample = outcome.book.sampleCover { return Image(sample) }
        return nil
    }

    private var card: ShareCard {
        ShareCard(
            title: outcome.book.title, author: outcome.book.author, cover: coverImage,
            seconds: outcome.seconds, pages: outcome.pages, finished: finished, goal: model.yearlyBooks,
            accent: Theme.accent.color(in: palette)
        )
    }

    var body: some View {
        @Bindable var model = model
        WrapUpScaffold(title: "Share") {
            card
                .shadow(color: .black.opacity(0.12), radius: 18, y: 8)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Session card: \(ReadingFormat.hoursMinutes(outcome.seconds)) read, \(outcome.pages) pages, \(outcome.book.title)")

            HStack(spacing: Theme.Spacing.xs) {
                Text("Share your session")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.muted)
                if rewarded {
                    Label("Earned", systemImage: "checkmark.circle.fill")
                        .font(Theme.Typeface.label)
                        .foregroundStyle(Theme.forest)
                        .transition(.opacity)
                } else {
                    Text("+\(Self.reward)")
                        .font(Theme.Typeface.label)
                        .foregroundStyle(Theme.forest)
                    Image(systemName: "leaf.fill")
                        .font(.caption)
                        .foregroundStyle(Theme.forest)
                }
            }
            .animation(Motion.quick, value: rewarded)

            Toggle("Show share screen next time", isOn: $model.showsShareAfterSession)
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.ink)
                .tint(Theme.accent)
                .padding(.horizontal, Theme.Spacing.md)
                .frame(minHeight: Theme.Size.primaryButton)
                .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.row))
        } footer: {
            if let rendered {
                ShareLink(
                    item: rendered,
                    message: Text("My reading session, tracked with \(AppConfig.name)"),
                    preview: SharePreview("Reading session", image: rendered)
                ) {
                    Label("Share", systemImage: "square.and.arrow.up")
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.onAccent)
                        .frame(maxWidth: .infinity)
                        .frame(height: Theme.Size.primaryButton)
                        .background(Theme.accent, in: .rect(cornerRadius: Theme.Radius.control))
                }
                .buttonStyle(PrimaryPressStyle())
                .simultaneousGesture(TapGesture().onEnded(reward))
            }
            LinkButton(title: "Continue", ink: Theme.ink, action: onNext)
        }
        .sensoryFeedback(.success, trigger: rewarded) { _, new in new }
        .sensoryFeedback(.impact(weight: .light), trigger: model.showsShareAfterSession)
        .task { render() }
    }

    private func render() {
        let renderer = ImageRenderer(content: card)
        renderer.scale = displayScale
        if let image = renderer.uiImage { rendered = Image(uiImage: image) }
    }

    private func reward() {
        guard !rewarded else { return }
        rewarded = true
        model.leaves += Self.reward
    }
}
