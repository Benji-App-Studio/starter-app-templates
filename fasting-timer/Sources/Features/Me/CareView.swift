import SwiftUI

/// Who should not fast for long without a doctor, and what the app does about it.
struct CareView: View {
    @Environment(AppModel.self) private var model
    @Environment(FastingPreferences.self) private var preferences

    var body: some View {
        SheetPage(title: CareConfig.title) {
            Card {
                Text(CareConfig.text)
                if model.profile.needsCare { Text(CareConfig.limit).font(Theme.Typeface.strong) }
                if preferences.isShortenedForCare { Text("You had a longer candle before. The next one is \(CareConfig.longestHours) hours.") }
                Text(CareConfig.always)
            }
            .font(Theme.Typeface.body)
            .foregroundStyle(Theme.ink)
            RowCard {
                CareQuestions(answers: Bindable(model).answers)
            }
        }
    }
}

/// The questions about health. They are asked at the first start, and can be changed in Me at any time.
struct CareQuestions: View {
    @Binding var answers: [String: String]

    private var chosen: Set<String> { Self.chosen(answers) }
    private var isPregnant: Bool { Self.isPregnant(answers) }

    /// One of them is true.
    static func hasAnswer(_ answers: [String: String]) -> Bool {
        isPregnant(answers) || !chosen(answers).isDisjoint(with: CareConfig.concerns.map(\.id))
    }

    private static func chosen(_ answers: [String: String]) -> Set<String> { Set((answers[Profile.Key.concerns] ?? "").split(separator: ",").map(String.init)) }
    private static func isPregnant(_ answers: [String: String]) -> Bool { ["pregnant", "nursing"].contains(answers[Profile.Key.pregnancy] ?? "") }

    var body: some View {
        VStack(spacing: 0) {
            row("I am pregnant or nursing", isPregnant) { answers[Profile.Key.pregnancy] = isPregnant ? "no" : "pregnant" }
            ForEach(CareConfig.concerns, id: \.id) { concern in
                RowLine()
                row(concern.title, chosen.contains(concern.id)) {
                    var new = chosen.subtracting(["none"])
                    if new.remove(concern.id) == nil { new.insert(concern.id) }
                    answers[Profile.Key.concerns] = new.isEmpty ? "none" : new.sorted().joined(separator: ",")
                }
            }
        }
    }

    private func row(_ title: String, _ isOn: Bool, _ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                Text(title).font(Theme.Typeface.strong).foregroundStyle(Theme.ink).multilineTextAlignment(.leading).frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: isOn ? "checkmark.square.fill" : "square").font(.title3).foregroundStyle(isOn ? Theme.accentInk : Theme.secondary)
                    .contentTransition(.symbolEffect(.replace))
            }
            .frame(minHeight: 50)
            .contentShape(.rect)
        }
        .buttonStyle(SinkStyle())
        .sensoryFeedback(.selection, trigger: isOn)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }
}
