public nonisolated struct TrainingWeight: Sendable {
    private let max: Double
    private let increment: Double?
    public let exactWeight: Double

    public init(max: Double, percentage: Double, increment: Double?) {
        self.max = max
        self.increment = increment
        exactWeight = max * percentage / 100
    }

    public var alternatives: [AvailableWeight] {
        guard let increment else { return [] }
        let steps = exactWeight / increment
        // A target on a decimal increment can miss the integer by a few floating-point steps.
        guard steps.isFinite, abs(steps - steps.rounded()) > 4 * steps.ulp else { return [] }
        return [steps.rounded(.down), steps.rounded(.up)].filter { $0 > 0 }.map { step in
            let weight = step * increment
            return AvailableWeight(weight: weight, percentage: weight * 100 / max)
        }
    }
}
