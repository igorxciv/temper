import Foundation
import TemperCore
import Testing
import UIKit

@testable import Temper

struct LiftFormattingTests {
    @Test func `Each built-in exercise has its own preview and custom exercises have a fallback`() throws {
        var library = ExerciseLibrary()
        let added = library.addCustom(named: "Row", equipment: "", load: .total)
        try #require(added != nil)
        let lifts = library.lifts()
        #expect(Set(lifts.map(\.previewName)).count == lifts.count)
        for lift in lifts {
            #expect(UIImage(named: lift.previewName) != nil, "Missing preview for \(lift.name)")
        }
    }

    @Test func `Same-named exercises show equipment beside their saved lookups`() throws {
        var library = ExerciseLibrary()
        let cableRow = library.addCustom(named: "Row", equipment: "Cable", load: .total)
        let machineRow = library.addCustom(named: "Row", equipment: "Machine", load: .total)
        let cable = try #require(cableRow)
        let machine = try #require(machineRow)
        library.saveMax(40, unit: .lb, for: cable.id)
        library.saveMax(50, unit: .kg, for: machine.id)

        #expect(library.recent.map(\.displayName) == ["Row (Machine)", "Row (Cable)"])
        let press = try #require(library.lifts(matching: "Dumbbell shoulder press").first)
        #expect(press.displayName == "Dumbbell shoulder press")

        let record = try #require(library.record(for: machine.id))
        #expect(machine.lookupText(record, locale: Locale(identifier: "de_DE")) == "75% · 37,5 kg total")
    }

    @Test func `Decimal input respects the locale and distinguishes clearing an increment from mistyping it`() {
        let format = LiftNumberFormat(locale: Locale(identifier: "de_DE"))
        #expect(format.parse("2,5") == .number(2.5))
        #expect(format.format(.number(2.5)) == "2,5")
        #expect(format.parse("") == .empty)
        for text in ["0", "-5", "2,5,0", "25 kg"] {
            #expect(format.parse(text) == .invalid(text))
        }
    }
}
