import Testing
@testable import MahjongCore

@Suite struct SeatTests {
    /// The dealer is East and the winds follow turn order: bottom, right, top, left.
    @Test(arguments: [
        (Seat.bottom, ["東", "南", "西", "北"]),
        (Seat.right, ["北", "東", "南", "西"]),
        (Seat.top, ["西", "北", "東", "南"]),
        (Seat.left, ["南", "西", "北", "東"]),
    ])
    func seatWindsFollowTheDealer(dealer: Seat, winds: [String]) {
        #expect(Seat.allCases.map { $0.wind(dealer: dealer).character } == winds)
    }

    @Test func turnOrderWrapsAround() {
        #expect(Seat.allCases.map(\.next) == [.right, .top, .left, .bottom])
    }

    @Test func roundNames() {
        let round = Round(wind: .south, dealer: .left, number: 3)
        #expect(round.label == "南3")
        #expect(round.title == "South Round 3")
        #expect(Wind.allCases.map(\.label) == ["East", "South", "West", "North"])
    }

    @Test func namesMapInSeatOrder() {
        let game = makeGame()
        #expect(game.seats.map(\.name).values == ["P0", "P1", "P2", "P3"])
    }
}
