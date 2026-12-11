import Foundation

/// Every article in the app. General wellbeing notes, not medical advice: keep it that way when
/// you rewrite them.
enum ArticlesConfig {
    /// Opened from the floating banner on the Exercise tab and from Me.
    static let intro = Article(id: "what-is-face-yoga", title: "What Is Face Yoga?", tag: "Read before you start", art: Art.miraWelcome, tint: .peach, paragraphs: [
        "Face yoga is a set of slow movements, holds and strokes for the muscles of the face and neck. You do it with clean hands, sitting tall, for a few minutes at a time.",
        "# How to practise",
        "Wash your hands and face first. A drop of face oil or moisturiser helps your fingers glide. Follow the picture and the written steps for each move, and breathe slowly through your nose.",
        "Nothing should hurt or pull the skin. If a move feels sharp, make it lighter or skip it. A few calm minutes most days does more than a long session once a week.",
        "# What to expect",
        "Most people notice a relaxed, warm face straight away. Changes you can see take patience and are different for everyone. Progress photos in the diary are the fairest way to judge, so take one in the same light each week.",
        "# A note on health",
        "This app is for general wellbeing. It does not diagnose or treat any condition. If you have a skin condition, recent facial surgery or injections, jaw pain or any medical concern, ask a professional before you start.",
    ])

    static let guaShaIntro = ArticleCollection(
        id: "gua-sha-intro", title: "Gua Sha Introduction",
        about: "Four short reads: what gua sha is, the tools, the basic technique and the mistakes to avoid.",
        art: Art.guaShaTools, tint: .butter,
        articles: [
            Article(id: "gua-before", title: "Before You Start", tag: "Gua Sha", art: Art.guaShaTools, tint: .butter, paragraphs: [
                "Gua sha is a massage with a smooth, flat stone. On the face it is done with very light pressure: the aim is a slow glide, never redness.",
                "Everything here is general guidance. Skip gua sha on broken, sunburnt or inflamed skin, and ask a professional first if you have a skin condition or have had recent treatments.",
                "Always use a face oil or a rich moisturiser so the stone slides. Clean the stone with soap and water after every session.",
            ]),
            Article(id: "gua-what", title: "What Is Gua Sha?", tag: "Gua Sha", art: Art.miraGuaSha, tint: .blush, paragraphs: [
                "The words mean, roughly, to scrape. The body version uses firm strokes; the facial version is far gentler and has become a popular part of evening skincare.",
                "People enjoy it mostly for how it feels: cool stone, slow strokes and a few minutes with no screen. Many also find their face looks less puffy afterwards.",
                "A stone of rose quartz or jade is traditional, but any smooth, rounded tool that is easy to hold will do.",
            ]),
            Article(id: "gua-technique", title: "Gua Sha Technique", tag: "Gua Sha", art: Art.miraGuaSha, tint: .sage, paragraphs: [
                "Hold the stone almost flat, at about fifteen degrees to the skin. A stone held upright digs in; a flat one glides.",
                "Work from the middle of the face outward and from the chin upward, then finish every area with a stroke down the side of the neck.",
                "Five or six slow strokes per area is plenty. Support the skin with your free hand at the start of each stroke so nothing drags.",
            ]),
            Article(id: "gua-mistakes", title: "Common Mistakes", tag: "Gua Sha", art: Art.guaShaTools, tint: .peach, paragraphs: [
                "Pressing too hard is the most common one. If the skin turns red, use half the pressure.",
                "Dry skin is the second. Without oil the stone tugs. Add more as soon as it stops gliding.",
                "The third is rushing. A stroke should take about three seconds. Count it out the first few times.",
            ]),
        ])

