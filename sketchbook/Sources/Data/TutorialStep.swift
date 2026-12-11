import PencilKit

/// One page of the how-to journal: a card over the page plus a little demo ink.
struct TutorialStep: Identifiable {
    let id: String
    let title: String
    let body: String
    let symbol: String
    let drawing: () -> PKDrawing
}
