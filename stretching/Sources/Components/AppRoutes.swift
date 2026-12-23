import SwiftUI

/// The pages any stack in the app can push: a class, a program day, a program, a category and a
/// titled list. Used by every tab and by sheets that host their own stack.
struct AppRoutes: ViewModifier {
    func body(content: Content) -> some View {
        content
            .navigationDestination(for: StretchClass.self) { item in
                ClassDetailView(item: item)
            }
            .navigationDestination(for: DayRoute.self) { route in
                if let program = Catalog.program(route.programID),
                   let item = program.days.first(where: { $0.number == route.day })?.stretchClass {
                    ClassDetailView(item: item, program: program, day: route.day)
                }
            }
            .navigationDestination(for: StretchProgram.self) { program in
                ProgramDetailView(program: program)
            }
            .navigationDestination(for: ClassCategory.self) { category in
                ClassListView(title: category.title, subtitle: category.blurb, classes: Catalog.classes(in: category))
            }
            .navigationDestination(for: ClassListRoute.self) { route in
                ClassListView(title: route.title, subtitle: nil, classes: route.classIDs.compactMap(Catalog.stretchClass))
            }
    }
}

extension View {
    func appRoutes() -> some View {
        modifier(AppRoutes())
    }
}
