import SwiftUI

/// Home: a greeting, quick chips, "Made for tonight" covers and the shelves of sounds.
struct HomeView: View {
    @Environment(AppModel.self) private var model
    @Environment(Mixer.self) private var mixer
    @State private var showsTimer = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.section) {
                HStack(alignment: .center) {
                    Text(greeting)
                        .font(Theme.Typeface.greeting)
                        .foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)
                    Spacer(minLength: Theme.Spacing.xs)
                    AvatarButton()
                }
                ScrollView(.horizontal) {
                    HStack(spacing: Theme.Spacing.xs) {
                        Chip(title: "Sleep timer · \(NightFormat.timer(mixer.timerMinutes))", systemImage: "timer") { showsTimer = true }
                        Chip(title: "Sleep goal · \(NightFormat.goal(model.goalMinutes))", systemImage: "bed.double") { model.presentsProfile = true }
                        Chip(title: "Favorites", systemImage: "heart") { model.tab = .library }
                    }
                }
                .scrollIndicators(.hidden)
                .fullBleedRow()

                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    SectionHeader(title: "Made for tonight", actionTitle: "See all") { model.tab = .sounds }
                    ScrollView(.horizontal) {
                        HStack(alignment: .top, spacing: Theme.Spacing.md) {
                            ForEach(MixLibrary.all) { mix in
                                Button {
                                    Playback.start(mix, model: model, mixer: mixer)
                                } label: {
                                    MixCover(mix: mix, isLocked: !(model.entitled || mix.isFree), isCurrent: mixer.isPlaying && mixer.title == mix.title)
                                }
                                .buttonStyle(PressStyle())
                            }
                        }
                        .scrollTargetLayout()
                    }
                    .scrollTargetBehavior(.viewAligned)
                    .scrollIndicators(.hidden)
                    .fullBleedRow()
                }

                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    SectionHeader(title: "Browse sounds")
                    ScrollView(.horizontal) {
                        HStack(alignment: .top, spacing: Theme.Spacing.xs) {
                            ForEach(SoundCategory.allCases) { category in
                                CategoryCircle(category: category) {
                                    model.soundsFilter = category
                                    model.tab = .sounds
                                }
                            }
                        }
                    }
                    .scrollIndicators(.hidden)
                    .fullBleedRow()
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.md)
        }
        .background { AppBackdrop() }
        .sheet(isPresented: $showsTimer) {
            DurationSheet(target: .tonight, initialMinutes: mixer.timerMinutes)
        }
    }

    private var greeting: String {
        switch Calendar.current.component(.hour, from: .now) {
        case 5..<12: "Good morning"
        case 12..<18: "Good afternoon"
        default: "Good evening"
        }
    }
}
