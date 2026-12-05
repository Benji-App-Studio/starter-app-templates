import SwiftUI

/// Words the person does not want to read. A line containing one is left out of the feed,
/// practice and reminders.
struct MutedContentView: View {
    @Environment(FeedSettings.self) private var settings
    @State private var adds = false
    @State private var removals = 0

    private var words: [String] { settings.state.mutedWords }

    var body: some View {
        Group {
            if words.isEmpty {
                VStack(spacing: Theme.Spacing.lg) {
                    Spacer()
                    Image(systemName: "speaker.slash")
                        .font(.system(size: 52, weight: .light))
                        .foregroundStyle(Theme.accent)
                        .accessibilityHidden(true)
                    StepHeading(title: "Nothing muted yet", subtitle: "Mute a word and lines that contain it stay out of your feed, practice and reminders.")
                    Spacer()
                    PrimaryButton(title: "Add muted content") { adds = true }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.md)
            } else {
                List {
                    Section {
                        ForEach(words, id: \.self) { word in
                            Text(word)
                        }
                        .onDelete { offsets in
                            settings.state.mutedWords.remove(atOffsets: offsets)
                            removals += 1
                        }
                    } footer: {
                        Text("Swipe a word to unmute it.")
                    }
                }
                .profileList()
            }
        }
        .background(Theme.background)
        .navigationTitle("Muted content")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button("Add") { adds = true }
            }
        }
        .sheet(isPresented: $adds) { AddMutedSheet() }
        .sensoryFeedback(.impact(weight: .light), trigger: removals)
    }
}
