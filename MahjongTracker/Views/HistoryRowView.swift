import SwiftUI

struct HistoryRowView: View {
    let entry: ReplayedHand
    let seats: PerSeat<SeatAssignment>

    @State private var expanded = false

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Button {
                withAnimation(.easeInOut(duration: 0.2)) { expanded.toggle() }
            } label: {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(entry.summary(names: seats.map(\.name)))
                            .font(.subheadline)
                            .foregroundColor(MahjongTheme.primaryText)
                            .multilineTextAlignment(.leading)
                        Text("\(roundText) · \(entry.recorded.recordedAt, style: .time)")
                            .font(.caption)
                            .foregroundColor(MahjongTheme.secondaryText)
                    }
                    Spacer()
                    Image(systemName: expanded ? "chevron.up" : "chevron.down")
                        .font(.caption)
                        .foregroundColor(MahjongTheme.secondaryText)
                        .padding(.top, 3)
                }
            }
            .buttonStyle(.plain)

            if expanded {
                Divider()
                    .overlay(Color.white.opacity(0.15))
                ForEach(Seat.allCases) { seat in
                    HStack {
                        Text(seats[seat].name)
                            .font(.caption)
                            .foregroundColor(MahjongTheme.primaryText)
                        Spacer()
                        DeltaText(delta: entry.deltas[seat], font: .caption.monospacedDigit())
                    }
                }
            }
        }
        .padding(.vertical, 2)
    }

    private var roundText: String {
        entry.round.honba > 0 ? "\(entry.round.label) · \(entry.round.honba)本" : entry.round.label
    }
}
