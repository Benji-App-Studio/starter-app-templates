import SwiftUI

/// The last spot on the shelf: a fanned stack of workbook covers.
struct WorkbooksTile: View {
    var width: CGFloat = Theme.Size.coverWidth

    var body: some View {
        let covers = WorkbookConfig.workbooks.prefix(3)
        ZStack {
            ForEach(Array(covers.enumerated()), id: \.element.id) { offset, workbook in
                JournalCover(coverID: workbook.coverID, band: workbook.band, width: width * 0.78)
                    .rotationEffect(.degrees(Double(offset - 1) * 7))
                    .offset(x: CGFloat(offset - 1) * width * 0.12, y: CGFloat(abs(offset - 1)) * 6)
            }
        }
        .frame(width: width, height: width * 4 / 3)
        .accessibilityHidden(true)
    }
}
