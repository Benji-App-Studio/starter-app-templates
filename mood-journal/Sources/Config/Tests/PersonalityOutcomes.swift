import Foundation

/// The sixteen personality results. The first is the fallback.
enum PersonalityOutcomes {
    static let all: [TestOutcome] = [
        TestOutcome(id: "INFJ", headline: "I'm a quiet guide", detail: "You read people deeply and care about meaning. You recharge alone and plan around your values. Protect time to rest; you give a lot."),
        TestOutcome(id: "INFP", headline: "I'm a gentle dreamer", detail: "You lead with your values and imagination. You need room to explore and feel. Small, steady routines help your big ideas land."),
        TestOutcome(id: "INTJ", headline: "I'm a strategist", detail: "You see the long game and like a clear plan. You recharge alone and trust logic. Letting others in on your thinking makes your plans stronger."),
        TestOutcome(id: "INTP", headline: "I'm a curious thinker", detail: "You love to understand how things work. You keep options open and question everything. Finishing one idea before the next can feel freeing."),
        TestOutcome(id: "ISFJ", headline: "I'm a caring protector", detail: "You remember what matters to people and show up for them. You like order and calm. Remember your own needs belong on the list too."),
        TestOutcome(id: "ISFP", headline: "I'm a quiet artist", detail: "You live in the moment and notice beauty. You follow your heart and dislike pressure. Gentle structure gives your creativity a home."),
        TestOutcome(id: "ISTJ", headline: "I'm a steady anchor", detail: "You are reliable, practical and true to your word. You like clear rules and finished tasks. Leave some space for the unplanned."),
        TestOutcome(id: "ISTP", headline: "I'm a hands-on solver", detail: "You learn by doing and stay calm in a crisis. You value freedom and facts. Naming feelings out loud can be a quiet strength."),
        TestOutcome(id: "ENFJ", headline: "I'm a warm leader", detail: "You lift people up and bring them together. You plan with others in mind. Check in with yourself as often as you check in on others."),
        TestOutcome(id: "ENFP", headline: "I'm a spark of ideas", detail: "You bring energy, warmth and endless possibilities. You thrive on new things. A simple daily anchor keeps your sparks from scattering."),
        TestOutcome(id: "ENTJ", headline: "I'm a natural commander", detail: "You set goals and move people toward them. You like logic and decisions. Slowing down to listen makes you even more effective."),
        TestOutcome(id: "ENTP", headline: "I'm an inventive debater", detail: "You love ideas, challenges and quick wit. You keep things open. Choosing one thing to see through can be deeply rewarding."),
        TestOutcome(id: "ESFJ", headline: "I'm a thoughtful host", detail: "You make people feel welcome and cared for. You like tradition and plans. Let yourself receive care too."),
        TestOutcome(id: "ESFP", headline: "I'm a joyful performer", detail: "You bring fun and live fully in the moment. You read the room easily. A little planning protects the good times."),
        TestOutcome(id: "ESTJ", headline: "I'm an organiser", detail: "You make things happen with clear plans and fair rules. You're direct and dependable. Flexibility can be a strength, not a loss."),
        TestOutcome(id: "ESTP", headline: "I'm a bold doer", detail: "You act fast and enjoy real-world challenges. You love freedom and action. Pausing before big choices gives you an edge."),
    ]
}
