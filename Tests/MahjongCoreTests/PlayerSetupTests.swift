import Foundation
import Testing
@testable import MahjongCore

@Suite struct PlayerSetupTests {
    let amyID = UUID()

    func profile(_ name: String, color: String, id: UUID = UUID()) -> SeatAssignment {
        SeatAssignment(profileID: id, name: name, colorHex: color)
    }

    @Test func guestsGetPaletteColorsInOrder() {
        let colored = SeatAssignment.coloringGuests((0..<4).map { SeatAssignment(name: "G\($0)") })
        #expect(colored.map(\.colorHex) == ["#E74C3C", "#3498DB", "#2ECC71", "#F39C12"])
    }

    @Test func guestsSkipColorsProfilesAlreadyUse() {
        let players = [
            SeatAssignment(name: "G0"),
            profile("Amy", color: "#e74c3c"),        // first palette color, different case
            SeatAssignment(name: "G2"),
            profile("Ben", color: "#123456"),        // not a palette color
        ]
        #expect(SeatAssignment.coloringGuests(players).map(\.colorHex) == ["#3498DB", "#e74c3c", "#2ECC71", "#123456"])
    }

    @Test func profileResultIsTheirFinishingPlace() {
        var game = makeGame()
        game.seats = PerSeat { seat in
            seat == .top ? profile("Amy", color: "", id: amyID) : SeatAssignment(name: "G\(seat.rawValue)")
        }
        game.record(.discard(winner: .right, discarder: .top, fan: 3))   // top pays 16
        let result = game.result(forProfile: amyID)
        #expect(result == Standing(seat: .top, points: 9_984, place: 4))
        #expect(game.result(forProfile: UUID()) == nil)
    }
}
