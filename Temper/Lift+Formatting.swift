import Foundation
import TemperCore

extension Lift {
    var previewName: String { "LiftPreviews/\(group == .custom ? "custom" : id)" }

    var displayName: String {
        guard !equipment.isEmpty, !name.localizedStandardContains(equipment) else { return name }
        return "\(name) (\(equipment))"
    }

    func weightText(_ weight: Double, unit: WeightUnit, locale: Locale) -> String {
        let value = weight.formatted(.number.locale(locale).precision(.significantDigits(1...15)))
        return String(localized: "\(value) \(unit.rawValue) \(load.rawValue)", locale: locale)
    }

    func lookupText(_ record: LiftRecord, locale: Locale) -> String {
        let percent = record.percentage.formatted(.number.locale(locale).precision(.significantDigits(1...15)))
        let weight = weightText(record.exactWeight, unit: record.current.unit, locale: locale)
        return String(localized: "\(percent)% · \(weight)", locale: locale)
    }
}
