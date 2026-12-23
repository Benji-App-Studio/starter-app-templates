import SwiftUI

/// Shown when the chosen topic has nothing to page through (no favorites yet, no own lines,
/// or everything muted). Says why and offers the way out.
struct EmptyFeedCard: View {
    let selection: String
    let onGeneral: () -> Void
    let onWrite: () -> Void

    private var title: String {
        switch selection {
        case FeedSelection.favorites: "No favorites yet"
        case FeedSelection.own: "Nothing of your own yet"
        default: "Nothing to show here"
        }
    }

    private var message: String {
        switch selection {
        case FeedSelection.favorites: "Tap the heart on a line you like and it is kept here."
        case FeedSelection.own: "Write an affirmation in your own words and it joins your feed."
        default: "Your muted words hide every line in this topic. Pick another topic, or edit muted content in Profile."
        }
    }

    var body: some View {
        ZStack {
            Backdrop()
            VStack(spacing: Theme.Spacing.lg) {
                Image(selection == FeedSelection.own ? "art-pen" : "art-books")
                    .resizable()
                    .scaledToFit()
                    .frame(height: Theme.Size.spotArt)
                    .accessibilityHidden(true)
                StepHeading(title: title, subtitle: message)
                VStack(spacing: Theme.Spacing.xs) {
                    if selection == FeedSelection.own {
                        PrimaryButton(title: "Write one", action: onWrite)
                    }
                    if selection == FeedSelection.own {
                        TextLinkButton(title: "Back to General", action: onGeneral)
                    } else {
                        PrimaryButton(title: "Back to General", action: onGeneral)
                    }
                }
            }
            .padding(.horizontal, Theme.Spacing.section)
        }
    }
}
