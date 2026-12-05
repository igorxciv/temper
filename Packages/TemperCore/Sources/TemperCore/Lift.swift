import Foundation

public nonisolated enum MuscleGroup: String, CaseIterable, Codable, Sendable {
    case shouldersAndTraps = "Shoulders & traps"
    case legsAndGlutes = "Legs & glutes"
    case chest = "Chest"
    case back = "Back"
    case arms = "Arms"
    case custom = "Custom"
}

public nonisolated enum LoadBasis: String, CaseIterable, Codable, Sendable {
    case perHand = "per hand"
    case total
}

public nonisolated struct Lift: Identifiable, Hashable, Codable, Sendable {
    public let id: String
    public let name: String
    public let group: MuscleGroup
    public let equipment: String
    public let load: LoadBasis

    init(_ id: String, _ name: String, _ group: MuscleGroup, _ equipment: String, _ load: LoadBasis) {
        self.id = id
        self.name = name
        self.group = group
        self.equipment = equipment
        self.load = load
    }

    static let catalog: [Self] = [
        Self("dumbbell-shoulder-press", "Dumbbell shoulder press", .shouldersAndTraps, "Dumbbell", .perHand),
        Self("barbell-overhead-press", "Barbell overhead press", .shouldersAndTraps, "Barbell", .total),
        Self("machine-shoulder-press", "Machine shoulder press", .shouldersAndTraps, "Machine", .total),
        Self("lateral-raise", "Lateral raise", .shouldersAndTraps, "Dumbbell", .perHand),
        Self("dumbbell-shrug", "Dumbbell shrug", .shouldersAndTraps, "Dumbbell", .perHand),
        Self("barbell-shrug", "Barbell shrug", .shouldersAndTraps, "Barbell", .total),
        Self("barbell-back-squat", "Barbell back squat", .legsAndGlutes, "Barbell", .total),
        Self("goblet-squat", "Goblet squat", .legsAndGlutes, "Dumbbell", .total),
        Self("bulgarian-split-squat", "Bulgarian split squat", .legsAndGlutes, "Dumbbell", .perHand),
        Self("conventional-deadlift", "Conventional deadlift", .legsAndGlutes, "Barbell", .total),
        Self("romanian-deadlift", "Romanian deadlift", .legsAndGlutes, "Barbell", .total),
        Self("leg-press", "Leg press", .legsAndGlutes, "Machine", .total),
        Self("leg-extension", "Leg extension", .legsAndGlutes, "Machine", .total),
        Self("seated-leg-curl", "Seated leg curl", .legsAndGlutes, "Machine", .total),
        Self("hip-thrust", "Hip thrust", .legsAndGlutes, "Barbell", .total),
        Self("barbell-bench-press", "Barbell bench press", .chest, "Barbell", .total),
        Self("dumbbell-bench-press", "Dumbbell bench press", .chest, "Dumbbell", .perHand),
        Self("incline-dumbbell-press", "Incline dumbbell press", .chest, "Dumbbell", .perHand),
        Self("machine-chest-press", "Machine chest press", .chest, "Machine", .total),
        Self("cable-fly", "Cable fly", .chest, "Cable", .perHand),
        Self("lat-pulldown", "Lat pulldown", .back, "Cable", .total),
        Self("seated-cable-row", "Seated cable row", .back, "Cable", .total),
        Self("barbell-row", "Barbell row", .back, "Barbell", .total),
        Self("one-arm-dumbbell-row", "One-arm dumbbell row", .back, "Dumbbell", .perHand),
        Self("face-pull", "Face pull", .back, "Cable", .total),
        Self("dumbbell-curl", "Dumbbell curl", .arms, "Dumbbell", .perHand),
        Self("barbell-curl", "Barbell curl", .arms, "Barbell", .total),
        Self("hammer-curl", "Hammer curl", .arms, "Dumbbell", .perHand),
        Self("rope-triceps-pushdown", "Rope triceps pushdown", .arms, "Cable", .total),
        Self("straight-bar-triceps-pushdown", "Straight-bar triceps pushdown", .arms, "Cable", .total),
    ]
}
