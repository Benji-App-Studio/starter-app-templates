import SwiftData
import SwiftUI

/// Every drink. A tap asks how much and logs it on `day`.
struct DrinksView: View {
    let day: String
    let onPick: (Beverage) -> Void
    let onEdit: () -> Void
    let onLocked: () -> Void
    @Environment(AppModel.self) private var model
    @Environment(HydrationSettings.self) private var settings
    @Environment(\.dynamicTypeSize) private var textSize
    @Query(sort: \Beverage.order) private var beverages: [Beverage]

    var body: some View {
        SheetPage(title: "All drinks", note: note) {
            LazyVGrid(columns: columns, spacing: Theme.Spacing.sm) {
                ForEach(open) { tile($0, isLocked: false) }
            }
            if !locked.isEmpty {
                CardTitle("With Pro").padding(.top, Theme.Spacing.xs)
                LazyVGrid(columns: columns, spacing: Theme.Spacing.sm) {
                    ForEach(locked) { tile($0, isLocked: true) }
                }
            }
        } foot: {
            QuietButton(title: "Choose the cups on Today", color: Theme.accent, action: onEdit)
        }
    }

    private var columns: [GridItem] { [GridItem(.adaptive(minimum: textSize.isAccessibilitySize ? 140 : 96), spacing: Theme.Spacing.sm)] }
    private var open: [Beverage] { beverages.filter { model.entitled || $0.free || $0.isCustom } }
    private var locked: [Beverage] { beverages.filter { !(model.entitled || $0.free || $0.isCustom) } }

    private var note: String? {
        day == DayKey.key() ? nil : "For \(DayKey.date(for: day).formatted(.dateTime.weekday(.wide).day().month(.wide)))"
    }

    private func tile(_ beverage: Beverage, isLocked: Bool) -> some View {
        Button { isLocked ? onLocked() : onPick(beverage) } label: {
            VStack(spacing: Theme.Spacing.xs) {
                CupIcon(style: beverage.cup, color: beverage.hex).frame(height: 48)
                Text(beverage.name)
                    .font(Theme.Typeface.small.weight(.semibold))
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.center)
                    .lineLimit(2, reservesSpace: true)
                    .minimumScaleFactor(0.7)
            }
            .padding(.horizontal, Theme.Spacing.xs)
            .padding(.vertical, Theme.Spacing.sm)
            .frame(maxWidth: .infinity)
            .background(Theme.card, in: .rect(cornerRadius: Theme.Radius.tile))
            .overlay(alignment: .topTrailing) {
                if isLocked {
                    Image(systemName: "lock.fill").font(.caption2).foregroundStyle(Theme.secondary).padding(Theme.Spacing.xs)
                }
            }
        }
        .buttonStyle(SinkStyle())
        .accessibilityLabel(isLocked ? "\(beverage.name), with Pro" : beverage.name)
    }
}
