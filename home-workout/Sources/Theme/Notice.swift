import SwiftUI

/// A titled message for a plain OK alert (purchase errors, restore results).
struct Notice: Equatable {
    let title: String
    let message: String

    static let healthIsOff = Notice(title: "Apple Health is off",
                                    message: "Allow \(AppConfig.name) to save workouts in the Health app, under Sharing, then try again.")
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
            .alert(notice?.title ?? "", isPresented: $isPresented, presenting: notice) { _ in
                Button("OK", role: .cancel) { notice = nil }
            } message: { notice in
                Text(notice.message)
            }
    }
}
