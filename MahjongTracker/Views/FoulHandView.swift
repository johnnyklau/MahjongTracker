import SwiftUI

struct FoulHandView: View {
    let record: GameRecord
    var onRecord: (Hand) -> Void
    @Environment(\.dismiss) private var dismiss

    @State private var offender: Seat = .bottom

    var body: some View {
        let round = record.replay().round
        NavigationStack {
            Form {
                Section("Offender") {
                    PlayerSegmentedPicker(seats: record.seats, selection: $offender)
                        .listRowInsets(MahjongTheme.Layout.formRowInset)
                }
                .listRowBackground(MahjongTheme.tileBackground)

                Section("Penalty Preview") {
                    HStack {
                        Text("Flat penalty")
                        Spacer()
                        Text("\(record.rules.falseWinPenalty) pts per player")
                    }
                    .font(.caption)
                    .foregroundColor(MahjongTheme.secondaryText)

                    PaymentPreviewRows(
                        seats: record.seats,
                        dealer: round.dealer,
                        deltas: ScoringEngine.deltas(for: .falseWin(offender: offender), honba: round.honba, rules: record.rules)
                    )
                }
                .listRowBackground(MahjongTheme.tileBackground)
            }
            .gameSheetStyle("False Win")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Confirm") {
                        onRecord(.falseWin(offender: offender))
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
            }
        }
    }
}
