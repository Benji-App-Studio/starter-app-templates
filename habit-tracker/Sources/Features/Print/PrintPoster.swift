import SwiftUI

/// What is shared: the print on its paper, with the habit, the number and the day under it.
struct PrintPoster: View {
    let print: FinishedSheet

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            PrintView(sheet: print.sheet, days: Double(PrintSheet.length))
            HStack(alignment: .lastTextBaseline) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(print.habitName)
                        .font(.custom("BricolageGrotesque-Bold", fixedSize: 24))
                        .lineLimit(2)
                    Text("\(PrintSheet.length) days, \(print.day.start.formatted(.dateTime.month(.wide).day().year()))")
                        .font(.system(size: 14))
                        .foregroundStyle(Theme.secondary)
                }
                Spacer(minLength: 16)
                Text("No. \(print.number)")
                    .font(.custom("BricolageGrotesque-SemiBold", fixedSize: 18))
            }
            .foregroundStyle(Theme.ink)
        }
        .padding(28)
        .frame(width: 400)
        .background(Theme.paper)
    }
}
