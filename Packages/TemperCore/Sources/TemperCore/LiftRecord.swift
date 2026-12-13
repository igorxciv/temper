import Foundation

public nonisolated struct LiftRecord: Codable, Equatable, Sendable {
    public private(set) var current: MaxEntry {
        didSet {
            if current.unit != oldValue.unit { increment = nil }
        }
    }
    public internal(set) var percentage = 75.0
    public internal(set) var increment: Double?

    private var earlier: [MaxEntry] = []
    public var history: [MaxEntry] { [current] + earlier }

    init(current: MaxEntry) {
        self.current = current
    }

    mutating func update(to entry: MaxEntry) {
        earlier.insert(current, at: 0)
        current = entry
    }

    mutating func correct(_ entryID: UUID, weight: Double, unit: WeightUnit) {
        if current.id == entryID {
            current = current.corrected(weight: weight, unit: unit)
        } else if let index = earlier.firstIndex(where: { $0.id == entryID }) {
            earlier[index] = earlier[index].corrected(weight: weight, unit: unit)
        }
    }

    public var exactWeight: Double { current.weight * percentage / 100 }
    public var alternatives: [AvailableWeight] {
        guard let increment else { return [] }
        let steps = exactWeight / increment
        // A target on a decimal increment can miss the integer by a few floating-point steps.
        guard steps.isFinite, abs(steps - steps.rounded()) > 4 * steps.ulp else { return [] }
        return [steps.rounded(.down), steps.rounded(.up)].filter { $0 > 0 }.map { step in
            let weight = step * increment
            return AvailableWeight(weight: weight, percentage: weight * 100 / current.weight)
        }
    }
}
