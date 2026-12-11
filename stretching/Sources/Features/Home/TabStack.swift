import SwiftUI

/// One tab's navigation stack, with the shared header (avatar and name, gear) and the routes every
/// tab can open: a class, a program, a program day and a category.
struct TabStack<Content: View>: View {
    @ViewBuilder let content: Content
    @Environment(AppModel.self) private var model

    var body: some View {
        NavigationStack {
            content
                .background(Theme.background)
                .toolbar {
                    ToolbarItem(placement: .topBarLeading) {
                        Button { model.showsProfile = true } label: {
                            HStack(spacing: Theme.Spacing.xs) {
                                UserAvatar()
                                Text(model.displayName)
                                    .font(Theme.Typeface.headline)
                                    .foregroundStyle(Theme.ink)
                                    .lineLimit(1)
                            }
                        }
                        .accessibilityLabel("Profile, \(model.displayName)")
                    }
                    .sharedBackgroundVisibility(.hidden)
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Settings", systemImage: "gearshape") { model.showsSettings = true }
                    }
                }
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
}
