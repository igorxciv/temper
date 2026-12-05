import Foundation

public nonisolated enum WeightUnit: String, CaseIterable, Codable, Sendable {
    case lb
    case kg
}

public nonisolated struct MaxEntry: Identifiable, Codable, Equatable, Sendable {
    public let id: UUID
    public let date: Date
    public internal(set) var weight: Double
    public let unit: WeightUnit
}

public nonisolated struct AvailableWeight: Equatable, Sendable {
    public let weight: Double
    public let percentage: Double
}

public nonisolated struct LiftRecord: Codable, Equatable, Sendable {
    public internal(set) var current: MaxEntry
    public internal(set) var percentage = 75.0
    public internal(set) var increment: Double?

    var earlier: [MaxEntry] = []
    public var history: [MaxEntry] { [current] + earlier }

    mutating func correct(_ entryID: UUID, weight: Double) {
        if current.id == entryID {
            current.weight = weight
        } else if let index = earlier.firstIndex(where: { $0.id == entryID }) {
            earlier[index].weight = weight
        }
    }

    public var exactWeight: Double { current.weight * percentage / 100 }
    public var alternatives: [AvailableWeight] {
        guard let increment else { return [] }
        let steps = exactWeight / increment
        // A target on a decimal increment can miss the integer by a few floating-point steps.
        guard steps.isFinite, abs(steps - steps.rounded()) > 4 * steps.ulp else { return [] }
        return [steps.rounded(.down), steps.rounded(.up)].map { step in
            let weight = step * increment
            return AvailableWeight(weight: weight, percentage: weight * 100 / current.weight)
        }
    }
}
