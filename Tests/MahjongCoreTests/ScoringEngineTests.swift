import Testing
@testable import MahjongCore

@Suite struct ScoringEngineTests {
    @Test func fanToPointsTable() {
        let expected = [1, 2, 4, 8, 16, 24, 32, 48, 64, 96, 128, 192, 256, 384]
        #expect((0...13).map(ScoringEngine.points(for:)) == expected)
        #expect(ScoringEngine.points(for: 20) == 384)
        #expect(ScoringEngine.points(for: -1) == 1)
    }

    func deltas(_ hand: Hand, honba: Int = 0, _ configure: (inout Rules) -> Void = { _ in }) -> [Int] {
        var rules = Rules()
        configure(&rules)
        return ScoringEngine.deltas(for: hand, honba: honba, rules: rules).values
    }

    @Test func selfDrawEachLoserPaysBasePlusHonba() {
        #expect(deltas(.selfDraw(winner: .right, fan: 3), honba: 2) { $0.multiplier = 2 } == [-216, 648, -216, -216])
    }

    @Test func discardDiscarderPaysDoubleBasePlusHonba() {
        #expect(deltas(.discard(winner: .bottom, discarder: .top, fan: 3), honba: 1) == [116, 0, -116, 0])
    }

    @Test func limitHandPaysTheLimit() {
        #expect(deltas(.discard(winner: .bottom, discarder: .top, fan: 13)) == [768, 0, -768, 0])
    }

    @Test func falseWinPaysFlatPenaltyIgnoringMultiplierAndHonba() {
        #expect(deltas(.falseWin(offender: .left), honba: 3) { $0.multiplier = 10 } == [384, 384, 384, -1152])
    }

    @Test func drawOutAndAdjustment() {
        #expect(deltas(.drawOut, honba: 2) == [0, 0, 0, 0])
        #expect(deltas(.adjustment(seat: .top, amount: -40, note: "")) == [0, 0, -40, 0])
    }
}
