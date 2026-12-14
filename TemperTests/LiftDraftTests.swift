import TemperCore
import Testing

@testable import Temper

struct LiftDraftTests {
    @Test func `Dragging previews the load before saving and never adds a max for a percentage change`() throws {
        var library = ExerciseLibrary()
        let lift = try #require(library.lifts().first)
        var draft = LiftDraft(record: nil, lastUnit: .kg)
        #expect(!draft.isValid)
        #expect(draft.target == nil)

        draft.weight = .number(50)
        draft.increment = .number(5)
        #expect(draft.target?.exactWeight == 37.5)
        #expect(draft.target?.alternatives.map(\.weight) == [35, 40])
        draft.sliderValue = 60
        #expect(draft.target?.exactWeight == 30)
        #expect(library.record(for: lift.id) == nil)
        draft.save(to: &library, for: lift.id)

        let saved = try #require(library.record(for: lift.id))
        #expect(saved.percentage == 60)
        #expect(saved.current.unit == .kg)
        #expect(saved.increment == 5)
        draft.sliderValue = 76
        #expect(draft.target?.exactWeight == 38)
        #expect(library.record(for: lift.id) == saved)
        draft.save(to: &library, for: lift.id)
        #expect(library.record(for: lift.id)?.history == saved.history)
        #expect(library.record(for: lift.id)?.exactWeight == 38)

        draft.weight = .number(100)
        draft.unit = .lb
        #expect(draft.increment == .empty)
        #expect(draft.target?.exactWeight == 76)
        draft.save(to: &library, for: lift.id)
        #expect(library.record(for: lift.id)?.history.map(\.weight) == [100, 50])
        #expect(library.record(for: lift.id)?.increment == nil)
    }

    @Test func `Manual percentages survive the slider range and invalid input cannot overwrite a record`() throws {
        var library = ExerciseLibrary()
        let lift = try #require(library.lifts().first)
        library.saveMax(80, unit: .kg, for: lift.id)
        library.setLookup(percentage: 102.5, increment: 2.5, for: lift.id)
        let saved = try #require(library.record(for: lift.id))
        var draft = LiftDraft(record: saved, lastUnit: .lb)
        #expect(draft.sliderValue == 100)
        #expect(draft.target?.exactWeight == 82)
        draft.weight = .number(100)
        draft.increment = .invalid("2..5")
        #expect(!draft.isValid)
        draft.save(to: &library, for: lift.id)
        #expect(library.record(for: lift.id) == saved)
        draft.increment = .empty
        draft.save(to: &library, for: lift.id)
        #expect(library.record(for: lift.id)?.increment == nil)
        #expect(library.record(for: lift.id)?.exactWeight == 102.5)
        draft.percentage = .empty
        #expect(!draft.isValid)
        #expect(draft.target == nil)
    }
}
