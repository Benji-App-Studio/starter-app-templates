import SwiftUI

/// "Options": how the books are sorted, grid or pages, and which statuses to hide.
struct LibraryOptionsSheet: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        @Bindable var model = model
        VStack(spacing: 0) {
            SheetHeader(title: "Options") { dismiss() }
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                    SectionLabel(title: "Sort books")
                    VStack(spacing: Theme.Spacing.xs) {
                        ForEach(LibrarySort.allCases) { sort in
                            sortRow(sort)
                        }
                    }
                    SectionLabel(title: "Show")
                        .padding(.top, Theme.Spacing.xs)
                    VStack(spacing: 0) {
                        Toggle("Show grid view", isOn: $model.library.showsGrid)
                            .frame(minHeight: Theme.Size.tapTarget + Theme.Spacing.xs)
                        Toggle("Hide finished books", isOn: $model.library.hidesFinished)
                            .frame(minHeight: Theme.Size.tapTarget + Theme.Spacing.xs)
                        Toggle("Hide unstarted books", isOn: $model.library.hidesUnstarted)
                            .frame(minHeight: Theme.Size.tapTarget + Theme.Spacing.xs)
                        Toggle("Hide abandoned books", isOn: $model.library.hidesAbandoned)
                            .frame(minHeight: Theme.Size.tapTarget + Theme.Spacing.xs)
                    }
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.ink)
                    .tint(Theme.accent)
                    .toggleStyle(.switch)
                    .padding(.horizontal, Theme.Spacing.md)
                    .background(Theme.well, in: .rect(cornerRadius: Theme.Radius.row))
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.md)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            PrimaryButton(title: "Done") { dismiss() }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.sm)
                .background(Theme.surface)
        }
        .background(Theme.surface.ignoresSafeArea())
        .presentationDragIndicator(.visible)
        .dynamicTypeSize(...Theme.typeLimit)
        .sensoryFeedback(.selection, trigger: model.library.sort)
        .sensoryFeedback(.selection, trigger: model.library.reversed)
        .sensoryFeedback(.impact(weight: .light), trigger: model.library.showsGrid)
        .sensoryFeedback(.impact(weight: .light), trigger: model.library.hidesFinished)
        .sensoryFeedback(.impact(weight: .light), trigger: model.library.hidesUnstarted)
        .sensoryFeedback(.impact(weight: .light), trigger: model.library.hidesAbandoned)
    }

    private func sortRow(_ sort: LibrarySort) -> some View {
        let isActive = model.library.sort == sort
        return VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Text(sort.title)
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
            HStack(spacing: Theme.Spacing.xs) {
                Chip(title: sort.orderTitles.forward, isSelected: isActive && !model.library.reversed) {
                    model.library.sort = sort
                    model.library.reversed = false
                }
                Chip(title: sort.orderTitles.reverse, isSelected: isActive && model.library.reversed) {
                    model.library.sort = sort
                    model.library.reversed = true
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Theme.Spacing.sm)
        .background(isActive ? Theme.accentSoft : Theme.clear, in: .rect(cornerRadius: Theme.Radius.row))
        .animation(Motion.quick, value: isActive)
    }
}
