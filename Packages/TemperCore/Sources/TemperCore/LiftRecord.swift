import Foundation

public nonisolated struct LiftRecord: Codable, Equatable, Sendable {
    public private(set) var current: MaxEntry {
        didSet {
            if current.unit != oldValue.unit { increment = nil }
        }
    }
    public static let defaultPercentage = 75.0
    public internal(set) var percentage = Self.defaultPercentage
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

    private var target: TrainingWeight {
        TrainingWeight(max: current.weight, percentage: percentage, increment: increment)
    }

    public var exactWeight: Double { target.exactWeight }
    public var alternatives: [AvailableWeight] { target.alternatives }
}
