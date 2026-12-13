import Foundation

/// Clearing an optional increment removes it. A mistyped increment must instead keep Save disabled.
nonisolated enum LiftNumberInput: Equatable {
    case empty
    case number(Double)
    case invalid(String)

    var value: Double? {
        if case .number(let number) = self { return number }
        return nil
    }
}

nonisolated struct LiftNumberFormat: ParseableFormatStyle, ParseStrategy {
    let locale: Locale
    var parseStrategy: Self { self }

    private var style: FloatingPointFormatStyle<Double> {
        .number.locale(locale).grouping(.never).precision(.significantDigits(1...15))
    }

    func format(_ input: LiftNumberInput) -> String {
        switch input {
        case .empty: ""
        case .number(let number): style.format(number)
        case .invalid(let text): text
        }
    }

    func parse(_ text: String) -> LiftNumberInput {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return .empty }
        guard let number = trimmed.wholeMatch(of: style)?.output, number.isFinite, number > 0 else {
            return .invalid(text)
        }
        return .number(number)
    }
}
