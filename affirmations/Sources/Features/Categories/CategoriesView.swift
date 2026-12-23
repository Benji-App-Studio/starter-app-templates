import SwiftData
import SwiftUI

/// "What do you want to focus on?": search, your own mix, then every topic as a tile.
/// Picking one changes the feed and closes the sheet. Premium topics open the paywall.
struct CategoriesView: View {
    @Environment(AppModel.self) private var model
    @Environment(FeedSettings.self) private var settings
    @Environment(\.dismiss) private var dismiss
    @State private var query = ""
    @State private var buildsMix = false
    @State private var showsPaywall = false

    private let columns = Array(repeating: GridItem(.flexible(), spacing: Theme.Spacing.sm), count: 2)
    private var selection: String { settings.state.selection }
    private var isSearching: Bool { !query.trimmingCharacters(in: .whitespaces).isEmpty }

    private var matches: [LibraryCategory] {
        LibraryCategory.all.filter { $0.title.localizedStandardContains(query) }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                SheetHeader(title: "What do you want to focus on?", leading: SheetHeaderAction(title: "Cancel") { dismiss() })

                SearchField(text: $query, prompt: "Search topics")

                if isSearching {
                    if matches.isEmpty {
                        ContentUnavailableView.search(text: query)
                            .frame(maxWidth: .infinity)
                    } else {
                        grid(matches)
                    }
                } else {
                    PrimaryButton(title: "Make your own mix", action: openMix)

                    LazyVGrid(columns: columns, spacing: Theme.Spacing.sm) {
                        CategoryTile(title: "General", image: "tile-general", isSelected: selection == FeedSelection.general) {
                            pick(FeedSelection.general)
                        }
                        CategoryTile(title: "My favorites", image: "tile-favorites", isSelected: selection == FeedSelection.favorites) {
                            pick(FeedSelection.favorites)
                        }
                        CategoryTile(title: "My own affirmations", image: "tile-own", isSelected: selection == FeedSelection.own) {
                            pick(FeedSelection.own)
                        }
                        if !settings.state.mix.isEmpty {
                            CategoryTile(title: "My mix", image: "tile-\(settings.state.mix[0])", isSelected: selection == FeedSelection.mix, isLocked: !model.entitled) {
                                model.entitled ? pick(FeedSelection.mix) : (showsPaywall = true)
                            }
                        }
                    }

                    ForEach(LibrarySection.allCases) { section in
                        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                            Text(section.title)
                                .font(Theme.Typeface.title3)
                                .foregroundStyle(Theme.ink)
                                .accessibilityAddTraits(.isHeader)
                            grid(LibraryCategory.inSection(section))
                        }
                    }
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.xs)
            .padding(.bottom, Theme.Spacing.section)
        }
        .scrollDismissesKeyboard(.immediately)
        .background(Theme.background)
        .presentationDragIndicator(.visible)
        .sheet(isPresented: $buildsMix) {
            MixBuilderView { dismiss() }
        }
        .paywallSheet(isPresented: $showsPaywall)
        .sensoryFeedback(.selection, trigger: selection)
        .animation(Motion.quick, value: isSearching)
    }

    private func grid(_ topics: [LibraryCategory]) -> some View {
        LazyVGrid(columns: columns, spacing: Theme.Spacing.sm) {
            ForEach(topics) { topic in
                let locked = !topic.isFree && !model.entitled
                CategoryTile(title: topic.title, image: topic.tileImage, isSelected: selection == topic.id, isLocked: locked) {
                    if locked { showsPaywall = true } else { pick(topic.id) }
                }
            }
        }
    }

    private func pick(_ id: String) {
        settings.state.selection = id
        dismiss()
    }

    private func openMix() {
        if model.entitled { buildsMix = true } else { showsPaywall = true }
    }
}
