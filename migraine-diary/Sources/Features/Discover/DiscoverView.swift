import SwiftUI

/// Programs and Insights: short reads bundled with the app about keeping the diary and using it.
struct DiscoverView: View {
    enum Section: String, CaseIterable, Identifiable {
        case programs, insights
        var id: String { rawValue }
        var title: String { self == .programs ? "Programs" : "Insights" }
    }

    @State private var section: Section = .programs

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                    Picker("Section", selection: $section) {
                        ForEach(Section.allCases) { Text($0.title).tag($0) }
                    }
                    .pickerStyle(.segmented)
                    if section == .programs {
                        ForEach(Library.programs) { program in
                            NavigationLink(value: program) {
                                ProgramCard(program: program)
                            }
                            .buttonStyle(PressStyle())
                        }
                        .transition(.opacity)
                    } else {
                        ForEach(Library.articles) { article in
                            NavigationLink(value: article) {
                                ArticleCard(article: article)
                            }
                            .buttonStyle(PressStyle())
                        }
                        .transition(.opacity)
                    }
                    Text("General reading about keeping a diary. It is not medical advice; talk to your doctor about your own care.")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.faint)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Size.tabBar + Theme.Spacing.xl)
            }
            .background(Theme.background.ignoresSafeArea())
            .navigationTitle("Discover")
            .navigationDestination(for: Program.self) { ProgramView(program: $0) }
            .navigationDestination(for: Article.self) { ArticleView(article: $0) }
            .navigationDestination(for: Lesson.self) { LessonView(lesson: $0) }
            .motion(Motion.screen, value: section)
            .sensoryFeedback(.selection, trigger: section)
        }
    }
}
