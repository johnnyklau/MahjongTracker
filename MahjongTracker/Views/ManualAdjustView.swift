import SwiftUI

struct ManualAdjustView: View {
    let record: GameRecord
    var onRecord: (Hand) -> Void
    @Environment(\.dismiss) private var dismiss

    @State private var seat: Seat = .bottom
    @State private var amountString: String = ""
    @State private var reason: String = ""

    private var amount: Int { Int(amountString) ?? 0 }

    var body: some View {
        let points = record.replay().points
        NavigationStack {
            Form {
                Section("Player") {
                    Picker("Player", selection: $seat) {
                        ForEach(Seat.allCases) { seat in
                            Text("\(record.seats[seat].name) (\(points[seat]) pts)")
                                .foregroundColor(MahjongTheme.primaryText)
                                .tag(seat)
                        }
                    }
                    .foregroundColor(MahjongTheme.primaryText)
                }
                .listRowBackground(MahjongTheme.tileBackground)

                Section("Adjustment") {
                    TextField("Amount (negative to deduct)", text: $amountString)
                        .foregroundColor(MahjongTheme.primaryText)
                        .keyboardType(.numbersAndPunctuation)
                    TextField("Reason (optional)", text: $reason)
                        .foregroundColor(MahjongTheme.primaryText)
                }
                .listRowBackground(MahjongTheme.tileBackground)

                if amount != 0 {
                    Section("Preview") {
                        HStack {
                            Text(record.seats[seat].name)
                                .foregroundColor(MahjongTheme.primaryText)
                            Spacer()
                            DeltaText(delta: amount)
                        }
                    }
                    .listRowBackground(MahjongTheme.tileBackground)
                }
            }
            .gameSheetStyle("Manual Adjust")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Apply") {
                        let note = reason.trimmingCharacters(in: .whitespacesAndNewlines)
                        onRecord(.adjustment(seat: seat, amount: amount, note: note))
                        dismiss()
                    }
                    .disabled(amount == 0)
                    .fontWeight(.semibold)
                }
            }
        }
    }
}
