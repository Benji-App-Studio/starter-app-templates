import SwiftUI

/// Light, dark, or follow the device.
struct AppearanceView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        Form {
            ForEach([Appearance.light, .dark, .system]) { option in
                Button {
                    model.appearance = option
                } label: {
                    HStack {
                        Text(option.title)
                            .foregroundStyle(Theme.ink)
                        Spacer()
                        Image(systemName: "checkmark")
                            .fontWeight(.semibold)
                            .foregroundStyle(Theme.accent)
                            .opacity(model.appearance == option ? 1 : 0)
                    }
                }
                .accessibilityAddTraits(model.appearance == option ? .isSelected : [])
            }
        }
        .navigationTitle("Theme")
        .navigationBarTitleDisplayMode(.inline)
        .animation(Motion.quick, value: model.appearance)
        .sensoryFeedback(.selection, trigger: model.appearance)
    }
}
