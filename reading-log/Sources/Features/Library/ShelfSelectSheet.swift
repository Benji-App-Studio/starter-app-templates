import SwiftData
import SwiftUI

/// "Shelves": pick which shelf the library shows. The four status shelves, then the reader's own,
/// then a way to manage them.
struct ShelfSelectSheet: View {
    @Environment(AppModel.self) private var model
    @Environment(LibraryRouter.self) private var router
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Shelf.createdAt) private var shelves: [Shelf]

    private var filters: [ShelfFilter] {
        [.all] + BookStatus.allCases.map { .status($0) } + shelves.map { .custom($0.name) }
    }

    var body: some View {
        VStack(spacing: 0) {
            SheetHeader(title: "Shelves", symbol: "square.stack.3d.up.fill") { dismiss() }
            ScrollView {
                VStack(spacing: 0) {
                    ForEach(filters, id: \.self) { filter in
                        Button {
                            model.library.shelf = filter
                            dismiss()
                        } label: {
                            HStack {
                                Text(filter.title)
                                    .font(Theme.Typeface.body)
                                    .foregroundStyle(Theme.ink)
                                Spacer()
                                if model.library.shelf == filter {
                                    Image(systemName: "checkmark")
                                        .font(.body.weight(.semibold))
                                        .foregroundStyle(Theme.accent)
                                }
                            }
                            .frame(minHeight: Theme.Size.primaryButton)
                            .contentShape(.rect)
                        }
                        .buttonStyle(PressStyle())
                        .accessibilityAddTraits(model.library.shelf == filter ? .isSelected : [])
                        Rectangle().fill(Theme.hairline).frame(height: Theme.Stroke.hairline)
                    }
                    Button {
                        dismiss()
                        router.path.append(LibraryRoute.shelves)
                    } label: {
                        HStack {
                            Text("Manage your shelves")
                                .font(Theme.Typeface.headline)
                                .foregroundStyle(Theme.accent)
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.footnote.weight(.bold))
                                .foregroundStyle(Theme.muted)
                        }
                        .frame(minHeight: Theme.Size.primaryButton)
                        .contentShape(.rect)
                    }
                    .buttonStyle(PressStyle())
                }
                .padding(.horizontal, Theme.Spacing.gutter)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .background(Theme.surface.ignoresSafeArea())
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
        .dynamicTypeSize(...Theme.typeLimit)
        .sensoryFeedback(.selection, trigger: model.library.shelf)
    }
}
