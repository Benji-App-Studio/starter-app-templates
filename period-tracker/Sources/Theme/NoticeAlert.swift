import SwiftUI

/// Presents a `Notice` as a system alert.
struct NoticeAlert: ViewModifier {
    @Binding var notice: Notice?
    @State private var isPresented = false

    func body(content: Content) -> some View {
        content
            .onChange(of: notice) { _, new in isPresented = new != nil }
            .alert(notice?.title ?? "", isPresented: $isPresented, presenting: notice) { _ in
                Button("OK", role: .cancel) { notice = nil }
            } message: { notice in
                Text(notice.message)
            }
    }
}
