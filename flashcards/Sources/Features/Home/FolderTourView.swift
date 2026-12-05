import SwiftUI

/// Three short pages about folders, opened from the Home tip.
struct FolderTourView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var page = 0

    private let pages: [(art: String, title: String, body: String)] = [
        ("art-stack", "Folders hold decks", "Put every deck for one subject or exam in one place."),
        ("art-cap", "Open a folder to study", "Each folder shows how many cards are waiting across its decks."),
        ("art-archive", "Move decks any time", "Long-press a deck and choose Move to put it in a folder or back on Home."),
    ]

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            TabView(selection: $page) {
                ForEach(pages.indices, id: \.self) { index in
                    VStack(spacing: Theme.Spacing.md) {
                        Image(pages[index].art)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 140, height: 140)
                            .accessibilityHidden(true)
                        Text(pages[index].title)
                            .font(Theme.Typeface.title)
                            .foregroundStyle(Theme.ink)
                        Text(pages[index].body)
                            .font(Theme.Typeface.body)
                            .foregroundStyle(Theme.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .always))
            .indexViewStyle(.page(backgroundDisplayMode: .always))

            PrimaryButton(title: page == pages.count - 1 ? "Got it" : "Next") {
                if page == pages.count - 1 { dismiss() } else { withAnimation(Motion.step) { page += 1 } }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.md)
        }
        .padding(.top, Theme.Spacing.xl)
        .background(Theme.background)
        .presentationDetents([.medium, .large])
        .haptic(.selection, trigger: page)
    }
}
