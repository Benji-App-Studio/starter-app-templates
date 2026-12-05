import SwiftUI

/// The face with the seven areas around it: forehead above, three down each side. Picked areas
/// light up on the face. At accessibility text sizes it becomes a plain list. Used in onboarding
/// and under Me › Training Goals.
struct AreaPicker: View {
    @Binding var selection: Set<FaceArea>

    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var changes = 0

    private let left: [FaceArea] = [.eyes, .mouth, .neck]
    private let right: [FaceArea] = [.nose, .jawline, .cheek]

    var body: some View {
        Group {
            if typeSize.isAccessibilitySize {
                VStack(spacing: Theme.Spacing.sm) {
                    ForEach(FaceArea.allCases) { area in
                        OptionRow(option: OnboardingOption(id: area.rawValue, title: area.title, symbol: area.symbol, tint: area.tint),
                                  isSelected: selection.contains(area), isSquare: true) { toggle(area) }
                    }
                }
            } else {
                HStack(alignment: .center, spacing: 0) {
                    column(left)
                    VStack(spacing: Theme.Spacing.xs) {
                        bubble(.forehead)
                        FaceMap(selection: selection)
                    }
                    .frame(maxWidth: .infinity)
                    column(right)
                }
            }
        }
        .sensoryFeedback(.selection, trigger: changes)
    }

    private func column(_ areas: [FaceArea]) -> some View {
        VStack(spacing: Theme.Spacing.lg) {
            ForEach(areas) { bubble($0) }
        }
        .padding(.top, Theme.Size.areaBubble)
    }

    private func bubble(_ area: FaceArea) -> some View {
        AreaBubble(area: area, isSelected: selection.contains(area)) { toggle(area) }
    }

    private func toggle(_ area: FaceArea) {
        if selection.contains(area) { selection.remove(area) } else { selection.insert(area) }
        changes += 1
    }
}
