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
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundStyle(Theme.Print.ink)
                    .padding(.bottom, 8)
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
            HStack(alignment: .top, spacing: 8) {
                Text(date).frame(width: 96, alignment: .leading)
                Text(length).frame(width: 56, alignment: .leading)
                Text(pain).frame(width: 28, alignment: .leading)
                Text(medication).frame(maxWidth: .infinity, alignment: .leading)
                if includeNotes {
                    Text(notes).frame(width: 150, alignment: .leading)
                }
            }
            .font(.system(size: 8.5, weight: header ? .semibold : .regular))
            .foregroundStyle(header ? Theme.Print.muted : Theme.Print.ink)
            .lineLimit(3)
            .padding(.vertical, 6)
            Rectangle().fill(Theme.Print.rule).frame(height: 0.5)
        }
    }
}
