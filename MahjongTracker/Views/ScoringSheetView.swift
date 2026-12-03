import SwiftUI

struct ScoringSheetView: View {
    let record: GameRecord
    var onRecord: (Hand) -> Void
    @Environment(\.dismiss) private var dismiss

    private enum WinKind { case selfDraw, discard }

    @State private var kind: WinKind = .discard
    @State private var winner: Seat
    @State private var discarder: Seat
    @State private var fan: Int = 3
    @State private var isLimitHand = false

    init(record: GameRecord, initialWinner: Seat, onRecord: @escaping (Hand) -> Void) {
        self.record = record
        self.onRecord = onRecord
        _winner = State(initialValue: initialWinner)
        _discarder = State(initialValue: initialWinner.next)
    }

    private var round: Round { record.replay().round }
    private var effectiveFan: Int { isLimitHand ? ScoringEngine.limitFan : fan }

    private var hand: Hand {
        switch kind {
        case .selfDraw: .selfDraw(winner: winner, fan: effectiveFan)
        case .discard: .discard(winner: winner, discarder: discarder, fan: effectiveFan)
        }
    }

    private var meetsMinimumFan: Bool { effectiveFan >= record.rules.minFan }

    var body: some View {
        let round = self.round
        NavigationStack {
            Form {
                Section("Win Type") {
                    Picker("Win Type", selection: $kind) {
                        Text("Tsumo (Self-Draw)").tag(WinKind.selfDraw)
                        Text("Deal-in (Discard)").tag(WinKind.discard)
                    }
                    .pickerStyle(.segmented)
                    .listRowInsets(MahjongTheme.Layout.formRowInset)
                }
                .listRowBackground(MahjongTheme.tileBackground)

                Section("Winner") {
                    PlayerSegmentedPicker(seats: record.seats, selection: $winner)
                        .listRowInsets(MahjongTheme.Layout.formRowInset)
                }
                .listRowBackground(MahjongTheme.tileBackground)

                if kind == .discard {
                    Section("Discarder") {
                        PlayerSegmentedPicker(seats: record.seats, selection: $discarder, excluding: winner)
                            .listRowInsets(MahjongTheme.Layout.formRowInset)
                    }
                    .listRowBackground(MahjongTheme.tileBackground)
                }

                Section("Fan Count") {
                    Toggle("Limit Hand (13+ fan = 384 pts)", isOn: $isLimitHand)
                        .foregroundColor(MahjongTheme.primaryText)

                    if !isLimitHand {
                        Stepper(value: $fan, in: 0...12) {
                            HStack {
                                Text("\(fan) fan")
                                    .font(.headline)
                                    .foregroundColor(MahjongTheme.primaryText)
                                Spacer()
                                Text("\(ScoringEngine.points(for: fan)) pts")
                                    .foregroundColor(MahjongTheme.secondaryText)
                            }
                        }
                    }
                }
                .listRowBackground(MahjongTheme.tileBackground)

                if !meetsMinimumFan {
                    Section {
                        Label(
                            "Minimum \(record.rules.minFan) fan required to win",
                            systemImage: "exclamationmark.triangle.fill"
                        )
                        .foregroundColor(.orange)
                    }
                    .listRowBackground(MahjongTheme.tileBackground)
                }

                Section("Payment Preview") {
                    if round.honba > 0 {
                        Label("Includes \(round.honba)本 bonus", systemImage: "plus.circle.fill")
                            .font(.caption)
                            .foregroundColor(.orange)
                    }
                    PaymentPreviewRows(
                        seats: record.seats,
                        dealer: round.dealer,
                        deltas: ScoringEngine.deltas(for: hand, honba: round.honba, rules: record.rules)
                    )
                }
                .listRowBackground(MahjongTheme.tileBackground)
            }
            .gameSheetStyle("Score Hand")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Confirm") {
                        onRecord(hand)
                        dismiss()
                    }
                    .disabled(!meetsMinimumFan)
                    .fontWeight(.semibold)
                }
            }
            .onChange(of: winner) { _, newWinner in
                if discarder == newWinner { discarder = newWinner.next }
            }
        }
    }
}
