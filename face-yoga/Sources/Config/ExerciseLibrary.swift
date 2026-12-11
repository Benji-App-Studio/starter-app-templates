import Foundation

/// Every move in the app. Edit the words here; add a move by adding its art to the asset catalog
/// and a row below, then use its id in `ProgramConfig` or `CatalogConfig`.
enum ExerciseLibrary {
    /// How long one repetition lasts in the player.
    static let secondsPerRep = 4

    static let all: [Exercise] = [
        Exercise(id: "palm-glide", name: "Palm Glide", art: Art.Exercise.palmGlide, areas: [.cheek, .nose], measure: .reps(5), steps: [
            "Rest your palms on your cheeks, either side of your nose.",
            "Press in gently and close your eyes.",
            "Glide the palms slowly outward toward your ears.",
            "Keep the skin in contact with your hands the whole way.",
            "Return to the start and repeat 5 times.",
        ], benefits: ["Warms up the whole face.", "Eases tension across the cheeks."]),
        Exercise(id: "brow-lift", name: "Brow Lift", art: Art.Exercise.browLift, areas: [.forehead, .eyes], measure: .reps(8), steps: [
            "Place an index finger just under each eyebrow.",
            "Lift the brows a little with your fingers.",
            "Try to close your eyes against the lift and hold for a breath.",
            "Release and repeat 8 times.",
        ], benefits: ["Works the muscles that hold the brows.", "Opens up the eye area."]),
        Exercise(id: "forehead-sweep", name: "Forehead Sweep", art: Art.Exercise.foreheadSweep, areas: [.forehead], measure: .reps(6), steps: [
            "Lay the fingertips of both hands on the middle of your forehead.",
            "Press lightly and keep your brows relaxed.",
            "Sweep outward to the temples in one slow stroke.",
            "Lift off, come back to the middle and repeat 6 times.",
        ], benefits: ["Smooths a tight forehead.", "A calm reset after screen time."]),
        Exercise(id: "eye-frame", name: "Eye Frame", art: Art.Exercise.eyeFrame, areas: [.eyes], measure: .reps(10), steps: [
            "Make a V with the index and middle finger of each hand.",
            "Frame each eye: one fingertip by the inner corner, one by the outer.",
            "Look up and squint the lower lids, then relax.",
            "Repeat 10 times without frowning.",
        ], benefits: ["Tones the lower eyelids.", "Refreshes tired eyes."]),
        Exercise(id: "feather-tap", name: "Feather Tap", art: Art.Exercise.featherTap, areas: [.eyes, .cheek], measure: .seconds(30), steps: [
            "Close your eyes and relax your shoulders.",
            "Tap lightly around the eye socket with your fingertips.",
            "Move from the inner corner, under the eye, out to the temple.",
            "Keep the taps as light as raindrops for 30 seconds.",
        ], benefits: ["Wakes up the skin around the eyes.", "Helps a puffy morning face settle."]),
        Exercise(id: "bridge-slide", name: "Bridge Slide", art: Art.Exercise.bridgeSlide, areas: [.nose, .forehead], measure: .reps(8), steps: [
            "Point an index finger at each side of the top of your nose.",
            "Press in gently between the brows.",
            "Slide both fingers down the sides of the nose to the nostrils.",
            "Lift off, return to the top and repeat 8 times.",
        ], benefits: ["Relaxes the frown area.", "Loosens the sides of the nose."]),
        Exercise(id: "cheek-balloon", name: "Cheek Balloon", art: Art.Exercise.cheekBalloon, areas: [.cheek, .mouth], measure: .seconds(40), steps: [
            "Take a breath in and puff both cheeks full of air.",
            "Keep your lips sealed.",
            "Move the air to the left cheek, then to the right.",
            "Carry on side to side for 40 seconds, breathing through your nose.",
        ], benefits: ["Works the cheek muscles evenly.", "Firms the area around the mouth."]),
        Exercise(id: "apple-lift", name: "Apple Lift", art: Art.Exercise.appleLift, areas: [.cheek], measure: .reps(10), steps: [
            "Shape your mouth into a small round O.",
            "Rest your hands lightly on your cheeks.",
            "Smile with the upper cheeks only, lifting them toward your eyes.",
            "Hold for a breath, relax and repeat 10 times.",
        ], benefits: ["Lifts the apples of the cheeks.", "Keeps the O shape from creasing the lips."]),
        Exercise(id: "smile-press", name: "Smile Line Press", art: Art.Exercise.smilePress, areas: [.mouth, .cheek], measure: .reps(6), steps: [
            "Lay two fingers of each hand along the lines beside your mouth.",
            "Press in gently and smile softly.",
            "Slide the fingers up and out toward the cheekbones.",
            "Release and repeat 6 times.",
        ], benefits: ["Softens the lines beside the mouth.", "Releases the muscles used for talking."]),
        Exercise(id: "kiss-hold", name: "Kiss and Hold", art: Art.Exercise.kissHold, areas: [.mouth], measure: .reps(10), steps: [
            "Relax your face and close your eyes.",
            "Push your lips forward into a kiss.",
            "Hold for a slow breath without wrinkling your chin.",
            "Relax and repeat 10 times.",
        ], benefits: ["Tones the ring of muscle around the lips.", "Brings colour to the mouth area."]),
        Exercise(id: "jaw-sweep", name: "Jaw Sweep", art: Art.Exercise.jawSweep, areas: [.jawline], measure: .reps(8), steps: [
            "Lift your chin slightly.",
            "Place both hands under your jaw, heels of the hands together.",
            "Sweep along the jawline up to the ears.",
            "Return to the chin and repeat 8 times.",
        ], benefits: ["Defines the jawline.", "Moves fluid away from the chin."]),
        Exercise(id: "sky-kiss", name: "Sky Kiss", art: Art.Exercise.skyKiss, areas: [.neck, .jawline], measure: .reps(8), steps: [
            "Sit tall and drop your shoulders.",
            "Tilt your head back until you look at the ceiling.",
            "Push your lips up into a kiss and feel the front of the neck stretch.",
            "Hold for a breath, come back level and repeat 8 times.",
        ], benefits: ["Stretches and firms the front of the neck.", "Works the area under the chin."]),
        Exercise(id: "neck-stretch", name: "Side Neck Stretch", art: Art.Exercise.neckStretch, areas: [.neck], measure: .seconds(40), steps: [
            "Rest one hand flat on your collarbone.",
            "Tilt your head away from that hand.",
            "Breathe slowly and let the side of the neck lengthen for 20 seconds.",
            "Change sides for the other 20 seconds.",
        ], benefits: ["Releases a stiff neck.", "Improves posture for every other move."]),
        Exercise(id: "temple-circles", name: "Temple Circles", art: Art.Exercise.templeCircles, areas: [.forehead, .eyes], measure: .seconds(30), steps: [
            "Place two fingertips on each temple.",
            "Close your eyes and unclench your jaw.",
            "Draw slow, small circles for 30 seconds.",
            "Finish with three deep breaths.",
        ], benefits: ["Calms the whole face.", "A gentle way to end a routine."]),
        Exercise(id: "gua-jaw", name: "Jaw Glide", art: Art.miraGuaSha, areas: [.jawline], measure: .reps(6), steps: [
            "Apply a few drops of face oil so the stone slides.",
            "Hold the stone almost flat against the skin at your chin.",
            "Glide along the jaw to the ear with light pressure.",
            "Repeat 6 times, then change sides.",
        ], benefits: ["Relaxes a clenched jaw.", "Leaves the jawline looking defined."]),
        Exercise(id: "gua-cheek", name: "Cheek Sweep", art: Art.miraGuaSha, areas: [.cheek], measure: .reps(6), steps: [
            "Start beside the nose with the stone almost flat.",
            "Sweep under the cheekbone out to the ear.",
            "Keep the pressure light: the skin should not drag.",
            "Repeat 6 times, then change sides.",
        ], benefits: ["Lifts the look of the cheeks.", "Helps morning puffiness go down."]),
        Exercise(id: "gua-neck", name: "Neck Drain", art: Art.miraGuaSha, areas: [.neck], measure: .reps(6), steps: [
            "Tilt your head slightly to one side.",
            "Place the stone just under the ear.",
            "Glide down the side of the neck to the collarbone.",
            "Repeat 6 times, then change sides.",
        ], benefits: ["Finishes a gua sha session.", "Eases the sides of the neck."]),
    ]

    private static let byID = Dictionary(uniqueKeysWithValues: all.map { ($0.id, $0) })

    static func exercises(_ ids: [String]) -> [Exercise] {
        ids.compactMap { byID[$0] }
    }
}
