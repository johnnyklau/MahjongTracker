import Foundation
import SwiftData

/// Stores one game. The game itself is a `GameRecord`, saved as JSON so that
/// new kinds of hands or rules need no SwiftData migration.
@Model
final class Game {
    var id: UUID = UUID()
    var createdAt: Date = Date()
    /// Set when the game is finished. Active games have none.
    var endedAt: Date? = nil
    var introCompleted: Bool = false
    var recordData: Data = Data()

    init(record: GameRecord) {
        recordData = (try? record.jsonData()) ?? Data()
    }

    /// The decoded game, or nil if the saved data can't be read.
    var record: GameRecord? {
        try? GameRecord(jsonData: recordData)
    }

    func update(_ change: (inout GameRecord) -> Void) {
        guard var record else { return }
        change(&record)
        if let data = try? record.jsonData() {
            recordData = data
        }
    }
}
