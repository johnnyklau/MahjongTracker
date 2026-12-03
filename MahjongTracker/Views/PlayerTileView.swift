import SwiftUI

struct PlayerTileView: View {
    let seat: SeatAssignment
    let points: Int
    let seatWind: Wind
    let isDealer: Bool
    var onTap: (() -> Void)? = nil

    var body: some View {
        Button {
            onTap?()
        } label: {
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 4) {
                    Text(seatWind.character)
                        .font(.caption.bold())
                        .foregroundColor(isDealer ? MahjongTheme.dealerText : MahjongTheme.secondaryText)
                    Spacer()
                    if isDealer {
                        Text("Dealer")
                            .font(.caption2.bold())
                            .foregroundColor(MahjongTheme.dealerText)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(MahjongTheme.dealerBorderColor.opacity(0.25))
                            .clipShape(Capsule())
                    }
                }
                HStack(spacing: 4) {
                    if !seat.emoji.isEmpty {
                        Text(seat.emoji)
                            .font(.body)
                    }
                    Text(seat.name)
                        .font(.subheadline.weight(.medium))
                        .foregroundColor(MahjongTheme.primaryText)
                        .lineLimit(1)
                }
                Text("\(points)")
                    .font(.title3.monospacedDigit().bold())
                    .foregroundColor(points < 0 ? .red : MahjongTheme.primaryText)
            }
            .padding(MahjongTheme.Layout.tilePadding)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .background(isDealer ? MahjongTheme.dealerTileBackground : MahjongTheme.tileBackground)
            .clipShape(RoundedRectangle(cornerRadius: MahjongTheme.Radius.tile))
            .overlay(
                RoundedRectangle(cornerRadius: MahjongTheme.Radius.tile)
                    .stroke(
                        isDealer
                            ? MahjongTheme.dealerBorderColor.opacity(MahjongTheme.Opacity.dealerGlow)
                            : (seat.colorHex.isEmpty ? Color.white.opacity(MahjongTheme.Opacity.tileBorder) : Color(hex: seat.colorHex).opacity(MahjongTheme.Opacity.customBorder)),
                        lineWidth: MahjongTheme.Layout.tileBorderWidth
                    )
            )
        }
        .buttonStyle(.plain)
    }
}
