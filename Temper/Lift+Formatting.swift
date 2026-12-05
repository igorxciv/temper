import Foundation
import TemperCore

extension Lift {
    func weightText(_ weight: Double, unit: WeightUnit) -> String {
        let value = weight.formatted(.number.precision(.significantDigits(1...15)))
        return String(localized: "\(value) \(unit.rawValue) \(load.rawValue)")
    }

    func lookupText(_ record: LiftRecord) -> String {
        let percent = record.percentage.formatted(.number.precision(.significantDigits(1...15)))
        let weight = weightText(record.exactWeight, unit: record.current.unit)
        return String(localized: "\(percent)% · \(weight)")
    }
}
