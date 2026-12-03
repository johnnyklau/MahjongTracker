import SwiftUI

/// A points change: green with a + when positive, red when negative, a dash when zero.
struct DeltaText: View {
    let delta: Int
    var font: Font = .headline.monospacedDigit()

    var body: some View {
        Text(delta == 0 ? "—" : delta.signed)
            .font(font)
            .foregroundColor(delta > 0 ? .green : delta < 0 ? .red : MahjongTheme.secondaryText)
    }
}

/// One row per player showing what a hand would pay them.
struct PaymentPreviewRows: View {
    let seats: PerSeat<SeatAssignment>
    let dealer: Seat
    let deltas: PerSeat<Int>

    var body: some View {
        ForEach(Seat.allCases) { seat in
            HStack {
                if !seats[seat].emoji.isEmpty { Text(seats[seat].emoji) }
                Text(seats[seat].name)
                    .foregroundColor(MahjongTheme.primaryText)
                Text(seat.wind(dealer: dealer).character)
                    .font(.caption)
                    .foregroundColor(MahjongTheme.secondaryText)
                Spacer()
                DeltaText(delta: deltas[seat])
            }
        }
    }
}

/// A row of buttons, one per player, for picking a seat.
struct PlayerSegmentedPicker: View {
    let seats: PerSeat<SeatAssignment>
    @Binding var selection: Seat
    var excluding: Seat? = nil

    var body: some View {
        HStack(spacing: 4) {
            ForEach(Seat.allCases.filter { $0 != excluding }) { seat in
                let player = seats[seat]
                let color = player.colorHex.isEmpty ? Color.blue : Color(hex: player.colorHex)
                let isSelected = selection == seat

                Button {
                    selection = seat
                } label: {
                    VStack(spacing: 1) {
                        if !player.emoji.isEmpty {
                            Text(player.emoji).font(.caption)
                        }
                        Text(player.name)
                            .font(.caption.weight(isSelected ? .semibold : .regular))
                            .lineLimit(1)
                    }
                    .foregroundColor(isSelected ? .white : color)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 6)
                    .background(isSelected ? color : color.opacity(MahjongTheme.Opacity.unselectedPlayer))
                    .clipShape(RoundedRectangle(cornerRadius: MahjongTheme.Radius.playerButton))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(3)
        .background(Color.white.opacity(0.15))
        .clipShape(RoundedRectangle(cornerRadius: MahjongTheme.Radius.pickerContainer))
    }
}

extension View {
    /// The dark styling shared by the game's form sheets.
    func gameSheetStyle(_ title: LocalizedStringKey) -> some View {
        self
            .scrollContentBackground(.hidden)
            .background(MahjongTheme.feltDark)
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(MahjongTheme.feltDark, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
    }
}
