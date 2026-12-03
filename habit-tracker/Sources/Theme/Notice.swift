import SwiftUI

/// A titled message for a plain OK alert (purchase errors, restore results).
struct Notice: Equatable {
    /// How the outcome feels, which picks the haptic that plays with the alert.
    enum Tone { case info, warning, failure }

    let title: String
    let message: String
    var tone: Tone = .info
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
            // Good news already has its own haptic (Pro unlocking), so only problems play one here.
            .sensoryFeedback(trigger: notice) { _, new in
                switch new?.tone {
                case .warning: .warning
                case .failure: .error
                default: nil
                }
            }
            .alert(notice?.title ?? "", isPresented: $isPresented, presenting: notice) { _ in
                Button("OK", role: .cancel) { notice = nil }
            } message: { notice in
                Text(notice.message)
            }
    }
}
