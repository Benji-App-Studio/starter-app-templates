import SwiftUI

/// The top of a list pushed inside a log sheet (foods, medicines): back on the left, the title.
struct LogPushHeader: View {
    let title: String
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        SheetHeader(title: title, symbol: "chevron.left", label: "Back", action: { dismiss() }) { EmptyView() }
    }
}
