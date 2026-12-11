import Foundation

/// Bundled affirmation decks, in the order they appear in the Affirmations tab.
enum AffirmationLibrary {
    static let decks: [AffirmationDeck] = [
        AffirmationDeck(
            id: "self-love",
            title: "Self-Love",
            section: "Be kind to yourself",
            art: "deck-selflove",
            tint: 0,
            lines: [
                "I am allowed to rest.",
                "I treat myself with the same care I give others.",
                "I am enough as I am today.",
                "I speak to myself with kindness.",
                "My needs matter.",
                "I am learning to like who I am.",
                "I forgive myself for what I did not know before.",
                "I make room for joy in my day.",
                "I am worthy of love and respect.",
                "I celebrate my small wins.",
                "I take up space without apology.",
                "I am proud of how far I have come.",
            ],
            isFree: true
        ),
        AffirmationDeck(
            id: "healing",
            title: "Healing",
            section: "Be kind to yourself",
            art: "deck-healing",
            tint: 3,
            lines: [
                "I give myself time to heal.",
                "I let go of what I cannot change.",
                "Every day I grow a little stronger.",
                "I am gentle with myself on hard days.",
                "My feelings are valid, and they will pass.",
                "I release what no longer serves me.",
                "I am open to feeling better.",
                "I can hold both sadness and hope.",
                "I deserve peace.",
                "I trust that brighter days are ahead.",
            ]
        ),
        AffirmationDeck(
            id: "calm",
            title: "Calm",
            section: "Feel steady",
            art: "deck-calm",
            tint: 2,
            lines: [
                "I breathe in calm and breathe out tension.",
                "I take things one step at a time.",
                "I am safe in this moment.",
                "I let my shoulders soften.",
                "I do not have to solve everything today.",
                "I return to my breath whenever I need to.",
                "I choose a slower pace.",
                "I welcome quiet into my day.",
                "I can pause before I respond.",
                "I am steady, even when things around me are not.",
            ],
            isFree: true
        ),
        AffirmationDeck(
            id: "confidence",
            title: "Confidence",
            section: "Feel steady",
            art: "deck-confidence",
            tint: 1,
            lines: [
                "I trust myself to figure things out.",
                "My voice deserves to be heard.",
                "I can do hard things.",
                "I believe in my ability to learn.",
                "I show up as myself.",
                "I am capable of more than I think.",
                "I give myself permission to try.",
                "Mistakes help me grow.",
                "I stand tall in who I am.",
                "I have handled challenges before, and I can again.",
            ]
        ),
        AffirmationDeck(
            id: "career",
            title: "Growing at Work",
            section: "Grow and begin",
            art: "deck-career",
            tint: 4,
            lines: [
                "I bring real value to my work.",
                "I am always learning something new.",
                "I ask for help when I need it.",
                "My ideas are worth sharing.",
                "I set boundaries that protect my energy.",
                "I am proud of the effort I put in.",
                "I welcome feedback as a chance to grow.",
                "I celebrate the progress I make each week.",
                "I am building a career that fits me.",
                "I can rest without losing my momentum.",
            ]
        ),
        AffirmationDeck(
            id: "new-start",
            title: "New Beginnings",
            section: "Grow and begin",
            art: "deck-newstart",
            tint: 5,
            lines: [
                "I welcome what today brings.",
                "I treat every day as a fresh start.",
                "I am open to new possibilities.",
                "I let the past teach me, not hold me back.",
                "I am ready for what comes next.",
                "Small steps still move me forward.",
                "I trust the timing of my life.",
                "I give myself permission to begin again.",
                "Change helps me grow.",
                "I am curious about who I am becoming.",
            ]
        ),
    ]
}
