import SwiftUI

/// The isometric room with its furniture, drawn back to front, and optionally the pet and the +
/// markers of decorate mode. Item positions are fractions of the room art, so it scales cleanly.
struct RoomArt: View {
    let items: [DecorItem]
    var pet: (skin: Skin, pose: Pose)?
    var showsMarkers = false
    var onMarker: (RoomSlot) -> Void = { _ in }
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// The pet stands between the rug and the front furniture.
    private static let petDepth = 4
    private static let petCenter = CGPoint(x: 0.5, y: 0.6)

    var body: some View {
        Image(decorative: "room")
            .resizable()
            .scaledToFit()
            .overlay {
                GeometryReader { proxy in
                    let size = proxy.size
                    ZStack(alignment: .topLeading) {
                        ForEach(layers) { layer in
                            layerView(layer, in: size)
                        }
                        if showsMarkers {
                            ForEach(RoomSlot.allCases) { slot in
                                SlotMarker(filled: items.contains { $0.slot == slot }) { onMarker(slot) }
                                    .transition(Motion.popTransition(from: Motion.markerFrom, reduceMotion: reduceMotion))
                                    .position(x: slot.marker.x * size.width, y: slot.marker.y * size.height)
                                    .accessibilityLabel("Decorate \(slot.title.lowercased())")
                            }
                        }
                    }
                }
            }
            .accessibilityElement(children: showsMarkers ? .contain : .ignore)
            .accessibilityLabel(showsMarkers ? "" : summary)
    }

    private var layers: [Layer] {
        var all = items.map { Layer.item($0) }
        if pet != nil { all.append(.pet) }
        return all.sorted { $0.depth < $1.depth }
    }

    @ViewBuilder
    private func layerView(_ layer: Layer, in size: CGSize) -> some View {
        switch layer {
        case .item(let item):
            Image(decorative: item.art)
                .resizable()
                .scaledToFit()
                .frame(width: item.slot.width * size.width)
                .transition(Motion.popTransition(from: Motion.placeFrom, reduceMotion: reduceMotion))
                .position(x: item.slot.center.x * size.width, y: item.slot.center.y * size.height)
        case .pet:
            if let pet {
                PetView(skin: pet.skin, pose: pet.pose, size: Theme.Size.roomPet * size.width * 1.4)
                    .position(x: Self.petCenter.x * size.width, y: Self.petCenter.y * size.height)
            }
        }
    }

    private var summary: String {
        items.isEmpty ? "An empty room" : "Room with " + items.map { $0.name.lowercased() }.joined(separator: ", ")
    }

    private enum Layer: Identifiable {
        case item(DecorItem)
        case pet

        var id: String {
            switch self {
            case .item(let item): item.id
            case .pet: "pet"
            }
        }

        var depth: Int {
            switch self {
            case .item(let item): item.slot.depth
            case .pet: RoomArt.petDepth
            }
        }
    }
}
