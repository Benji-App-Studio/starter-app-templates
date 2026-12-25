import Foundation

/// The articles in the Guides tab. General information written for Nestling, not medical advice.
enum GuidesConfig {
    static let disclaimer = "This guide is general information, not medical advice. Every baby is different. Talk to your pediatrician, midwife or doctor about your baby's health and your own, and call your local emergency number if you are worried about an emergency."

    static let all: [Guide] = [
        Guide(
            id: "breastfeeding-basics", category: .feeding,
            title: "Breastfeeding in the first weeks",
            summary: "Feeding cues, how often newborns feed, and how to tell it is going well.",
            art: "guide-breastfeed", minutes: 5,
            sections: [
                GuideSection(heading: "Watch for early cues", body: "Babies tell you they are hungry long before they cry. Look for stirring, turning the head and opening the mouth when something touches the cheek (rooting), and hands moving to the mouth. Offering a feed at these early cues is usually calmer for both of you than waiting for crying, which is a late sign."),
                GuideSection(heading: "How often newborns feed", body: "Newborns have small stomachs and often feed 8 to 12 times in 24 hours, including at night. Feeds may come in clusters, several close together, especially in the evening. Logging start times and sides in \(AppConfig.name) helps you see the rhythm and remember where to start next."),
                GuideSection(heading: "Switching sides", body: "Many parents offer the second breast after the baby slows down or comes off the first. Starting the next feed on the side you finished with helps both sides stay comfortable. The \"last side\" tag on the Breastfeed form shows where you ended."),
                GuideSection(heading: "Signs it is going well", body: "Steady weight gain, several wet diapers a day after the first week, and a baby who seems content after most feeds are reassuring signs. Diaper counts in History make this easy to check. If feeding hurts, your baby seems sleepy at every feed, or you are unsure about weight gain, ask a lactation consultant or your pediatrician early."),
            ]
        ),
        Guide(
            id: "bottle-feeding", category: .feeding,
            title: "Bottle feeding with breast milk or formula",
            summary: "Preparing bottles safely, paced feeding and how much babies tend to take.",
            art: "guide-bottle", minutes: 4,
            sections: [
                GuideSection(heading: "Clean and prepare", body: "Wash your hands and clean bottles, nipples and pump parts after every use. Make formula exactly as the label says, with the scoop that comes in the tin; adding extra water or powder changes what your baby gets. Never warm a bottle in a microwave, because it heats unevenly."),
                GuideSection(heading: "Paced feeding", body: "Hold your baby fairly upright and keep the bottle closer to level so milk flows slowly. Let your baby draw the nipple in and pause every so often. Paced feeding lets babies show when they are full and works well alongside breastfeeding."),
                GuideSection(heading: "How much", body: "Amounts grow quickly in the first weeks and differ from baby to baby. Follow your baby's fullness cues, like turning away, slowing down or relaxing their hands, rather than finishing every bottle. \(AppConfig.name)'s Use last amount shortcut and the Trends tab show what is typical for your baby."),
                GuideSection(heading: "Storing milk", body: "Label expressed milk with the date. Fresh milk can stay at room temperature for a short time, in the fridge for a few days and in the freezer for months; your local health service publishes exact times. Throw away milk left in a bottle after a feed."),
            ]
        ),
        Guide(
            id: "starting-solids", category: .feeding,
            title: "Starting solid foods",
            summary: "Signs of readiness, first foods and introducing common allergens.",
            art: "guide-solids", minutes: 5,
            sections: [
                GuideSection(heading: "Signs of readiness", body: "Most babies are ready for solids at around 6 months. Signs include sitting up with little support, good head control, interest in your food, and no longer pushing food straight back out with the tongue. Breast milk or formula stays the main drink through the first year."),
                GuideSection(heading: "First foods", body: "Start with single foods in smooth or mashed textures, or soft pieces your baby can hold, and move to lumpier textures over the following weeks. Iron-rich foods like meat, beans and iron-fortified cereal are good early choices. Skip honey before 12 months and avoid whole nuts and other choking hazards."),
                GuideSection(heading: "Common allergens", body: "Current guidance is to offer common allergens such as egg, peanut (as smooth butter thinned or mixed in) and dairy early and regularly once solids have started, one new allergen at a time. If your baby has severe eczema or a known allergy, ask your pediatrician first. Use the Allergic Reaction switch in Solids to note anything you see."),
                GuideSection(heading: "Keep it relaxed", body: "Babies may need to try a food many times before they accept it. Log how much they ate and whether they liked it, then try again another day. Always stay with your baby while they eat and keep them sitting upright."),
            ]
        ),
        Guide(
            id: "safe-sleep", category: .sleep,
            title: "Safe sleep, every sleep",
            summary: "The ABCs of safe sleep for naps and nights.",
            art: "guide-safe-sleep", minutes: 4,
            sections: [
                GuideSection(heading: "Alone, on the back, in a crib", body: "Put your baby to sleep on their back, on a firm, flat mattress with a fitted sheet, in a crib, bassinet or play yard. Keep the sleep space bare: no pillows, bumpers, blankets or soft toys. A wearable blanket or sleep sack keeps babies warm without loose bedding."),
                GuideSection(heading: "Room sharing", body: "Sharing a room, with your baby in their own sleep space near your bed, is recommended for at least the first six months. Avoid falling asleep with your baby on a sofa or armchair; if you might doze while feeding, do it in your bed with pillows and blankets moved away and move the baby back to their own space when you wake."),
                GuideSection(heading: "Other things that help", body: "Keep the room at a comfortable temperature and don't overdress your baby. A smoke-free home, breastfeeding when possible and offering a pacifier at sleep time are all linked with lower risk. Sitting devices like car seats and swings are not for routine sleep."),
            ]
        ),
        Guide(
            id: "naps-and-wake-windows", category: .sleep,
            title: "Naps and wake windows",
            summary: "How long babies stay awake between sleeps, and how to spot tired signs.",
            art: "guide-naps", minutes: 4,
            sections: [
                GuideSection(heading: "What a wake window is", body: "A wake window is the time between waking up and the next sleep. Very young babies may only manage 45 to 90 minutes awake; by six months many stay up two to three hours, and longer as they grow. These are ranges, not rules."),
                GuideSection(heading: "Tired signs", body: "Yawning, rubbing eyes, staring off, fussing and turning away from play are common tired signs. Starting the wind-down when you see the first signs often makes settling easier than waiting until your baby is overtired."),
                GuideSection(heading: "Use your own data", body: "Log naps in \(AppConfig.name) for a week and open Trends to see your baby's average wake window and nap length. A nap reminder based on wake windows can then nudge you when the next nap is coming up."),
            ]
        ),
        Guide(
            id: "bedtime-routine", category: .sleep,
            title: "A calm bedtime routine",
            summary: "A short, repeatable routine helps babies know night is coming.",
            art: "guide-bedtime", minutes: 3,
            sections: [
                GuideSection(heading: "Keep it short and the same", body: "A routine of 20 to 30 minutes, done in the same order each night, gives your baby clear cues. Many families use a bath or wash, pajamas, a feed, a book or song, and then into the crib."),
                GuideSection(heading: "Light and sound", body: "Dim the lights during the routine and keep night feeds quiet and boring. Daylight and play during the day help your baby's body clock learn the difference between day and night."),
                GuideSection(heading: "Drowsy but awake", body: "Putting your baby down drowsy but still awake, some of the time, gives them practice settling. If that doesn't work yet, that's fine; routines take weeks to settle in. Log the routine in Routines to see what you did on the good nights."),
            ]
        ),
        Guide(
            id: "postpartum-recovery", category: .recovery,
            title: "Looking after yourself after birth",
            summary: "Rest, food, water and the signs that mean you should call someone.",
            art: "guide-recovery", minutes: 5,
            sections: [
                GuideSection(heading: "Rest when you can", body: "Recovery takes weeks, whether you gave birth vaginally or by caesarean. Sleep when the baby sleeps when you can, accept help with meals and chores, and keep visits short. Tracking your own sleep and hydration in \(AppConfig.name) can show you when you are running on empty."),
                GuideSection(heading: "Eat and drink", body: "Keep water and simple snacks where you feed the baby. If you are breastfeeding, you may notice you are thirstier than usual. Regular meals with protein, fruit, vegetables and whole grains help your energy."),
                GuideSection(heading: "Your mood", body: "Tearfulness and mood swings in the first two weeks are common. If low mood, anxiety or feeling overwhelmed lasts longer than two weeks, or you have thoughts of harming yourself or your baby, contact your doctor or midwife straight away. The Mood check-in can help you notice patterns, but it is not a substitute for talking to someone."),
                GuideSection(heading: "When to call", body: "Call your doctor or emergency services for heavy bleeding that soaks a pad in an hour, fever, chest pain, trouble breathing, a severe headache, or pain, redness or swelling in one leg. Trust yourself: if something feels wrong, ask."),
            ]
        ),
    ]
}
