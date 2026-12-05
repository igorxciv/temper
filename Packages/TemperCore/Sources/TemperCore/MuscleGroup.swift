import Foundation

public nonisolated enum MuscleGroup: String, CaseIterable, Codable, Sendable {
    case shouldersAndTraps = "Shoulders & traps"
    case legsAndGlutes = "Legs & glutes"
    case chest = "Chest"
    case back = "Back"
    case arms = "Arms"
    case custom = "Custom"
}
