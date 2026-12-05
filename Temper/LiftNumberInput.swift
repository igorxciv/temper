import Foundation

func formattedLiftNumber(_ value: Double) -> String {
    value.formatted(.number.grouping(.never).precision(.significantDigits(1...15)))
}

func positiveLiftNumber(_ text: String) -> Double? {
    let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
    let format = FloatingPointFormatStyle<Double>.number.grouping(.never)
    guard let number = trimmed.wholeMatch(of: format)?.output, number.isFinite, number > 0 else { return nil }
    return number
}
