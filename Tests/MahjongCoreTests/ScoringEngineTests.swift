import Testing
@testable import MahjongCore

@Suite struct ScoringEngineTests {
    @Test func fanToPointsTable() {
        let expected = [1, 2, 4, 8, 16, 24, 32, 48, 64, 96, 128, 192, 256, 384]
        #expect((0...13).map(ScoringEngine.points(for:)) == expected)
        #expect(ScoringEngine.points(for: 20) == 384)
        #expect(ScoringEngine.points(for: -1) == 1)
    }

    @Test func tsumoEachLoserPaysBasePlusHonba() {
        let d = ScoringEngine.tsumoDeltas(fan: 3, multiplier: 2, winnerSeatIndex: 1, honba: 2)
        #expect(d == [-216, 648, -216, -216])
    }

    @Test func dealInDiscarderPaysDoubleBasePlusHonba() {
        let d = ScoringEngine.dealInDeltas(fan: 3, multiplier: 1, winnerSeatIndex: 0, discarderSeatIndex: 2, honba: 1)
        #expect(d == [116, 0, -116, 0])
    }

    @Test func falseWinPaysFlatPenaltyToEachOther() {
        #expect(ScoringEngine.foulHandDeltas(penalty: 384, offenderSeatIndex: 3) == [384, 384, 384, -1152])
    }
}
