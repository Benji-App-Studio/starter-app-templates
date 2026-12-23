import SwiftUI

/// A page of the record listing: date, length, pain, medication and, if chosen, notes.
struct ReportListPage: View {
    let rows: [ReportRow]
    let page: Int
    let pageCount: Int
    let includeNotes: Bool

    var body: some View {
        ReportPageFrame(page: page, pageCount: pageCount) {
            VStack(alignment: .leading, spacing: 0) {
                Text("Records")
                    .font(Theme.Print.pageTitle)
                    .foregroundStyle(Theme.Print.ink)
                    .padding(.bottom, Theme.Print.gap)
                line(date: "Started", length: "Length", pain: "Pain", medication: "Medication", notes: "Notes", header: true)
                ForEach(rows) { row in
                    line(date: row.date, length: row.length, pain: row.pain.map(String.init) ?? "–",
                         medication: row.medication, notes: row.notes, header: false)
                }
            }
        }
    }

    private func line(date: String, length: String, pain: String, medication: String, notes: String,
                      header: Bool) -> some View {
        VStack(spacing: 0) {
            HStack(alignment: .top, spacing: Theme.Print.gap) {
                Text(date).frame(width: Theme.Print.dateColumn, alignment: .leading)
                Text(length).frame(width: Theme.Print.lengthColumn, alignment: .leading)
                Text(pain).frame(width: Theme.Print.painColumn, alignment: .leading)
                Text(medication).frame(maxWidth: .infinity, alignment: .leading)
                if includeNotes {
                    Text(notes).frame(width: Theme.Print.notesColumn, alignment: .leading)
                }
            }
            .font(header ? Theme.Print.tableHeader : Theme.Print.table)
            .foregroundStyle(header ? Theme.Print.muted : Theme.Print.ink)
            .lineLimit(Theme.Print.rowLines)
            .padding(.vertical, Theme.Print.gapRow)
            Rectangle().fill(Theme.Print.rule).frame(height: Theme.Print.rowRuleWidth)
        }
    }
}
