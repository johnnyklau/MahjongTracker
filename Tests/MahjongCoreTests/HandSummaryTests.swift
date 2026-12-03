import Testing
@testable import MahjongCore

/// Summaries must read the same as the ones the app used to store.
@Suite struct HandSummaryTests {
    let names = PerSeat { ["Amy", "Ben", "Cat", "Dan"][$0.rawValue] }

    func summaries(_ hands: [Hand], firstDealer: Seat = .bottom) -> [String] {
        makeGame(firstDealer: firstDealer, hands: hands).replay().entries.map { $0.summary(names: names) }
    }

    @Test func wins() {
        #expect(summaries([.selfDraw(winner: .bottom, fan: 3), .discard(winner: .top, discarder: .right, fan: 13)]) == [
            "Amy tsumo 3 fan (+24)",
            "Cat wins Limit off Ben +1本 (+868)",
        ])
    }

    @Test func otherHands() {
        #expect(summaries([.falseWin(offender: .left), .drawOut, .adjustment(seat: .right, amount: -20, note: ""), .adjustment(seat: .top, amount: 5, note: "Typo")]) == [
            "Dan false win (-1152)",
            "Draw out — no winner",
            "Ben: -20 (Manual adjustment)",
            "Cat: +5 (Typo)",
        ])
    }

    @Test func matchesOldSummaryString() {
        let old = ScoringEngine.summaryString(winnerName: "Cat", winType: .dealIn, fan: 13, discarderName: "Ben", winnerDelta: 868, honba: 1)
        #expect(summaries([.selfDraw(winner: .bottom, fan: 3), .discard(winner: .top, discarder: .right, fan: 13)])[1] == old)
    }
}
