import SwiftUI

/// Routines and reads; what fits these days stands first.
struct CareView: View {
    let diary: Diary
    @Environment(AppModel.self) private var model
    @Environment(Navigator.self) private var navigator

    var body: some View {
        let phase = diary.book.info(for: diary.today).phase
        let reads = ArticleLibrary.sorted(for: phase, isChild: model.isChild(diary.today), hidesFertile: !model.canShowFertile(diary.today))
        SheetPage(title: "Care", note: "What fits these days stands first.") {
            RowCard(title: "Routines with Posy") {
                ForEach(Array(RoutineLibrary.sorted(for: phase).enumerated()), id: \.element.id) { index, routine in
                    if index > 0 { RowLine() }
                    Button { navigator.play(routine, isPro: model.entitled) } label: { RoutineRow(routine: routine, isPro: model.entitled) }.buttonStyle(SinkStyle())
                }
            }
            RowCard(title: "Short reads") {
                ForEach(Array(reads.enumerated()), id: \.element.id) { index, read in
                    if index > 0 { RowLine() }
                    Button { navigator.afterSheet { $0.sheet = .read(read) } } label: { SettingRow(symbol: "text.book.closed", title: read.title) }.buttonStyle(SinkStyle())
                }
            }
            Text("General information, not medical advice.").font(Theme.Typeface.small).foregroundStyle(Theme.secondary).padding(.horizontal, Theme.Spacing.xs)
        }
    }
}

struct RoutineRow: View {
    let routine: Routine
    let isPro: Bool

    private var isOpen: Bool { routine.isFree || isPro }

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            PosyView(pose: routine.cover).frame(width: 74, height: 74).dynamicTypeSize(.large)
            VStack(alignment: .leading, spacing: 2) {
                Text(routine.title).font(Theme.Typeface.strong).foregroundStyle(Theme.ink)
                Text("\(routine.minutes) minutes, \(routine.steps.count) poses").font(Theme.Typeface.small).foregroundStyle(Theme.secondary)
            }
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .leading)
            Image(systemName: isOpen ? "play.fill" : "lock.fill").foregroundStyle(isOpen ? Theme.accentInk : Theme.secondary)
                .accessibilityLabel(isOpen ? "Play" : "Part of Pro")
        }
        .padding(.vertical, Theme.Spacing.xs)
        .contentShape(.rect)
        .accessibilityElement(children: .combine)
    }
}
