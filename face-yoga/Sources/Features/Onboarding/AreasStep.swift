import SwiftUI

/// "Which areas do you want to work on?" Any number, at least one.
struct AreasStep: View {
    let title: String
    let onNext: () -> Void

    @Environment(AppModel.self) private var model
    @State private var selection: Set<FaceArea> = []

    var body: some View {
        StepScaffold(title: title) {
            AreaPicker(selection: $selection)
        } footer: {
            PrimaryButton(title: "Next", isEnabled: !selection.isEmpty, action: onNext)
        }
        .onAppear {
            selection = Set(model.choices(Profile.Key.areas).compactMap(FaceArea.init))
        }
        .onChange(of: selection) { _, picked in
            let ordered = FaceArea.allCases.filter(picked.contains).map(\.rawValue)
            model.setAnswer(ordered.isEmpty ? nil : ordered.joined(separator: ","), for: Profile.Key.areas)
        }
    }
}
