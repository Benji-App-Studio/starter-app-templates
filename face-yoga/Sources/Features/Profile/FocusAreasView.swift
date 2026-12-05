import SwiftUI

/// The area picker from onboarding, with Save. The week on the Exercise tab reorders around it.
struct FocusAreasView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @State private var selection: Set<FaceArea> = []
    @State private var saves = 0

    private var saved: Set<FaceArea> { Set(model.choices(Profile.Key.areas).compactMap(FaceArea.init)) }

    var body: some View {
        StepScaffold(title: "Focus Areas", subtitle: "Your personal programme is ordered around the areas you pick.") {
            AreaPicker(selection: $selection)
        } footer: {
            PrimaryButton(title: "Save", isEnabled: !selection.isEmpty && selection != saved) {
                let ordered = FaceArea.allCases.filter(selection.contains).map(\.rawValue)
                model.setAnswer(ordered.joined(separator: ","), for: Profile.Key.areas)
                saves += 1
                dismiss()
            }
        }
        .background(Theme.background)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .tabBar)
        .sensoryFeedback(.success, trigger: saves)
        .onAppear { selection = Set(model.profile.areas) }
    }
}
