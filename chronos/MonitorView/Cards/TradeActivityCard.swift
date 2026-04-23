import SwiftUI

// MARK: - Data Model

struct HeatmapCellMeta: Equatable {
    let row: Int
    let col: Int
    let date: String
    let day: String
    let trades: Int
    let duration: String
    let pnl: Double
    let fees: Double
}

// MARK: - Stat Cell

private struct StatCell: View {
    let label: String
    let value: String
    let tag: String

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            HStack(spacing: 4) {
                Text(label)
                    .font(.system(size: 9))
                    .foregroundColor(OptionChainTheme.textSecondary)

                Spacer()

                Text(tag)
                    .font(.system(size: 7, weight: .semibold))
                    .foregroundColor(Color.white.opacity(0.45))
                    .padding(.horizontal, 4)
                    .padding(.vertical, 2)
                    .background(
                        RoundedRectangle(cornerRadius: 3)
                            .fill(Color.white.opacity(0.08))
                    )
            }

            Text(value)
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(OptionChainTheme.textPrimary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 6)
                .fill(Color.white.opacity(0.05))
        )
    }
}

// MARK: - Card

struct TradeActivityCard: View {

    @State private var hoveredMeta: HeatmapCellMeta? = nil
    @State private var hoveredFrame: CGRect = .zero

    private static let heatmap: [[Double]] = {
        var grid = Array(repeating: Array(repeating: 0.0, count: 10), count: 3)
        let entries: [(Int, Int, Double)] = [
            (0, 1, 155),
            (1, 2, -125),
            (2, 0, 420),
            (0, 6, 210),
            (1, 8, -180),
            (2, 2, 295),
            (1, 9, 680),
        ]
        for (row, col, pnl) in entries {
            grid[row][col] = pnl
        }
        return grid
    }()

    private var maxAbs: Double {
        Self.heatmap.flatMap { $0 }.map { abs($0) }.max() ?? 1
    }

    private let stats: [(String, String, String)] = [
        ("Total Trades", "8",       "1W"),
        ("Win Rate",     "62.5%",   "1M"),
        ("Net P&L",      "+$1,115", "1M"),
        ("Active Days",  "14",      "1M"),
        ("Best Trade",   "+$680",   "1W"),
        ("Worst Trade",  "-$340",   "1W"),
    ]

    var body: some View {
        CardContainer(title: "Activity") {
            VStack(alignment: .leading, spacing: 12) {
                statsGrid
                heatmapView
            }
            .padding(16)
        }
        .coordinateSpace(name: "heatmapSpace")
    }

    private var statsGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 6) {
            ForEach(stats, id: \.0) { label, value, tag in
                StatCell(label: label, value: value, tag: tag)
            }
        }
    }

    // MARK: - Heatmap

    private var heatmapView: some View {
        let mabs = maxAbs

        return ZStack(alignment: .topLeading) {

            LazyVGrid(
                columns: Array(repeating: GridItem(.flexible(), spacing: 2), count: 10),
                spacing: 2
            ) {
                ForEach(0..<30, id: \.self) { i in
                    let row = i / 10
                    let col = i % 10

                    let meta = HeatmapCellMeta(
                        row: row,
                        col: col,
                        date: "2024-04-\(10 + i)",
                        day: "Mon",
                        trades: Int.random(in: 0...10),
                        duration: "\(Int.random(in: 1...5))h \(Int.random(in: 0...59))m",
                        pnl: Self.heatmap[row][col],
                        fees: Double.random(in: 5...20)
                    )

                    heatmapCell(pnl: meta.pnl, maxAbs: mabs)
                        .aspectRatio(1, contentMode: .fit)
                        .background(
                            GeometryReader { geo in
                                Color.clear
                                    .onHover { hovering in
                                        if hovering {
                                            hoveredMeta = meta
                                            hoveredFrame = geo.frame(in: .named("heatmapSpace"))
                                        }
                                    }
                            }
                        )
                }
            }

            if let meta = hoveredMeta {
                HeatmapPopup(meta: meta)
                    .position(
                        x: hoveredFrame.midX,
                        y: hoveredFrame.minY - 50
                    )
                    .zIndex(10)
                    .transition(.opacity)
            }
        }
        .frame(maxWidth: .infinity)
        .animation(.easeOut(duration: 0.15), value: hoveredMeta)
    }

    private func heatmapCell(pnl: Double, maxAbs: Double) -> some View {
        let color: Color

        if pnl == 0 {
            color = Color.white.opacity(0.07)
        } else if pnl > 0 {
            let intensity = min(abs(pnl) / maxAbs, 1.0)
            color = OptionChainTheme.highlightGreen.opacity(0.3 + intensity * 0.7)
        } else {
            let intensity = min(abs(pnl) / maxAbs, 1.0)
            color = Color(red: 0.76, green: 0.50, blue: 0.88)
                .opacity(0.3 + intensity * 0.7)
        }

        return RoundedRectangle(cornerRadius: 2)
            .fill(color)
    }
}

// MARK: - Popup

private struct HeatmapPopup: View {
    let meta: HeatmapCellMeta

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {

            Text(meta.date)
                .font(.system(size: 11, weight: .semibold))

            Text("\(meta.day) — \(meta.trades) trades")
                .font(.system(size: 10))
                .foregroundColor(.white.opacity(0.7))

            Divider().opacity(0.2)

            Text("Duration: \(meta.duration)")

            Text(
                meta.pnl == 0
                ? "No P&L"
                : String(format: "P&L: %@%.0f", meta.pnl > 0 ? "+" : "", meta.pnl)
            )
            .foregroundColor(
                meta.pnl > 0
                ? OptionChainTheme.highlightGreen
                : Color(red: 0.76, green: 0.50, blue: 0.88)
            )

            Text(String(format: "Fees: $%.0f", meta.fees))
        }
        .font(.system(size: 10))
        .foregroundColor(.white)
        .padding(10)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.black.opacity(0.95))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(Color.white.opacity(0.08))
        )
        .shadow(radius: 8)
    }
}
