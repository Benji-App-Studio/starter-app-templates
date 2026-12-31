import SwiftUI

/// Three quick questions (time, body area, class or program) and Noa's pick. Matches your level
/// and prefers classes you can open.
struct HelpMeChooseSheet: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var length: ClassLength?
    @State private var area: BodyArea?
    @State private var wantsProgram: Bool?

    private var step: Int {
        if length == nil { return 0 }
        if area == nil { return 1 }
        if wantsProgram == nil { return 2 }
        return 3
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                    ProgressBar(value: Double(step) / 3, height: 4)
                    Group {
                        switch step {
                        case 0: question("How much time do you have?", options: ClassLength.allCases.map { ($0.id, "\($0.title) · \($0.range)") }) { id in
                            length = ClassLength(rawValue: id)
                        }
                        case 1: question("Where do you want to stretch?", options: BodyArea.allCases.map { ($0.id, $0.title) }) { id in
                            area = BodyArea(rawValue: id)
                        }
                        case 2: question("Take one class, or follow a program?",
                                         options: [("class", "Take a class"), ("program", "Join a program")]) { id in
                            wantsProgram = id == "program"
                        }
                        default: result
                        }
                    }
                    .transition(Motion.stepTransition(reduceMotion: reduceMotion))
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.md)
                .animation(Motion.step, value: step)
            }
            .background(Theme.background)
            .navigationTitle("Help me choose")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if step > 0 {
                    ToolbarItem(placement: .navigation) {
                        Button("Back", systemImage: "chevron.left") { back() }
                    }
                }
                ToolbarItem(placement: .confirmationAction) { Button("Close") { dismiss() } }
            }
            .appRoutes()
        }
        .sensoryFeedback(.selection, trigger: step)
    }

    private func question(_ title: String, options: [(String, String)], pick: @escaping (String) -> Void) -> some View {
        VStack(spacing: Theme.Spacing.xl) {
            Text(title)
                .font(Theme.Typeface.title)
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            VStack(spacing: Theme.Spacing.xs) {
                ForEach(options, id: \.0) { option in
                    OptionBox(title: option.1, isSelected: false, fillsWidth: true) { pick(option.0) }
                }
            }
        }
        .padding(.top, Theme.Spacing.md)
    }

    @ViewBuilder private var result: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            if wantsProgram == true, let program = pickedProgram {
                words("\(program.title)", "\(program.dayCount) days, about \(program.averageMinutes(at: model.level)) minutes a day.")
                NavigationLink(value: ProgramRoute(programID: program.id)) {
                    HStack(spacing: Theme.Spacing.md) {
                        PoseArt(art: program.art, radius: Theme.Radius.control, padding: Theme.Spacing.xs)
                            .frame(width: 96, height: 96)
                        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                            Text(program.title).font(Theme.Typeface.headline).foregroundStyle(Theme.ink)
                            Text(program.summary).font(Theme.Typeface.caption).foregroundStyle(Theme.secondary)
                        }
                        .multilineTextAlignment(.leading)
                    }
                    .card(padding: Theme.Spacing.sm)
                }
                .buttonStyle(PressStyle())
            } else if let item = pickedClass {
                words("\(item.title)", "\(item.minutes(at: model.level)) minutes for your \(item.focus.title.lowercased()).")
                ClassRow(item: item)
                    .card(padding: Theme.Spacing.sm)
                Text("Tap the class to see its poses and start.")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
            }
        }
    }

    /// Noa's pick, in the same words as every question.
    private func words(_ title: String, _ detail: String) -> some View {
        VStack(spacing: Theme.Spacing.xxs) {
            Text("Noa's pick").font(Theme.Typeface.callout.weight(.semibold)).foregroundStyle(Theme.accent)
            WrittenText(text: title)
                .font(Theme.Typeface.title)
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            Text(detail).font(Theme.Typeface.body).foregroundStyle(Theme.secondary)
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
        .fixedSize(horizontal: false, vertical: true)
        .padding(.vertical, Theme.Spacing.md)
    }

    private var pickedClass: StretchClass? {
        let maxDifficulty = model.level.rawValue + 1
        // The first of the best ones, so the same answers always give the same class.
        let pool = Catalog.classes.filter { $0.difficulty <= maxDifficulty }
        let best = pool.map(score).max()
        return pool.first { score($0) == best }
    }

    private func score(_ item: StretchClass) -> Int {
        var value = 0
        if item.focus == area { value += 4 }
        if item.poses.contains(where: { $0.area == area }) { value += 1 }
        if ClassLength(minutes: item.minutes(at: model.level)) == length { value += 3 }
        if model.isUnlocked(item) { value += 2 }
        if item.category == model.goal?.category { value += 1 }
        return value
    }

    private var pickedProgram: StretchProgram? {
        Catalog.programs.first { $0.focus == area && !$0.isChallenge } ?? model.recommendedProgram
    }

    /// Back undoes the last answer, one question at a time.
    private func back() {
        if wantsProgram != nil {
            wantsProgram = nil
        } else if area != nil {
            area = nil
        } else {
            length = nil
        }
    }
}
