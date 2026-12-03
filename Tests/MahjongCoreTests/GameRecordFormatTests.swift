import Foundation
import Testing
@testable import MahjongCore

/// Saved games must keep decoding after the code changes. If this fails, the
/// change broke existing saves: give new fields a default with `decodeIfPresent`
/// instead of editing this sample.
@Suite struct GameRecordFormatTests {
    static let savedV1 = #"""
    {
      "rules": {"startingPoints": 10000, "multiplier": 2, "minFan": 3, "falseWinPenalty": 384},
      "seats": [
        {"profileID": "11111111-1111-1111-1111-111111111111", "name": "Amy", "emoji": "🐯", "colorHex": "#E74C3C"},
        {"name": "Ben", "emoji": "", "colorHex": "#3498DB"},
        {"name": "Cat", "emoji": "", "colorHex": "#2ECC71"},
        {"name": "Dan", "emoji": "", "colorHex": "#F39C12"}
      ],
      "firstDealer": 2,
      "hands": [
        {"id": "AAAAAAAA-AAAA-AAAA-AAAA-AAAAAAAAAAAA", "recordedAt": 0, "hand": {"selfDraw": {"winner": 2, "fan": 3}}},
        {"id": "BBBBBBBB-BBBB-BBBB-BBBB-BBBBBBBBBBBB", "recordedAt": 60, "hand": {"discard": {"winner": 0, "discarder": 1, "fan": 5}}},
        {"id": "CCCCCCCC-CCCC-CCCC-CCCC-CCCCCCCCCCCC", "recordedAt": 120, "hand": {"falseWin": {"offender": 3}}},
        {"id": "DDDDDDDD-DDDD-DDDD-DDDD-DDDDDDDDDDDD", "recordedAt": 180, "hand": {"drawOut": {}}},
        {"id": "EEEEEEEE-EEEE-EEEE-EEEE-EEEEEEEEEEEE", "recordedAt": 240, "hand": {"adjustment": {"seat": 1, "amount": -50, "note": "fix"}}}
      ]
    }
    """#

    @Test func decodesTheVersionOneFormat() throws {
        let game = try GameRecord(jsonData: Data(Self.savedV1.utf8))
        #expect(game.rules.multiplier == 2)
        #expect(game.seats[.bottom].profileID == UUID(uuidString: "11111111-1111-1111-1111-111111111111"))
        #expect(game.seats[.right].profileID == nil)
        #expect(game.firstDealer == .top)
        #expect(game.hands.map(\.hand) == [
            .selfDraw(winner: .top, fan: 3),
            .discard(winner: .bottom, discarder: .right, fan: 5),
            .falseWin(offender: .left),
            .drawOut,
            .adjustment(seat: .right, amount: -50, note: "fix"),
        ])
        #expect(game.hands[1].recordedAt == Date(timeIntervalSinceReferenceDate: 60))
    }

    @Test func roundTrips() throws {
        let game = try GameRecord(jsonData: Data(Self.savedV1.utf8))
        #expect(try GameRecord(jsonData: game.jsonData()) == game)
    }

    @Test func rejectsAWrongSeatCount() throws {
        var json = try JSONSerialization.jsonObject(with: Data(Self.savedV1.utf8)) as! [String: Any]
        json["seats"] = (json["seats"] as! [Any]).dropLast().map { $0 }
        let broken = try JSONSerialization.data(withJSONObject: json)
        #expect(throws: DecodingError.self) { try GameRecord(jsonData: broken) }
    }
}
