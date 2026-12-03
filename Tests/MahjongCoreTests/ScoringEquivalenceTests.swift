import Testing
@testable import MahjongCore

/// The new `deltas(for:honba:rules:)` must pay exactly what the old
/// seat-index functions paid, for every combination the app can produce.
@Suite struct ScoringEquivalenceTests {
    @Test func selfDrawMatchesOldTsumo() {
        for fan in 0...14 { for multiplier in [1, 2, 5, 1000] { for honba in 0...3 { for winner in Seat.allCases {
            var rules = Rules(); rules.multiplier = multiplier
            let new = ScoringEngine.deltas(for: .selfDraw(winner: winner, fan: fan), honba: honba, rules: rules)
            let old = ScoringEngine.tsumoDeltas(fan: fan, multiplier: multiplier, winnerSeatIndex: winner.rawValue, honba: honba)
            #expect(new.values == old)
        } } } }
    }

    @Test func discardMatchesOldDealIn() {
        for fan in 0...14 { for multiplier in [1, 3] { for honba in 0...3 {
            for winner in Seat.allCases { for discarder in Seat.allCases where discarder != winner {
                var rules = Rules(); rules.multiplier = multiplier
                let new = ScoringEngine.deltas(for: .discard(winner: winner, discarder: discarder, fan: fan), honba: honba, rules: rules)
                let old = ScoringEngine.dealInDeltas(fan: fan, multiplier: multiplier, winnerSeatIndex: winner.rawValue, discarderSeatIndex: discarder.rawValue, honba: honba)
                #expect(new.values == old)
            } }
        } } }
    }

    @Test func falseWinMatchesOldFoulHand() {
        for penalty in [100, 384, 10_000] { for offender in Seat.allCases {
            var rules = Rules(); rules.falseWinPenalty = penalty
            let new = ScoringEngine.deltas(for: .falseWin(offender: offender), honba: 2, rules: rules)
            #expect(new.values == ScoringEngine.foulHandDeltas(penalty: penalty, offenderSeatIndex: offender.rawValue))
        } }
    }
}
