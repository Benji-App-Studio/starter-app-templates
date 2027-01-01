import SwiftData
import SwiftUI

/// The plan, the weight and the last days, and the way to Settings.
struct MeView: View {
    let today: Int
    @Environment(AppModel.self) private var model
    @State private var showsSettings = false
    @State private var editsGoal = false
    @Query(sort: \WeightEntry.date) private var weights: [WeightEntry]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                HStack {
                    Text(model.answers.name.isEmpty ? "Me" : model.answers.name)
                        .font(Theme.Typeface.hero)
                        .foregroundStyle(Theme.ink)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                        .accessibilityAddTraits(.isHeader)
                    Spacer()
                    RoundButton(title: "Settings", symbol: "gearshape.fill") { showsSettings = true }
                }
                .padding(.bottom, Theme.Spacing.xs)
                goalCard
                WeightCard(entries: weights)
                CaloriesCard(today: today)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.xs)
        }
        .scrollIndicators(.hidden)
        .tabPage()
        .sheet(isPresented: $showsSettings) { SettingsView(latestWeight: weights.last?.kg) }
        .sheet(isPresented: $editsGoal) { GoalSheet() }
    }

    private var goalCard: some View {
        let macros = model.macroTargets
        return VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 0) {
                    Text("Your donut").font(Theme.Typeface.heading).foregroundStyle(Theme.ink)
                    Text(model.dailyTarget, format: .number).font(Theme.Typeface.bigNumber).foregroundStyle(Theme.ink)
                    Text("calories a day").font(Theme.Typeface.callout).foregroundStyle(Theme.body)
                }
                .accessibilityElement(children: .combine)
                Spacer()
                DonutView(look: DonutLook(mix: model.sprinkles)).frame(width: 92, height: 92)
            }
            Text("\(Int(macros.carbs)) g carbs, \(Int(macros.protein)) g protein, \(Int(macros.fat)) g fat")
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.body)
            Button("Change") { editsGoal = true }.buttonStyle(.chip)
        }
        .card()
    }
}
