import SwiftUI

extension View {
    /// Shows `notice` as an alert while it is non-nil and clears it when dismissed.
    func noticeAlert(_ notice: Binding<Notice?>) -> some View {
        modifier(NoticeAlert(notice: notice))
    }
}
