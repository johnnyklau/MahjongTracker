import Foundation
@testable import MahjongCore

/// Deterministic random numbers so seating tests are repeatable.
struct SplitMix64: RandomNumberGenerator {
    var state: UInt64
    mutating func next() -> UInt64 {
        state &+= 0x9E37_79B9_7F4A_7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
        z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
        return z ^ (z >> 31)
    }
}

func makeGame(firstDealer: Seat = .bottom, rules: Rules = Rules(), hands: [Hand] = []) -> GameRecord {
    var game = GameRecord(
        rules: rules,
        seats: PerSeat { SeatAssignment(name: "P\($0.rawValue)") },
        firstDealer: firstDealer
    )
    for hand in hands { game.record(hand) }
    return game
}

/// A win by the seat after the current dealer, which always passes the deal.
func nonDealerWin(_ game: GameRecord) -> Hand {
    .selfDraw(winner: game.replay().round.dealer.next, fan: 3)
}
