import Foundation

/// A position at the table, listed in turn order. The cases match where each
/// player sits on the game board, so a seat is also a board slot.
nonisolated enum Seat: Int, CaseIterable, Codable, Identifiable, Comparable, Sendable {
    case bottom, right, top, left

    var id: Int { rawValue }

    /// The next seat in turn order. The deal passes this way.
    var next: Seat { Seat(rawValue: (rawValue + 1) % 4)! }

    /// The seat wind this seat holds while `dealer` is East.
    func wind(dealer: Seat) -> Wind {
        Wind(rawValue: (rawValue - dealer.rawValue + 4) % 4)!
    }

    static func < (a: Seat, b: Seat) -> Bool { a.rawValue < b.rawValue }
}

/// Exactly one value for each of the four seats.
nonisolated struct PerSeat<Value> {
    private var storage: [Value]

    init(_ make: (Seat) -> Value) {
        storage = Seat.allCases.map(make)
    }

    init(repeating value: Value) {
        storage = Array(repeating: value, count: 4)
    }

    subscript(seat: Seat) -> Value {
        get { storage[seat.rawValue] }
        set { storage[seat.rawValue] = newValue }
    }

    /// The values in seat order.
    var values: [Value] { storage }

    func map<T>(_ transform: (Value) -> T) -> PerSeat<T> {
        PerSeat<T> { transform(self[$0]) }
    }
}

nonisolated extension PerSeat: Equatable where Value: Equatable {}
nonisolated extension PerSeat: Sendable where Value: Sendable {}

nonisolated extension PerSeat: Codable where Value: Codable {
    init(from decoder: Decoder) throws {
        let values = try decoder.singleValueContainer().decode([Value].self)
        guard values.count == 4 else {
            throw DecodingError.dataCorrupted(.init(
                codingPath: decoder.codingPath,
                debugDescription: "Expected 4 seats, found \(values.count)"
            ))
        }
        storage = values
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(storage)
    }
}

nonisolated extension PerSeat where Value: AdditiveArithmetic {
    static func + (a: PerSeat, b: PerSeat) -> PerSeat {
        PerSeat { a[$0] + b[$0] }
    }
}
