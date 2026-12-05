import Foundation
import TemperCore
import Testing

struct ExerciseLibraryTests {
    @Test func `On first use all muscle groups can be browsed and lifts can be found by name or equipment`() {
        let library = ExerciseLibrary()

        #expect(library.lifts().count == 30)
        #expect(Set(library.lifts().map(\.id)).count == 30)
        #expect(
            library.lifts().filter { $0.group == .shouldersAndTraps }.map(\.name) == [
                "Dumbbell shoulder press", "Barbell overhead press", "Machine shoulder press", "Lateral raise",
                "Dumbbell shrug", "Barbell shrug",
            ])
        #expect(library.lifts().filter { $0.group == .legsAndGlutes }.count == 9)
        #expect(library.lifts().filter { $0.group == .chest }.count == 5)
        #expect(library.lifts().filter { $0.group == .back }.count == 5)
        #expect(library.lifts().filter { $0.group == .arms }.count == 5)
        #expect(
            library.lifts(matching: "  SHOULDER PRESS ").map(\.name) == [
                "Dumbbell shoulder press", "Machine shoulder press",
            ])
        #expect(library.lifts(matching: "dumbbell").contains { $0.name == "Lateral raise" })
    }

    @Test func `Reopening a saved shoulder press shows 75 percent and 30 pounds per hand in recent lifts`() throws {
        var library = ExerciseLibrary()
        let lift = try #require(library.lifts(matching: "Dumbbell shoulder press").first)

        library.saveMax(40, unit: .lb, for: lift.id)
        let reopened = try JSONDecoder().decode(ExerciseLibrary.self, from: JSONEncoder().encode(library))

        #expect(reopened.recent == [lift])
        let recent = try #require(reopened.recent.first)
        let record = try #require(reopened.record(for: recent.id))
        #expect(recent.load == .perHand)
        #expect(record.current.weight == 40)
        #expect(record.current.unit == .lb)
        #expect(record.percentage == 75)
        #expect(record.exactWeight == 30)
        #expect(record.increment == nil)
        #expect(record.alternatives.isEmpty)
    }

    @Test func `Equipment variations keep their own lookup and report the weights on either side of a target`() throws {
        var library = ExerciseLibrary()
        let dumbbell = try #require(library.lifts(matching: "Dumbbell shoulder press").first)
        let machine = try #require(library.lifts(matching: "Machine shoulder press").first)
        library.saveMax(50, unit: .lb, for: dumbbell.id)
        library.setLookup(percentage: 75, increment: 5, for: dumbbell.id)
        library.saveMax(60, unit: .kg, for: machine.id)
        library.setLookup(percentage: 80, increment: 2, for: machine.id)
        library.select(dumbbell.id)

        let reopened = try JSONDecoder().decode(ExerciseLibrary.self, from: JSONEncoder().encode(library))
        #expect(reopened.lastUnit == .kg)
        #expect(reopened.recent == [dumbbell, machine])
        let press = try #require(reopened.record(for: dumbbell.id))
        #expect(press.current.unit == .lb)
        #expect(press.percentage == 75)
        #expect(press.increment == 5)
        #expect(press.exactWeight == 37.5)
        #expect(press.alternatives.map(\.weight) == [35, 40])
        #expect(press.alternatives.map(\.percentage) == [70, 80])
        let other = try #require(reopened.record(for: machine.id))
        #expect(other.current.unit == .kg)
        #expect(other.percentage == 80)
        #expect(other.increment == 2)
        #expect(other.exactWeight == 48)
        #expect(other.alternatives.isEmpty)
    }

    @Test func `Updating the max preserves lookup settings and corrections edit the chosen dated entry`() throws {
        var library = ExerciseLibrary()
        let lift = try #require(library.lifts(matching: "Barbell back squat").first)
        let first = Date(timeIntervalSince1970: 100)
        let second = Date(timeIntervalSince1970: 200)
        library.saveMax(100, unit: .lb, for: lift.id, on: first)
        library.setLookup(percentage: 80, increment: 5, for: lift.id)
        let original = try #require(library.record(for: lift.id)?.current)
        library.saveMax(60, unit: .kg, for: lift.id, on: second)
        let current = try #require(library.record(for: lift.id)?.current)

        library.correctMax(original.id, weight: 110, for: lift.id)
        let corrected = try #require(library.record(for: lift.id))
        #expect(corrected.exactWeight == 48)
        #expect(corrected.history.map(\.weight) == [60, 110])
        library.correctMax(current.id, weight: 65, for: lift.id)
        let reopened = try JSONDecoder().decode(ExerciseLibrary.self, from: JSONEncoder().encode(library))
        let record = try #require(reopened.record(for: lift.id))
        #expect(lift.load == .total)
        #expect(record.exactWeight == 52)
        #expect(record.increment == 5)
        #expect(record.history.map(\.id) == [current.id, original.id])
        #expect(record.history.map(\.date) == [second, first])
        #expect(record.history.map(\.unit) == [.kg, .lb])
        #expect(record.history.map(\.weight) == [65, 110])
    }

    @Test func `A custom lift can be found and used again with its own max history`() throws {
        var library = ExerciseLibrary()
        let added = library.addCustom(named: "  Belt squat ", equipment: "Lever", load: .total)
        let lift = try #require(added)
        library.saveMax(75, unit: .kg, for: lift.id)
        library.saveMax(80, unit: .kg, for: lift.id)
        let reopened = try JSONDecoder().decode(ExerciseLibrary.self, from: JSONEncoder().encode(library))

        #expect(reopened.lifts(matching: "belt") == [lift])
        #expect(lift.name == "Belt squat")
        #expect(lift.group == .custom)
        #expect(lift.equipment == "Lever")
        #expect(reopened.recent == [lift])
        let record = try #require(reopened.record(for: lift.id))
        #expect(record.history.map(\.weight) == [80, 75])
        #expect(record.exactWeight == 60)
    }

    @Test func `Clearing a record removes saved lookups while the lift can still be selected again`() throws {
        var library = ExerciseLibrary()
        let lift = try #require(library.lifts(matching: "Barbell shrug").first)
        library.saveMax(80, unit: .kg, for: lift.id)
        library.setLookup(percentage: 90, increment: 5, for: lift.id)
        library.clearRecord(for: lift.id)
        var reopened = try JSONDecoder().decode(ExerciseLibrary.self, from: JSONEncoder().encode(library))

        #expect(reopened.recent.isEmpty)
        #expect(reopened.record(for: lift.id) == nil)
        #expect(reopened.lifts(matching: "Barbell shrug") == [lift])
        reopened.saveMax(70, unit: reopened.lastUnit, for: lift.id)
        let record = try #require(reopened.record(for: lift.id))
        #expect(record.current.unit == .kg)
        #expect(record.history.count == 1)
        #expect(record.exactWeight == 52.5)
        #expect(record.increment == nil)
    }
}
