import SwiftData
import SwiftUI

/// The field above the tabs. After a change it says what happened and offers the way back.
struct QuickAdd: View {
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            if let message = model.message {
                HStack {
                    Text(message.text)
                        .font(Theme.Typeface.subheadline.weight(.semibold))
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                    Spacer(minLength: Theme.Spacing.xs)
                    if let undo = message.undo {
                        Button("Undo") {
                            model.arriving = nil
                            withAnimation(Motion.step) { undo.run(in: context) }
                            model.message = nil
                        }
                        .font(Theme.Typeface.subheadline.weight(.bold))
                        .frame(minWidth: 56, minHeight: Theme.Size.target)
                        .contentShape(.rect)
                    }
                }
                .id(message.id)
                .transition(push)
            } else {
                Button(action: add) {
                    HStack(spacing: Theme.Spacing.xs) {
                        Image(systemName: "plus").font(.subheadline.weight(.bold))
                        Text(model.tab == .basket ? "Put something in the basket" : "Hang something on the line")
                            .font(Theme.Typeface.subheadline.weight(.semibold))
                            .lineLimit(1)
                            .minimumScaleFactor(0.75)
                        Spacer(minLength: 0)
                    }
                    .frame(maxWidth: .infinity, minHeight: Theme.Size.target)
                    .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .transition(push)
            }
        }
        .foregroundStyle(Theme.ink)
        .padding(.horizontal, Theme.Spacing.md)
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .animation(reduceMotion ? Motion.still : Motion.step, value: model.message?.id)
        .task(id: model.message?.id) {
            guard let message = model.message else { return }
            AccessibilityNotification.Announcement(message.text).post()
            try? await Task.sleep(for: .seconds(6))
            if !Task.isCancelled { model.message = nil }
        }
    }

    private var push: AnyTransition { reduceMotion ? .opacity : .push(from: .bottom) }

    private func add() {
        model.editor = model.tab == .basket ? .newInBasket : .new(day: max(model.selectedDay, model.today), start: nil)
    }
}