    static let skincare: [ArticleCollection] = [
        ArticleCollection(id: "skincare-rituals", title: "Skincare Rituals",
                          about: "A simple morning and evening order, and why each step sits where it does.",
                          art: Art.miraSkincare, tint: .blush, articles: [
            Article(id: "ritual-morning", title: "A Calm Morning Routine", art: Art.miraSkincare, tint: .butter, paragraphs: [
                "Mornings are about protection. Rinse or cleanse gently, moisturise, and finish with sunscreen: it is the step that does the most for how skin ages.",
                "Keep it short. Three products you use every day beat ten you use now and then.",
                "Face yoga fits well after moisturiser, while your fingers still glide.",
            ]),
            Article(id: "ritual-evening", title: "An Evening Wind-Down", art: Art.tipSleep, tint: .sky, paragraphs: [
                "Evenings are about cleaning and repair. Take off sunscreen and make-up properly, then moisturise.",
                "If you use an active product, introduce one at a time and give it a few weeks. More is not faster.",
                "Finish with two minutes of slow strokes from the Deep Relaxing set, and put the phone down.",
            ]),
            Article(id: "ritual-order", title: "What Goes On First?", art: Art.tipMoisturizer, tint: .peach, paragraphs: [
                "A simple rule: thinnest to thickest. Watery products first, creams after, oils last, sunscreen at the very end in the morning.",
                "Give each layer a few seconds to settle before the next.",
                "If a routine stings or flakes, strip it back to cleanser, moisturiser and sunscreen for a couple of weeks.",
            ]),
        ]),
        ArticleCollection(id: "skin-basics", title: "Skin Basics",
                          about: "Skin types, what really dries skin out, and how sleep shows on the face.",
                          art: Art.tipMoisturizer, tint: .sky, articles: [
            Article(id: "basics-type", title: "Finding Your Skin Type", art: Art.miraFront, tint: .sage, paragraphs: [
                "Wash your face, pat it dry and wait an hour with nothing on it. Shiny all over suggests oily; tight suggests dry; shiny in the middle only is combination; comfortable is normal.",
                "Skin changes with the seasons, so repeat the check a couple of times a year.",
            ]),
            Article(id: "basics-water", title: "Hydration, Inside and Out", art: Art.Recipe.smoothie, tint: .sage, paragraphs: [
                "Drinking water matters for the whole body, but dry skin is mostly about the barrier on the surface. A moisturiser on slightly damp skin does the most.",
                "Long hot showers and harsh cleansers strip that barrier. Lukewarm and gentle is kinder.",
            ]),
            Article(id: "basics-sleep", title: "Sleep and Your Face", art: Art.tipSleep, tint: .sky, paragraphs: [
                "A short night shows first around the eyes. The diary lets you log sleep next to how your skin looks, so you can see your own pattern.",
                "A regular bedtime helps more than a long lie-in at the weekend.",
            ]),
        ]),
    ]

    static let tips: [Article] = [
        Article(id: "tip-moisturizing", title: "Six Moisturising Mistakes That Are Easy to Fix", art: Art.tipMoisturizer, tint: .peach, paragraphs: [
            "Moisturiser is the simplest product on the shelf and still easy to get wrong. Here are six small fixes.",
            "# 1. Putting it on bone-dry skin",
            "Moisturiser holds water in. Apply it within a minute of washing, while the skin is still slightly damp.",
            "# 2. Using too little, or far too much",
            "A blob the size of a small coin covers the face and neck. More than that mostly sits on top.",
            "# 3. Forgetting the neck",
            "The neck has thin skin and gets as much sun as the face. Take every product down to the collarbone.",
            "# 4. Rubbing hard",
            "Press and glide instead. It is the same light touch you use in the routines here.",
            "# 5. Skipping it because skin is oily",
            "Oily skin can still be short of water. Pick a light lotion rather than nothing.",
            "# 6. Changing products every week",
            "Give a product a month before you judge it, and change one thing at a time.",
        ]),
        Article(id: "tip-sleep", title: "Small Bedtime Habits Your Skin Will Thank You For", art: Art.tipSleep, tint: .sky, paragraphs: [
            "What you do in the last half hour of the day shows up in the mirror the next morning.",
            "# Take the day off",
            "Cleanse properly, every night, even when you are tired. It takes one minute.",
            "# Keep the pillowcase fresh",
            "Change it at least once a week. Your face spends more time there than anywhere else.",
            "# Wind down the same way",
            "A short routine at the same time each night tells your body it is time to rest. Two minutes of Temple Circles is a good start.",
        ]),
    ]

    static let all: [Article] = [intro] + guaShaIntro.articles + skincare.flatMap(\.articles) + tips
}
