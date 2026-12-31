import SwiftUI

extension View {
    /// Resolves `Route` values to their screens, so any tab can push a course, a command or a walk.
    func appDestinations() -> some View {
        navigationDestination(for: Route.self) { route in
            Group {
                switch route {
                case .course(let id): CourseView(courseID: id)
                case .command(let id): CommandView(commandID: id)
                case .catalog(let kind): CatalogView(kind: kind)
                case .commands: CommandsCatalogView()
                case .article(let id): ArticleView(articleID: id)
                case .walk(let id): WalkDetailView(walkID: id)
                }
            }
            .pushedPage()
        }
    }
}
