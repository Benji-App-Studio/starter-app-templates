import SwiftUI

/// The pages any stack in the app can push: a class (also as a program day), a program, a category and
/// a titled list. Used by every tab and by sheets that host their own stack.
struct AppRoutes: ViewModifier {
    @Namespace private var space

    func body(content: Content) -> some View {
        content
            .environment(\.zoomSpace, space)
            .navigationDestination(for: ClassRoute.self) { route in
                if let item = Catalog.stretchClass(route.classID) {
                    ClassDetailView(item: item, program: route.programID.flatMap(Catalog.program), day: route.day)
                        .zoomsFrom(route.source)
                        .environment(\.zoomSpace, space)
                }
            }
            .navigationDestination(for: ProgramRoute.self) { route in
                if let program = Catalog.program(route.programID) {
                    ProgramDetailView(program: program)
                        .zoomsFrom(route.source)
                        .environment(\.zoomSpace, space)
                }
            }
            .navigationDestination(for: ClassCategory.self) { category in
                ClassListView(title: category.title, subtitle: category.blurb, classes: Catalog.classes(in: category))
                    .zoomsFrom(category.id)
                    .environment(\.zoomSpace, space)
            }
            .navigationDestination(for: ClassListRoute.self) { route in
                ClassListView(title: route.title, subtitle: nil, classes: route.classIDs.compactMap(Catalog.stretchClass))
                    .environment(\.zoomSpace, space)
            }
    }
}

extension View {
    func appRoutes() -> some View {
        modifier(AppRoutes())
    }
}
