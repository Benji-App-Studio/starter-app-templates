import SwiftUI

/// A titled message for a plain OK alert (purchase errors, restore results).
nonisolated struct Notice: Equatable {
    let title: String
    let message: String
}

extension View {
    /// Shows `notice` as an alert while it is non-nil and clears it when dismissed.
    func noticeAlert(_ notice: Binding<Notice?>) -> some View {
        modifier(NoticeAlert(notice: notice))
    }
}

private struct NoticeAlert: ViewModifier {
    @Binding var notice: Notice?
    @State private var isPresented = false

    func body(content: Content) -> some View {
        content
            .onChange(of: notice) { _, new in isPresented = new != nil }
            .onChange(of: isPresented) { _, isShown in if !isShown { notice = nil } }
            .alert(notice?.title ?? "", isPresented: $isPresented, presenting: notice) { _ in
                Button("OK", role: .cancel) {}
            } message: { notice in
                Text(notice.message)
            }
    }
}
