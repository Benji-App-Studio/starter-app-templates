import SwiftUI

/// The parent's first name and what they are to the baby.
struct AboutYouStep: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        @Bindable var model = model
        FormGroup {
            FormField(label: "Your first name", text: $model.parentName, isName: true, takesFocus: true)
            AccountMenuRow(title: "Your role", options: Relationship.allCases, label: \.title, selection: $model.relationship)
        }
    }
}
