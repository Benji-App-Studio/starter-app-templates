import Foundation

/// Lists behind the Medical, Vaccine and parent Health forms. Generic names only.
enum HealthConfig {
    /// Common childhood vaccines by abbreviation and full name. Follow your clinician's schedule.
    static let vaccines: [(short: String, name: String)] = [
        ("HepB", "Hepatitis B"),
        ("RV", "Rotavirus"),
        ("DTaP", "Diphtheria, tetanus and pertussis"),
        ("Hib", "Haemophilus influenzae type b"),
        ("PCV", "Pneumococcal conjugate"),
        ("IPV", "Polio (inactivated)"),
        ("Flu", "Influenza"),
        ("COVID-19", "COVID-19"),
        ("MMR", "Measles, mumps and rubella"),
        ("VAR", "Varicella (chickenpox)"),
        ("HepA", "Hepatitis A"),
        ("RSV", "Respiratory syncytial virus antibody"),
    ]

    static let symptoms = [
        "Constipation", "Headache", "Bleeding", "Cramps", "Breast pain", "Swelling",
        "Back pain", "Fatigue", "Night sweats", "Hair loss", "Dizziness", "Nausea",
    ]

    static let commonMedicines = ["Acetaminophen", "Ibuprofen", "Vitamin D drops", "Saline drops", "Iron", "Prenatal vitamin"]
}
