import SwiftUI

/// Several chips that toggle names in a set.
struct ChipGroup: View {
    let options: [String]
    @Binding var selection: [String]
    var single = false

    var body: some View {
        FlowLayout {
            ForEach(options, id: \.self) { option in
                Chip(title: option, isOn: selection.contains(option)) {
                    if let index = selection.firstIndex(of: option) {
                        selection.remove(at: index)
                    } else if single {
                        selection = [option]
                    } else {
                        selection.append(option)
                    }
                }
            }
        }
        .sensoryFeedback(.selection, trigger: selection)
    }
}
