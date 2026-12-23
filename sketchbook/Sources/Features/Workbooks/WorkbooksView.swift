import SwiftData
import SwiftUI

/// The shelf of workbooks. Two are free; Pro unlocks the rest.
struct WorkbooksView: View {
    let onOpened: (Journal) -> Void
    @Environment(AppModel.self) private var model
    @Query private var journals: [Journal]
    @State private var selected: Workbook?

    private let columns = [GridItem(.adaptive(minimum: 150), spacing: Theme.Spacing.md)]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                Text("Short drawing courses. Getting one adds a journal with an exercise on every page.")
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.secondary)
                LazyVGrid(columns: columns, spacing: Theme.Spacing.lg) {
                    ForEach(WorkbookConfig.workbooks) { workbook in
                        Button { selected = workbook } label: {
                            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                                JournalCover(coverID: workbook.coverID, band: workbook.band, width: 150)
                                Text(workbook.title)
                                    .font(Theme.Typeface.headline)
                                    .foregroundStyle(Theme.ink)
                                Text(status(workbook))
                                    .font(Theme.Typeface.caption.weight(.semibold))
                                    .foregroundStyle(owned(workbook) != nil ? Theme.secondary : Theme.ink)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .buttonStyle(PressStyle())
                        .accessibilityElement(children: .combine)
                    }
                }
            }
            .padding(Theme.Spacing.gutter)
        }
        .background(Theme.background)
        .navigationTitle("Workbooks")
        .sheet(item: $selected) { workbook in
            WorkbookDetailSheet(workbook: workbook, owned: owned(workbook)) { journal in
                selected = nil
                onOpened(journal)
            }
            .dynamicTypeSize(...Theme.typeLimit)
        }
    }

    private func owned(_ workbook: Workbook) -> Journal? {
        journals.first { $0.workbookID == workbook.id }
    }

    private func status(_ workbook: Workbook) -> String {
        if owned(workbook) != nil { return "On your shelf" }
        if workbook.isFree { return "Free" }
        return model.entitled ? "Included with Pro" : "Pro"
    }
}
