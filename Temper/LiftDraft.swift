import TemperCore

struct LiftDraft: Equatable {
    var weight: LiftNumberInput
    var unit: WeightUnit {
        didSet {
            if unit != oldValue { increment = .empty }
        }
    }
    var percentage: LiftNumberInput
    var increment: LiftNumberInput

    init(record: LiftRecord?, lastUnit: WeightUnit) {
        weight = record.map { .number($0.current.weight) } ?? .empty
        unit = record?.current.unit ?? lastUnit
        percentage = .number(record?.percentage ?? LiftRecord.defaultPercentage)
        increment = record?.increment.map(LiftNumberInput.number) ?? .empty
    }

    var target: TrainingWeight? {
        guard let max = weight.value, let percent = percentage.value else { return nil }
        return TrainingWeight(max: max, percentage: percent, increment: increment.value)
    }

    var sliderValue: Double {
        get { min(100, max(1, percentage.value ?? LiftRecord.defaultPercentage)) }
        set { percentage = .number(newValue) }
    }

    var isValid: Bool {
        target?.exactWeight.isFinite == true && (increment == .empty || increment.value != nil)
    }

    func save(to library: inout ExerciseLibrary, for id: Lift.ID) {
        guard isValid, let weight = weight.value, let percentage = percentage.value else { return }
        let current = library.record(for: id)?.current
        if weight != current?.weight || unit != current?.unit {
            library.saveMax(weight, unit: unit, for: id)
        }
        library.setLookup(percentage: percentage, increment: increment.value, for: id)
    }
}
