import SwiftUI

// MARK: - Center Box

struct CenterBoxView: View {
    let round: Round
    let canUndo: Bool
    var onHandReference: () -> Void
    var onHistory: () -> Void
    var onManualAdjust: () -> Void
    var onFalseWin: () -> Void
    var onDrawOut: () -> Void
    var onUndo: () -> Void
    var onEndGame: () -> Void
    var onHelp: () -> Void

    var body: some View {
        VStack(spacing: 10) {
            VStack(spacing: 3) {
                Text(round.wind.character)
                    .font(MahjongTheme.Font.windCharacter)
                    .foregroundColor(MahjongTheme.primaryText)
                Text(round.title)
                    .font(.caption)
                    .foregroundColor(MahjongTheme.secondaryText)
                if round.honba > 0 {
                    Text("本 \(round.honba)")
                        .font(.caption.bold())
                        .foregroundColor(.orange)
                }
            }

            Rectangle()
                .fill(Color.white.opacity(0.12))
                .frame(height: 1)

            Button(action: onHandReference) {
                Label("Hand Reference", systemImage: "book.fill")
                    .font(.subheadline.weight(.semibold))
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .tint(MahjongTheme.tableFelt)

            Menu {
                Button("End Game", role: .destructive, action: onEndGame)
                Divider()
                Button(action: onUndo) {
                    Label("Undo Last Hand", systemImage: "arrow.uturn.backward")
                }
                .disabled(!canUndo)
                Button(action: onHistory) {
                    Label("Score History", systemImage: "clock")
                }
                Button(action: onManualAdjust) {
                    Label("Manual Adjust", systemImage: "plusminus.circle")
                }
                Button(action: onFalseWin) {
                    Label("False Win", systemImage: "xmark.circle")
                }
                Button(action: onDrawOut) {
                    Label("Draw Out", systemImage: "arrow.trianglehead.clockwise")
                }
            } label: {
                Label("More", systemImage: "ellipsis.circle")
                    .font(.subheadline)
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
            .tint(.white)
        }
        .padding(12)
        .background(MahjongTheme.centerCardBackground)
        .clipShape(RoundedRectangle(cornerRadius: MahjongTheme.Radius.centerBox))
        .overlay(alignment: .topTrailing) {
            Button(action: onHelp) {
                Image(systemName: "questionmark.circle")
                    .font(.caption)
                    .foregroundColor(MahjongTheme.secondaryText)
            }
            .buttonStyle(.plain)
            .padding(8)
        }
        .overlay(
            RoundedRectangle(cornerRadius: MahjongTheme.Radius.centerBox)
                .stroke(Color.white.opacity(MahjongTheme.Opacity.overlayStroke), lineWidth: 1)
        )
    }
}

// MARK: - Help Tooltip

struct HelpTooltip: View {
    var onDismiss: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            Text("Press on the winner's player card to enter their points and progress to the next round!")
                .font(.footnote)
                .multilineTextAlignment(.center)
                .foregroundColor(.primary)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 10))
                .shadow(color: .black.opacity(0.25), radius: 6, y: 3)

            TooltipCaret()
                .fill(.regularMaterial)
                .frame(width: 14, height: 7)
        }
        .onTapGesture { onDismiss() }
    }
}

nonisolated private struct TooltipCaret: Shape {
    func path(in rect: CGRect) -> Path {
        Path { p in
            p.move(to: CGPoint(x: rect.minX, y: rect.minY))
            p.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
            p.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
            p.closeSubpath()
        }
    }
}

// MARK: - Splash Label

/// Large white text with a black outline, drawn over the board.
struct SplashLabel: View {
    let text: String
    private let strokeWidth: CGFloat = 3

    private var strokeOffsets: [(CGFloat, CGFloat)] {
        let w = strokeWidth
        return [(-w, -w), (0, -w), (w, -w), (-w, 0), (w, 0), (-w, w), (0, w), (w, w)]
    }

    var body: some View {
        ZStack {
            ForEach(strokeOffsets.indices, id: \.self) { i in
                let (x, y) = strokeOffsets[i]
                label.foregroundColor(.black).offset(x: x, y: y)
            }
            label.foregroundColor(.white)
        }
    }

    private var label: some View {
        Text(text)
            .font(MahjongTheme.Font.splashHero)
            .multilineTextAlignment(.center)
    }
}
