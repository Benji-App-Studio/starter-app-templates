import SwiftUI

/// Draws the report pages into a PDF file on the phone with ImageRenderer. Nothing is uploaded;
/// the file sits in the app's temporary folder until it is shared.
enum DoctorReport {
    static func make(_ content: ReportContent) -> URL? {
        let stamp = content.made.formatted(.iso8601.year().month().day())
        let url = FileManager.default.temporaryDirectory.appending(path: "\(AppConfig.name) report \(stamp).pdf")
        var box = CGRect(origin: .zero, size: Theme.Print.pageSize)
        guard let pdf = CGContext(url as CFURL, mediaBox: &box, nil) else { return nil }
        draw(ReportSummaryPage(content: content), into: pdf)
        for (index, rows) in content.rowPages.enumerated() {
            draw(ReportListPage(rows: rows, page: index + 2, pageCount: content.pageCount,
                                includeNotes: content.includeNotes), into: pdf)
        }
        pdf.closePDF()
        return url
    }

    private static func draw<Page: View>(_ page: Page, into pdf: CGContext) {
        let renderer = ImageRenderer(content: page)
        renderer.proposedSize = ProposedViewSize(Theme.Print.pageSize)
        renderer.render { _, render in
            pdf.beginPDFPage(nil)
            render(pdf)
            pdf.endPDFPage()
        }
    }
}
