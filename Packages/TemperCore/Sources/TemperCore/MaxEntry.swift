import Foundation

public nonisolated struct MaxEntry: Identifiable, Codable, Equatable, Sendable {
    public let id: UUID
    public let date: Date
    public let weight: Double
    public let unit: WeightUnit

    func corrected(weight: Double, unit: WeightUnit) -> Self {
        Self(id: id, date: date, weight: weight, unit: unit)
    }
}
