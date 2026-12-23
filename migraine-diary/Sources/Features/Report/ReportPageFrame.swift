import SwiftUI

/// A US Letter page: white, with the margin, and the footer every page carries.
struct ReportPageFrame<Content: View>: View {
    let page: Int
    let pageCount: Int
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            content
            Spacer(minLength: 0)
            Rectangle().fill(Theme.Print.rule).frame(height: Theme.Print.ruleWidth)
            HStack {
                Text("A personal diary kept by the patient with \(AppConfig.name). Not a diagnosis.")
                Spacer()
                Text("Page \(page) of \(pageCount)")
            }
            .font(Theme.Print.small)
            .foregroundStyle(Theme.Print.muted)
            .padding(.top, Theme.Print.gapRow)
        }
        .padding(Theme.Print.margin)
        .frame(width: Theme.Print.pageSize.width, height: Theme.Print.pageSize.height, alignment: .topLeading)
        .background(Theme.Print.page)
        .environment(\.colorScheme, .light)
    }
}
