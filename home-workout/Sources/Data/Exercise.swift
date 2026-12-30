import Foundation

/// Every move Rally can show. The raw value is the pose name in the asset catalog.
enum Exercise: String, CaseIterable, Identifiable {
    case jumpingJacks = "jumping-jacks"
    case wallSit = "wall-sit"
    case pushUp = "push-up"
    case crunch
    case stepUp = "step-up"
    case squat
    case tricepsDip = "triceps-dip"
    case plank
    case highKnees = "high-knees"
    case lunge
    case pushUpRotation = "push-up-rotation"
    case sidePlank = "side-plank"
    case stepJacks = "step-jacks"
    case march
    case gluteBridge = "glute-bridge"
    case superman
    case deadBug = "dead-bug"
    case forearmPlank = "forearm-plank"
    case birdDog = "bird-dog"
    case calfRaise = "calf-raise"
    case sideLegRaise = "side-leg-raise"
    case standingCrunch = "standing-crunch"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .jumpingJacks: "Jumping jacks"
        case .wallSit: "Wall sit"
        case .pushUp: "Push-ups"
        case .crunch: "Crunches"
        case .stepUp: "Step-ups"
        case .squat: "Squats"
        case .tricepsDip: "Triceps dips"
        case .plank: "Plank"
        case .highKnees: "High knees"
        case .lunge: "Lunges"
        case .pushUpRotation: "Push-up and rotate"
        case .sidePlank: "Side plank"
        case .stepJacks: "Step jacks"
        case .march: "March in place"
        case .gluteBridge: "Glute bridge"
        case .superman: "Superman hold"
        case .deadBug: "Dead bug"
        case .forearmPlank: "Forearm plank"
        case .birdDog: "Bird dog"
        case .calfRaise: "Calf raises"
        case .sideLegRaise: "Side leg raises"
        case .standingCrunch: "Standing crunch"
        }
    }

    /// One form cue, shown under the name and spoken when the move starts.
    var tip: String {
        switch self {
        case .jumpingJacks: "Land softly and keep your arms long."
        case .wallSit: "Knees over ankles, back flat on the wall."
        case .pushUp: "Body in one line, lower your chest to the floor."
        case .crunch: "Lift with your stomach, not your neck."
        case .stepUp: "Drive through the heel on the step."
        case .squat: "Hips back, chest up, knees over toes."
        case .tricepsDip: "Elbows point back, shoulders down."
        case .plank: "Squeeze your glutes and breathe."
        case .highKnees: "Knees to hip height, stay light."
        case .lunge: "Front knee over the ankle, back knee low."
        case .pushUpRotation: "Push up, then open one arm to the ceiling."
        case .sidePlank: "Hips high, switch sides halfway."
        case .stepJacks: "Step out wide, arms up, no jumping."
        case .march: "Lift each knee and swing your arms."
        case .gluteBridge: "Push through your heels, squeeze at the top."
        case .superman: "Lift arms and legs, look at the floor."
        case .deadBug: "Back pressed down, move slowly."
        case .forearmPlank: "Elbows under shoulders, long spine."
        case .birdDog: "Reach long and keep your hips level."
        case .calfRaise: "Rise high, lower slowly."
        case .sideLegRaise: "Stand tall, lift to the side, switch halfway."
        case .standingCrunch: "Knee to the opposite elbow, alternate."
        }
    }

    /// The part of the body it works most, for the list you pick moves from.
    var area: BodyArea {
        switch self {
        case .jumpingJacks, .highKnees, .stepJacks, .march: .cardio
        case .pushUp, .tricepsDip, .pushUpRotation: .arms
        case .crunch, .plank, .sidePlank, .superman, .deadBug, .forearmPlank, .birdDog, .standingCrunch: .core
        case .wallSit, .stepUp, .squat, .lunge, .gluteBridge, .calfRaise, .sideLegRaise: .legs
        }
    }

    /// Done on one side, then the other. The coach says when to switch, at half time.
    var switchesSides: Bool {
        self == .sidePlank || self == .sideLegRaise
    }

    /// What the move strains.
    var strains: Set<Limitation> {
        switch self {
        case .jumpingJacks, .highKnees: [.jumps]
        case .pushUp, .tricepsDip, .pushUpRotation, .plank, .birdDog: [.wrists]
        case .wallSit, .squat, .lunge, .stepUp: [.knees]
        default: []
        }
    }

    /// The gentler move used instead when this one strains `limitation`.
    private func replacement(for limitation: Limitation) -> Exercise? {
        switch (self, limitation) {
        case (.jumpingJacks, .jumps): .stepJacks
        case (.highKnees, .jumps): .march
        case (.pushUp, .wrists): .gluteBridge
        case (.tricepsDip, .wrists): .superman
        case (.pushUpRotation, .wrists): .deadBug
        case (.plank, .wrists): .forearmPlank
        case (.birdDog, .wrists): .superman
        case (.wallSit, .knees): .birdDog
        case (.squat, .knees): .calfRaise
        case (.lunge, .knees): .sideLegRaise
        case (.stepUp, .knees): .standingCrunch
        default: nil
        }
    }

    /// The move to do for someone with `limitations`, and the limitation that caused a swap.
    func adapted(for limitations: Set<Limitation>) -> (exercise: Exercise, reason: Limitation?) {
        var current = self
        var reason: Limitation?
        // A replacement can strain something else (bird dog is on the hands), so follow the chain.
        for _ in 0..<3 {
            guard let hit = Limitation.allCases.first(where: { limitations.contains($0) && current.strains.contains($0) }),
                  let next = current.replacement(for: hit) else { break }
            reason = reason ?? hit
            current = next
        }
        return (current, reason)
    }

    /// Another move that strains nothing in `limitations`, from the same part of the body if there
    /// is one left. Nil when every move that fits is taken.
    func alternative(for limitations: Set<Limitation>, avoiding taken: Set<Exercise>) -> Exercise? {
        let fitting = Self.allCases.filter { !taken.contains($0) && $0.strains.isDisjoint(with: limitations) }
        return fitting.first { $0.area == area } ?? fitting.first
    }
}
