import SwiftUI

/// Self Care, as the reference: topic tabs, guided routines (the first is free, the rest open with
/// Pro) and short reads in sections. A read opens full screen; a routine opens its detail.
struct SelfCareView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var topic: SelfCareTopic = .discover
    @State private var article: Article?
    @State private var path: [Routine] = []

    private var sections: [(title: String, articles: [Article])] {
        let articles = ArticleLibrary.articles(in: topic)
        var order: [String] = []
        for article in articles where !order.contains(article.section) {
            order.append(article.section)
        }
        return order.map { section in (section, articles.filter { $0.section == section }) }
    }

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                    ScrollView(.horizontal) {
                        HStack(spacing: Theme.Spacing.xs) {
                            ForEach(SelfCareTopic.allCases) { item in
                                Chip(title: item.title, isSelected: topic == item) { topic = item }
                            }
                        }
                        .padding(.horizontal, Theme.Spacing.gutter)
                    }
                    .scrollIndicators(.hidden)

                    if topic == .discover || topic == .symptoms {
                        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                            SectionHeader(title: "Move with your cycle")
                                .padding(.horizontal, Theme.Spacing.gutter)
                            ScrollView(.horizontal) {
                                HStack(spacing: Theme.Spacing.sm) {
                                    ForEach(RoutineLibrary.all) { routine in
                                        Button { open(routine) } label: {
                                            RoutineCard(routine: routine, isLocked: !routine.isFree && !model.isPro)
                                        }
                                        .buttonStyle(PressStyle())
                                    }
                                }
                                .padding(.horizontal, Theme.Spacing.gutter)
                            }
                            .scrollIndicators(.hidden)
                        }
                    }

                    ForEach(sections, id: \.title) { section in
                        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                            SectionHeader(title: section.title)
                                .padding(.horizontal, Theme.Spacing.gutter)
                            ScrollView(.horizontal) {
                                HStack(spacing: Theme.Spacing.sm) {
                                    ForEach(section.articles) { item in
                                        Button { article = item } label: {
                                            ArticleTile(article: item)
                                        }
                                        .buttonStyle(PressStyle())
                                    }
                                }
                                .padding(.horizontal, Theme.Spacing.gutter)
                            }
                            .scrollIndicators(.hidden)
                        }
                    }

                    DiaryCard { model.openLog() }
                        .padding(.horizontal, Theme.Spacing.gutter)
                }
                .padding(.bottom, Theme.Spacing.xl)
                .animation(Motion.animation(Motion.screen, reduceMotion: reduceMotion), value: topic)
            }
            .background(Theme.background)
            .navigationTitle("Self Care")
            .navigationDestination(for: Routine.self) { routine in
                RoutineDetail(routine: routine)
            }
            .fullScreenCover(item: $article) { article in
                ArticleReader(article: article)
            }
        }
        .sensoryFeedback(.selection, trigger: topic)
    }

    private func open(_ routine: Routine) {
        if routine.isFree || model.isPro {
            path.append(routine)
        } else {
            model.presentPaywall(.routine)
        }
    }
}
