import Foundation

public nonisolated struct ExerciseLibrary: Codable, Equatable, Sendable {
    public private(set) var lastUnit: WeightUnit = .lb
    private var custom: [Lift] = []
    private var records: [Lift.ID: LiftRecord] = [:]
    private var recentIDs: [Lift.ID] = []

    public init() {}

    public func lifts(matching query: String = "") -> [Lift] {
        let terms = query.split(whereSeparator: \.isWhitespace).map(String.init)
        let all = Lift.catalog + custom
        guard !terms.isEmpty else { return all }
        return all.filter { lift in
            terms.allSatisfy { lift.name.localizedStandardContains($0) || lift.equipment.localizedStandardContains($0) }
        }
    }

    public mutating func addCustom(named name: String, equipment: String, load: LoadBasis) -> Lift? {
        let name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { return nil }
        let equipment = equipment.trimmingCharacters(in: .whitespacesAndNewlines)
        let lift = Lift(UUID().uuidString, name, .custom, equipment, load)
        custom.append(lift)
        return lift
    }

    public var recent: [Lift] {
        let catalog = lifts()
        return recentIDs.compactMap { id in catalog.first { $0.id == id } }
    }

    public func record(for id: Lift.ID) -> LiftRecord? { records[id] }

    public mutating func saveMax(_ weight: Double, unit: WeightUnit, for id: Lift.ID, on date: Date = .now) {
        guard weight.isFinite, weight > 0, lifts().contains(where: { $0.id == id }) else { return }
        let entry = MaxEntry(id: UUID(), date: date, weight: weight, unit: unit)
        if records[id] == nil {
            records[id] = LiftRecord(current: entry)
        } else {
            records[id]?.update(to: entry)
        }
        lastUnit = unit
        select(id)
    }

    public mutating func correctMax(_ entryID: UUID, weight: Double, unit: WeightUnit, for id: Lift.ID) {
        guard weight.isFinite, weight > 0 else { return }
        if let current = records[id]?.current, current.id == entryID, current.unit != unit {
            lastUnit = unit
        }
        records[id]?.correct(entryID, weight: weight, unit: unit)
    }

    public mutating func setLookup(percentage: Double, increment: Double?, for id: Lift.ID) {
        guard percentage.isFinite, percentage > 0 else { return }
        if let increment, !increment.isFinite || increment <= 0 { return }
        records[id]?.percentage = percentage
        records[id]?.increment = increment
        select(id)
    }

    public mutating func clearRecord(for id: Lift.ID) {
        records[id] = nil
        recentIDs.removeAll { $0 == id }
    }

    public mutating func select(_ id: Lift.ID) {
        guard records[id] != nil else { return }
        recentIDs.removeAll { $0 == id }
        recentIDs.insert(id, at: 0)
    }
}
