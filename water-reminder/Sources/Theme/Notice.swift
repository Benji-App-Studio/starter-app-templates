import SwiftUI

/// A titled message for a plain OK alert (purchase errors, restore results).
struct Notice: Equatable {
    let title: String
    let message: String
}

extension View {
    /// Shows `notice` as an alert while it is non-nil and clears it when dismissed.
    func noticeAlert(_ notice: Binding<Notice?>) -> some View {
        modifier(NoticeAlert(notice: notice))
    }
}
