import SwiftUI

/// "1. Why dogs bark · 3 min · Reading", led by a disc that says where the lesson stands: a tick
/// when done, play on the next one, a lock or a crown otherwise. The next lesson sits on a soft
/// accent card with faint bones; the others are plain rows on the sheet.
struct LessonRow: View {
    let number: Int
    let lesson: Lesson
    let state: LessonRowState
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.md) {
                Image(systemName: symbol)
                    .font(.system(size: 17, weight: .bold))
                    .foregroundStyle(symbolInk)
                    .frame(width: Theme.Size.lessonDisc, height: Theme.Size.lessonDisc)
                    .background(discFill, in: .circle)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text("\(number). \(lesson.title)")
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(isOpen ? Theme.ink : Theme.muted)
                        .fixedSize(horizontal: false, vertical: true)
                    Text("\(lesson.minutes) min · \(lesson.checklist == nil ? "Reading" : "Checklist")")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                }
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.sm)
            .frame(minHeight: Theme.Size.lessonRow)
            .background {
                if state == .next {
                    ZStack {
                        Theme.accentSoft
                        BoneBackdrop(placement: .top)
                    }
                    .clipShape(.rect(cornerRadius: Theme.Radius.row))
                }
            }
            .contentShape(.rect(cornerRadius: Theme.Radius.row))
        }
        .buttonStyle(PressStyle())
        .accessibilityElement(children: .combine)
        .accessibilityValue(value)
    }

    private var isOpen: Bool { state == .done || state == .next }

    private var symbol: String {
        switch state {
        case .done: "checkmark"
        case .next: "play.fill"
        case .locked: "lock.fill"
        case .pro: "crown.fill"
        }
    }

    private var discFill: Color {
        switch state {
        case .done: Theme.mint
        case .next: Theme.accent
        case .locked: Theme.well
        case .pro: Theme.sun
        }
    }

    private var symbolInk: Color {
        switch state {
        case .done: Theme.onMint
        case .next: Theme.onAccent
        case .locked: Theme.muted
        case .pro: Theme.onSun
        }
    }

    private var value: String {
        switch state {
        case .done: "Done"
        case .next: "Ready"
        case .locked: "Opens after the previous lesson"
        case .pro: "Included with a subscription"
        }
    }
}
