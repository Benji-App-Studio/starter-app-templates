import SwiftUI

extension View {
    /// Shows `toast` at the bottom for a few seconds, `room` above the edge.
    func toast(_ toast: Binding<ToastMessage?>, room: CGFloat = 0, action: @escaping () -> Void = {}) -> some View {
        modifier(ToastModifier(toast: toast, room: room, action: action))
    }
}

struct ToastModifier: ViewModifier {
    @Binding var toast: ToastMessage?
    let room: CGFloat
    let action: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content
            .overlay(alignment: .bottom) {
                if let current = toast {
                    ToastView(toast: current) {
                        action()
                        toast = nil
                    }
                    .padding(.bottom, room + Theme.Spacing.md)
                    .transition(reduceMotion ? .opacity : .move(edge: .bottom).combined(with: .opacity))
                    .task(id: current.id) {
                        try? await Task.sleep(for: .seconds(current.actionTitle == nil ? 2 : 4))
                        if toast?.id == current.id { toast = nil }
                    }
                }
            }
            .animation(Motion.step, value: toast)
            .haptic(.success, trigger: toast?.id) { _, new in new != nil }
    }
}
