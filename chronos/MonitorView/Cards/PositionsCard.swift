//
//  PositionsCard.swift
//  chronos
//

import SwiftUI

// MARK: - Model

private struct PositionData: Identifiable {
    let id = UUID()
    let pid:        String
    let strike:     String
    let type:       String   // CE / PE
    let side:       String   // LONG / SHORT
    let size:       String
    let entry:      String
    let lot:        String
    let margin:     String
    let marginAmt:  Double
    let premiumAmt: Double
    let pnl:        Double
    let marginPct:  Double   // 0–1
    let distLiq:    String
    let distBE:     String
    let delta:      String
    let gamma:      String
    let theta:      String
    let vega:       String
    let tvRatio:    String
}

// MARK: - Column percentages  (must sum to 100)

//3

private enum ColPct {
    static let pid:         Double = 8
    static let strike:      Double = 6
    static let type:        Double = 4
    static let side:        Double = 4
    static let size:        Double = 3
    static let entry:       Double = 4
    static let lot:         Double = 3
    static let margin:      Double = 6
    static let pnl:         Double = 4
    static let marginPct:   Double = 8 //50
    static let marginShare: Double = 6
    static let premShare:   Double = 6
    static let distLiq:     Double = 6
    static let distBE:      Double = 6
    static let delta:       Double = 4
    static let gamma:       Double = 4
    static let theta:       Double = 4
    static let vega:        Double = 4
    static let tvRatio:     Double = 4
    static let actions:     Double = 5
    // total: 100
}

private struct ColWidths {
    let pid, strike, type, side, size, entry, lot, margin, pnl: CGFloat
    let marginPct, marginShare, premShare, distLiq, distBE: CGFloat
    let delta, gamma, theta, vega, tvRatio, actions: CGFloat

    init(totalWidth: CGFloat) {
        let w = totalWidth / 100
        pid         = CGFloat(ColPct.pid)         * w
        strike      = CGFloat(ColPct.strike)      * w
        type        = CGFloat(ColPct.type)        * w
        side        = CGFloat(ColPct.side)        * w
        size        = CGFloat(ColPct.size)        * w
        entry       = CGFloat(ColPct.entry)       * w
        lot         = CGFloat(ColPct.lot)         * w
        margin      = CGFloat(ColPct.margin)      * w
        pnl         = CGFloat(ColPct.pnl)         * w
        marginPct   = CGFloat(ColPct.marginPct)   * w
        marginShare = CGFloat(ColPct.marginShare) * w
        premShare   = CGFloat(ColPct.premShare)   * w
        distLiq     = CGFloat(ColPct.distLiq)     * w
        distBE      = CGFloat(ColPct.distBE)      * w
        delta       = CGFloat(ColPct.delta)       * w
        gamma       = CGFloat(ColPct.gamma)       * w
        theta       = CGFloat(ColPct.theta)       * w
        vega        = CGFloat(ColPct.vega)        * w
        tvRatio     = CGFloat(ColPct.tvRatio)     * w
        actions     = CGFloat(ColPct.actions)     * w
    }
}

// MARK: - Card

struct PositionsCard: View {
    @State private var tableWidth: CGFloat = 1200

    // One color per chart — change individual lines below to restyle a specific graph
    private let chartColors: [Color] = [
        Color(red: 0.76, green: 0.50, blue: 0.88),  // position 1 chart color (PE – purple)
        Color(red: 0.76, green: 0.50, blue: 0.88),  // position 2 chart color (PE – purple)
        Color(red: 0.25, green: 0.55, blue: 1.00),  // position 3 chart color (CE – blue)
        Color(red: 0.25, green: 0.55, blue: 1.00),  // position 4 chart color (CE – blue)
    ]

    private let positions: [PositionData] = [
        PositionData(pid: "LP8120020APR26", strike: "81,200", type: "PE", side: "LONG",
                     size: "1", entry: "825",   lot: "75",
                     margin: "$8,400",  marginAmt: 8_400,  premiumAmt: 825   * 75,
                     pnl: -5,   marginPct: 0.081,
                     distLiq: "3,800", distBE: "4,625",
                     delta: "+0.08", gamma: "+0.02", theta: "-$12", vega: "+$45", tvRatio: "0.27"),
        PositionData(pid: "SP8320020APR26", strike: "83,200", type: "PE", side: "SHORT",
                     size: "1", entry: "1,240", lot: "75",
                     margin: "$12,600", marginAmt: 12_600, premiumAmt: 1_240 * 75,
                     pnl: +140, marginPct: 0.121,
                     distLiq: "1,800", distBE: "3,040",
                     delta: "-0.18", gamma: "-0.06", theta: "+$28", vega: "-$85", tvRatio: "0.33"),
        PositionData(pid: "SC8720020APR26", strike: "87,200", type: "CE", side: "SHORT",
                     size: "1", entry: "1,180", lot: "75",
                     margin: "$11,200", marginAmt: 11_200, premiumAmt: 1_180 * 75,
                     pnl: +200, marginPct: 0.108,
                     distLiq: "2,200", distBE: "3,380",
                     delta: "-0.16", gamma: "-0.05", theta: "+$27", vega: "-$78", tvRatio: "0.35"),
        PositionData(pid: "LC8920020APR26", strike: "89,200", type: "CE", side: "LONG",
                     size: "1", entry: "620",   lot: "75",
                     margin: "$7,800",  marginAmt: 7_800,  premiumAmt: 620   * 75,
                     pnl: -40,  marginPct: 0.075,
                     distLiq: "4,200", distBE: "4,820",
                     delta: "+0.06", gamma: "+0.01", theta: "-$8",  vega: "+$38", tvRatio: "0.21"),
    ]

    private var totalMarginAmt:  Double { positions.map(\.marginAmt).reduce(0, +) }
    private var totalPremiumAmt: Double { positions.map(\.premiumAmt).reduce(0, +) }

    var body: some View {
        let cols = ColWidths(totalWidth: tableWidth)
        CardContainer(title: "Positions") {
            VStack(spacing: 0) {
                // Row 1: positions table
                VStack(spacing: 0) {
                    GeometryReader { geo in
                        Color.clear
                            .onAppear { tableWidth = geo.size.width }
                            .onChange(of: geo.size.width) { _, w in tableWidth = w }
                    }
                    .frame(maxWidth: .infinity, maxHeight: 0)

                    PositionsHeader(cols: cols)
                    headerDivider
                    ForEach(positions) { pos in
                        PositionRow(
                            data: pos,
                            totalMarginAmt: totalMarginAmt,
                            totalPremiumAmt: totalPremiumAmt,
                            cols: cols
                        )
                        rowDivider
                    }
                    PositionsTotalRow(positions: positions, cols: cols)
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 8)

                // Divider between table row and payoff row
                Rectangle().fill(Color.white.opacity(0.12)).frame(height: 1)

                // Row 2: individual payoff-at-expiry graphs, each occupying 1q (1/4 of master container)
                HStack(spacing: 0) {
                    ForEach(Array(positions.enumerated()), id: \.element.id) { index, pos in
                        PayoffGraphCell(position: pos, color: chartColors[index % chartColors.count])
                            .frame(maxWidth: .infinity)
                    }
                }
                .frame(height: 225)
            }
        }
    }

    private var headerDivider: some View {
        Rectangle().fill(Color.white.opacity(0.12)).frame(height: 1)
    }
    private var rowDivider: some View {
        Rectangle().fill(Color.white.opacity(0.05)).frame(height: 1)
    }
}

// MARK: - Header

private struct PositionsHeader: View {
    let cols: ColWidths

    var body: some View {
        HStack(spacing: 0) {
            hdr("PID",       cols.pid,         .leading)
            hdr("Strike",    cols.strike,      .center)
            hdr("Type",      cols.type,        .center)
            hdr("Side",      cols.side,        .center)
            hdr("Size",      cols.size,        .center)
            hdr("Entry",     cols.entry,       .center)
            hdr("Lot",       cols.lot,         .center)
            hdr("Margin",    cols.margin,      .center)
            hdr("P&L",       cols.pnl,         .center)
            hdr("Margin %",  cols.marginPct,   .center)
            hdr("Mgn Share", cols.marginShare, .center)
            hdr("Prm Share", cols.premShare,   .center)
            hdr("Dist Liq",  cols.distLiq,     .center)
            hdr("Dist BE",   cols.distBE,      .center)
            hdr("Delta",         cols.delta,       .trailing)
            hdr("Gamma",         cols.gamma,       .trailing)
            hdr("Theta",         cols.theta,        .trailing)
            hdr("Vega",         cols.vega,        .trailing)
            hdr("Θ/ν Ratio",       cols.tvRatio,     .trailing)
            hdr("",          cols.actions,     .center, divider: false)
        }
        .padding(.vertical, 7)
    }

    private func hdr(_ text: String, _ w: CGFloat, _ align: Alignment, divider: Bool = true) -> some View {
        Text(text)
            .font(.system(size: 10, weight: .semibold))
            .foregroundColor(OptionChainTheme.textSecondary)
            .tracking(0.3)
            .frame(width: w, alignment: align)
            .colDivider(divider)
    }
}

// MARK: - Position Row

private struct PositionRow: View {
    let data:            PositionData
    let totalMarginAmt:  Double
    let totalPremiumAmt: Double
    let cols:            ColWidths

    private var marginShare: Double { totalMarginAmt  > 0 ? data.marginAmt  / totalMarginAmt  : 0 }
    private var premShare:   Double { totalPremiumAmt > 0 ? data.premiumAmt / totalPremiumAmt : 0 }

    var body: some View {
        HStack(spacing: 0) {
            Text(data.pid)
                .col(cols.pid, .leading)
                .foregroundColor(OptionChainTheme.textSecondary)

            Text(data.strike).col(cols.strike, .center)

            Text(data.type)
                .col(cols.type, .center)
                .foregroundColor(data.type == "CE" ? Color(red: 0.25, green: 0.55, blue: 1.0)
                                                   : Color(red: 1.0,  green: 0.75, blue: 0.30))

            Text(data.side)
                .col(cols.side, .center)
                .foregroundColor(data.side == "LONG" ? OptionChainTheme.highlightGreen
                                                      : OptionChainTheme.highlightRed)

            Text(data.size).col(cols.size, .center)
            Text(data.entry).col(cols.entry, .center)
            Text(data.lot).col(cols.lot, .center)
            Text(data.margin).col(cols.margin, .center)

            Text(data.pnl >= 0 ? "+$\(Int(data.pnl))" : "-$\(Int(abs(data.pnl)))")
                .col(cols.pnl, .center)
                .foregroundColor(data.pnl >= 0 ? OptionChainTheme.highlightGreen
                                               : Color(red: 0.76, green: 0.50, blue: 0.88))

            marginPctCell(pct: data.marginPct, maxPct: 0.15)

            Text(String(format: "%.1f%%", marginShare * 100))
                .col(cols.marginShare, .center)

            Text(String(format: "%.1f%%", premShare * 100))
                .col(cols.premShare, .center)

            Text(data.distLiq)
                .col(cols.distLiq, .center)
                .foregroundColor(Color(red: 0.76, green: 0.50, blue: 0.88))

            Text(data.distBE)
                .col(cols.distBE, .center)
                .foregroundColor(Color(red: 0.25, green: 0.55, blue: 1.0))

            greekCell(data.delta,   cols.delta)
            greekCell(data.gamma,   cols.gamma)
            greekCell(data.theta,   cols.theta)
            greekCell(data.vega,    cols.vega)
            greekCell(data.tvRatio, cols.tvRatio)

            HStack(spacing: 8) {
                actionBtn("chart.xyaxis.line")
                actionBtn("list.bullet.rectangle")
            }
            .frame(width: cols.actions, alignment: .trailing)
        }
        .padding(.vertical, 2)
    }

    private func marginPctCell(pct: Double, maxPct: Double) -> some View {
        let fill = min(pct / maxPct, 1.0)
        return HStack(spacing: 5) {
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 1.5).fill(Color.white.opacity(0.07))
                RoundedRectangle(cornerRadius: 1.5)
                    .fill(LinearGradient(
                        colors: [OptionChainTheme.highlightGreen.opacity(0.5),
                                 OptionChainTheme.highlightGreen],
                        startPoint: .leading, endPoint: .trailing))
                    .frame(width: 40 * fill)
            }
            .frame(width: 40, height: 3)
            Text(String(format: "%.1f%%", pct * 100))
                .font(.system(size: 11, weight: .medium))
                .foregroundColor(Color(red: 0.25, green: 0.55, blue: 1.0))
                .frame(width: 40, alignment: .trailing)
        }
        .frame(width: cols.marginPct, alignment: .center)
        .padding(.vertical, 6)
        .colDivider()
    }

    private func greekCell(_ val: String, _ w: CGFloat) -> some View {
        Text(val)
            .col(w, .trailing)
            .foregroundColor(
                val.hasPrefix("+") ? OptionChainTheme.highlightGreen
              : val.hasPrefix("-") ? Color(red: 0.76, green: 0.50, blue: 0.88)
              : OptionChainTheme.textPrimary
            )
    }

    private func actionBtn(_ icon: String) -> some View {
        Image(systemName: icon)
            .font(.system(size: 10))
            .foregroundColor(OptionChainTheme.textSecondary)
            .frame(width: 18, height: 18)
    }
}

// MARK: - Total Row

private struct PositionsTotalRow: View {
    let positions: [PositionData]
    let cols:      ColWidths

    private var totalPnl:       Double { positions.map(\.pnl).reduce(0, +) }
    private var totalMarginPct: Double { positions.map(\.marginPct).reduce(0, +) }

    var body: some View {
        HStack(spacing: 0) {
            Text("Total")
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(OptionChainTheme.textSecondary)
                .frame(width: cols.pid, alignment: .leading)
                .colDivider()

            Color.clear.frame(width: cols.strike).colDivider()
            Color.clear.frame(width: cols.type).colDivider()
            Color.clear.frame(width: cols.side).colDivider()
            Color.clear.frame(width: cols.size).colDivider()
            Color.clear.frame(width: cols.entry).colDivider()
            Color.clear.frame(width: cols.lot).colDivider()
            Color.clear.frame(width: cols.margin).colDivider()

            let pnl = totalPnl
            Text(pnl >= 0 ? "+$\(Int(pnl))" : "-$\(Int(abs(pnl)))")
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(pnl >= 0 ? OptionChainTheme.highlightGreen
                                           : Color(red: 0.76, green: 0.50, blue: 0.88))
                .frame(width: cols.pnl, alignment: .center)
                .colDivider()

            totalMarginPctCell

            Text("100.0%")
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(OptionChainTheme.textPrimary)
                .frame(width: cols.marginShare, alignment: .center)
                .padding(.vertical, 6)
                .colDivider()

            Text("100.0%")
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(OptionChainTheme.textPrimary)
                .frame(width: cols.premShare, alignment: .center)
                .padding(.vertical, 6)
                .colDivider()

            Text("5,999").col(cols.distLiq, .center).foregroundColor(OptionChainTheme.textSecondary)
            Text("1,234").col(cols.distBE,  .center).foregroundColor(OptionChainTheme.textSecondary)

            Text("-0.20").col(cols.delta, .trailing)
                .foregroundColor(Color(red: 0.76, green: 0.50, blue: 0.88))
            Text("-0.08").col(cols.gamma, .trailing)
                .foregroundColor(Color(red: 0.76, green: 0.50, blue: 0.88))
            Text("+$35").col(cols.theta, .trailing)
                .foregroundColor(OptionChainTheme.highlightGreen)
            Text("-$80").col(cols.vega, .trailing)
                .foregroundColor(Color(red: 0.76, green: 0.50, blue: 0.88))
            Text("0.44").col(cols.tvRatio, .trailing)
                .foregroundColor(OptionChainTheme.textPrimary)

            Color.clear.frame(width: cols.actions)
        }
        .padding(.top, 6)
        .overlay(alignment: .top) {
            Rectangle().fill(Color.white.opacity(0.12)).frame(height: 1)
        }
    }

    private var totalMarginPctCell: some View {
        let fill = min(totalMarginPct / 0.50, 1.0)
        return HStack(spacing: 5) {
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 1.5).fill(Color.white.opacity(0.07))
                RoundedRectangle(cornerRadius: 1.5)
                    .fill(LinearGradient(
                        colors: [OptionChainTheme.highlightGreen.opacity(0.5),
                                 OptionChainTheme.highlightGreen],
                        startPoint: .leading, endPoint: .trailing))
                    .frame(width: 40 * fill)
            }
            .frame(width: 40, height: 3)
            Text(String(format: "%.1f%%", totalMarginPct * 100))
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(Color(red: 0.25, green: 0.55, blue: 1.0))
                .frame(width: 40, alignment: .trailing)
        }
        .frame(width: cols.marginPct, alignment: .center)
        .padding(.vertical, 6)
        .colDivider()
    }
}

// MARK: - Payoff Graph Cell

private struct PayoffGraphCell: View {
    let position: PositionData
    let color: Color  // assigned per position in PositionsCard.chartColors

    @State private var isHovered: Bool     = false
    @State private var hoverX:    CGFloat? = nil

    private static let mockSpot: Double = 85_200  // current underlying price (mock)
    private static let xPad:     Double = 10_000  // chart window: strike ± this value
    private static let steps:    Int    = 300

    private var strikeVal:  Double { parseNum(position.strike) }
    private var entryVal:   Double { parseNum(position.entry) }
    private var lotVal:     Double { parseNum(position.lot) }
    private var sizeVal:    Double { Double(position.size) ?? 1 }
    private var xMin:       Double { strikeVal - Self.xPad }
    private var xMax:       Double { strikeVal + Self.xPad }

    // break-even: strike ± entry depending on call/put
    private var breakEven: Double {
        position.type == "CE" ? strikeVal + entryVal : strikeVal - entryVal
    }

    // liquidation: spot moves distLiq in the dangerous direction
    private var liquidation: Double {
        let dist = parseNum(position.distLiq)
        return position.type == "CE" ? Self.mockSpot + dist : Self.mockSpot - dist
    }

    private func parseNum(_ s: String) -> Double {
        Double(s.replacingOccurrences(of: ",", with: "").replacingOccurrences(of: "$", with: "")) ?? 0
    }

    private func payoff(at spot: Double) -> Double {
        let k = strikeVal; let e = entryVal; let l = lotVal; let s = sizeVal
        switch (position.type, position.side) {
        case ("CE", "LONG"):  return (max(spot - k, 0) - e) * l * s
        case ("CE", "SHORT"): return (e - max(spot - k, 0)) * l * s
        case ("PE", "LONG"):  return (max(k - spot, 0) - e) * l * s
        case ("PE", "SHORT"): return (e - max(k - spot, 0)) * l * s
        default: return 0
        }
    }

    var body: some View {
        let spots   = (0...Self.steps).map { xMin + Double($0) * (xMax - xMin) / Double(Self.steps) }
        let payoffs = spots.map { payoff(at: $0) }
        let rawMin  = payoffs.min() ?? 0
        let rawMax  = payoffs.max() ?? 0
        let yRange  = rawMax - rawMin
        let yPad    = max(yRange * 0.18, 1_000)
        let yMin    = rawMin - yPad
        let yMax    = rawMax + yPad

        // Grey when not hovered → full color when hovered
        let curveColor:  Color = isHovered ? color                                       : Color.white.opacity(0.22)
        let fillColor:   Color = isHovered ? color.opacity(0.09)                         : Color.white.opacity(0.03)
        let zeroColor:   Color = Color.white.opacity(isHovered ? 0.18 : 0.08)
        let strikeColor: Color = Color.white.opacity(isHovered ? 0.10 : 0.05)
        let spotColor:   Color = Color.white.opacity(isHovered ? 0.40 : 0.10)
        let beColor:     Color = isHovered ? Color.white.opacity(0.60)                   : Color.white.opacity(0.12)
        let liqColor:    Color = isHovered ? Color(red: 0.76, green: 0.50, blue: 0.88)  : Color.white.opacity(0.12)
        let pnlPosColor: Color = isHovered ? OptionChainTheme.highlightGreen             : Color.white.opacity(0.28)
        let pnlNegColor: Color = isHovered ? Color(red: 0.76, green: 0.50, blue: 0.88)  : Color.white.opacity(0.28)
        let titleColor:  Color = isHovered ? OptionChainTheme.textSecondary              : Color.white.opacity(0.22)
        let accentColor: Color = isHovered ? color.opacity(0.9)                          : Color.white.opacity(0.22)
        let axisColor:   Color = Color.white.opacity(isHovered ? 0.55 : 0.20)

        VStack(spacing: 0) {
            // Title
            HStack(alignment: .firstTextBaseline, spacing: 0) {
                Text(position.pid)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(titleColor)
                    .tracking(0.3)
                Spacer()
                Text("\(position.strike)  \(position.type) · \(position.side)")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(accentColor)
            }
            .padding(.horizontal, 12)
            .padding(.top, 10)
            .padding(.bottom, 5)

            // Graph
            GeometryReader { geo in
                let gw    = geo.size.width
                let gh    = geo.size.height
                let iL: CGFloat = 6
                let iR: CGFloat = 6
                let plotW = gw - iL - iR

                let xCoords  = spots.map { iL + CGFloat(($0 - xMin) / (xMax - xMin)) * plotW }
                let yCoords  = payoffs.map { CGFloat(1.0 - ($0 - yMin) / (yMax - yMin)) * gh }
                let zeroY    = CGFloat(1.0 - (0 - yMin) / (yMax - yMin)) * gh
                let strikeX  = iL + CGFloat((strikeVal    - xMin) / (xMax - xMin)) * plotW
                let spotX    = iL + CGFloat((Self.mockSpot - xMin) / (xMax - xMin)) * plotW
                let beX      = iL + CGFloat((breakEven    - xMin) / (xMax - xMin)) * plotW
                let liqX     = iL + CGFloat((liquidation  - xMin) / (xMax - xMin)) * plotW
                let pts      = zip(xCoords, yCoords).map { CGPoint(x: $0, y: $1) }

                // Interactive hover: map raw x → spot price & payoff
                let hRawX: CGFloat? = hoverX.map { min(max($0, iL), gw - iR) }
                let hSpot: Double?  = hRawX.map { hx in
                    xMin + min(max(Double(hx - iL) / Double(plotW), 0), 1) * (xMax - xMin)
                }
                let hPnl:  Double?  = hSpot.map { payoff(at: $0) }
                let hY:    CGFloat? = hPnl.map  { CGFloat(1.0 - ($0 - yMin) / (yMax - yMin)) * gh }

                ZStack(alignment: .topLeading) {
                    // Area fill under curve from zero baseline
                    Path { p in
                        guard let first = pts.first, let last = pts.last else { return }
                        p.move(to: CGPoint(x: first.x, y: zeroY))
                        p.addLine(to: first)
                        pts.dropFirst().forEach { p.addLine(to: $0) }
                        p.addLine(to: CGPoint(x: last.x, y: zeroY))
                        p.closeSubpath()
                    }
                    .fill(fillColor)

                    // Zero line
                    if zeroY > 0 && zeroY < gh {
                        Path { p in
                            p.move(to: CGPoint(x: iL, y: zeroY))
                            p.addLine(to: CGPoint(x: gw - iR, y: zeroY))
                        }
                        .stroke(zeroColor, lineWidth: 0.5)
                    }

                    // Strike vertical guide
                    Path { p in
                        p.move(to: CGPoint(x: strikeX, y: 0))
                        p.addLine(to: CGPoint(x: strikeX, y: gh))
                    }
                    .stroke(strikeColor, style: StrokeStyle(lineWidth: 0.5, dash: [2, 4]))

                    // Current spot vertical guide
                    if spotX >= iL && spotX <= gw - iR {
                        Path { p in
                            p.move(to: CGPoint(x: spotX, y: 0))
                            p.addLine(to: CGPoint(x: spotX, y: gh))
                        }
                        .stroke(spotColor, style: StrokeStyle(lineWidth: 0.75, dash: [3, 3]))
                    }

                    // Break-even marker
                    if beX >= iL && beX <= gw - iR {
                        Path { p in
                            p.move(to: CGPoint(x: beX, y: 0))
                            p.addLine(to: CGPoint(x: beX, y: gh))
                        }
                        .stroke(beColor, style: StrokeStyle(lineWidth: 0.75, dash: [3, 2]))
                        Text("BE")
                            .font(.system(size: 8, weight: .semibold))
                            .foregroundColor(beColor)
                            .position(x: beX, y: gh - 8)
                    }

                    // Liquidation marker
                    if liqX >= iL && liqX <= gw - iR {
                        Path { p in
                            p.move(to: CGPoint(x: liqX, y: 0))
                            p.addLine(to: CGPoint(x: liqX, y: gh))
                        }
                        .stroke(liqColor, style: StrokeStyle(lineWidth: 0.75, dash: [2, 2]))
                        Text("LIQ")
                            .font(.system(size: 8, weight: .semibold))
                            .foregroundColor(liqColor)
                            .position(x: liqX, y: 8)
                    }

                    // Payoff curve
                    Path { p in
                        guard let first = pts.first else { return }
                        p.move(to: first)
                        pts.dropFirst().forEach { p.addLine(to: $0) }
                    }
                    .stroke(curveColor, lineWidth: 1.5)

                    // Max profit label (top-right)
                    Text(pnlLabel(rawMax))
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(rawMax >= 0 ? pnlPosColor : pnlNegColor)
                        .position(x: gw - iR - 22, y: 9)

                    // Max loss label (bottom-right)
                    Text(pnlLabel(rawMin))
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(rawMin >= 0 ? pnlPosColor : pnlNegColor)
                        .position(x: gw - iR - 22, y: gh - 9)

                    // Interactive crosshair
                    if let hx = hRawX, let hy = hY, let pnl = hPnl, let spot = hSpot {
                        // Vertical line
                        Path { p in
                            p.move(to: CGPoint(x: hx, y: 0))
                            p.addLine(to: CGPoint(x: hx, y: gh))
                        }
                        .stroke(Color.white.opacity(0.50), lineWidth: 0.75)

                        // Dot on curve
                        Circle()
                            .fill(curveColor)
                            .frame(width: 5, height: 5)
                            .position(x: hx, y: hy)

                        // Tooltip: spot + P&L, flips side at midpoint
                        let flipRight = hx < gw / 2
                        VStack(alignment: flipRight ? .leading : .trailing, spacing: 2) {
                            Text(formatSpot(spot))
                                .font(.system(size: 9))
                                .foregroundColor(Color.white.opacity(0.50))
                            Text(pnlLabel(pnl))
                                .font(.system(size: 9, weight: .semibold))
                                .foregroundColor(pnl >= 0 ? pnlPosColor : pnlNegColor)
                        }
                        .padding(.horizontal, 6)
                        .padding(.vertical, 4)
                        .background(Color.black.opacity(0.70))
                        .cornerRadius(4)
                        .position(
                            x: flipRight ? hx + 44 : hx - 44,
                            y: min(max(hy, 24), gh - 24)
                        )
                    }

                    // Hit area for precise cursor tracking (must be last / on top)
                    Color.clear
                        .contentShape(Rectangle())
                        .onContinuousHover { phase in
                            switch phase {
                            case .active(let loc): hoverX = loc.x
                            case .ended:           hoverX = nil
                            }
                        }
                }
            }
            .padding(.horizontal, 8)

            // X-axis labels: min price · strike · max price
            HStack {
                Text(kLabel(xMin))
                Spacer()
                Text(position.strike)
                Spacer()
                Text(kLabel(xMax))
            }
            .font(.system(size: 11))
            .foregroundColor(axisColor)
            .padding(.horizontal, 14)
            .padding(.top, 3)
            .padding(.bottom, 10)
        }
        .onHover { hovering in
            withAnimation(.easeInOut(duration: 0.15)) {
                isHovered = hovering
                if !hovering { hoverX = nil }
            }
        }
        .overlay(alignment: .trailing) {
            Rectangle().fill(Color.white.opacity(0.07)).frame(width: 1)
        }
    }

    private func pnlLabel(_ val: Double) -> String {
        let a = Swift.abs(val)
        let sign = val >= 0 ? "+" : "-"
        return a >= 1_000 ? "\(sign)$\(Int(a / 1_000))K" : "\(sign)$\(Int(a))"
    }

    private func kLabel(_ val: Double) -> String {
        String(format: "%.0fK", val / 1_000)
    }

    private func formatSpot(_ val: Double) -> String {
        let n = Int(val)
        guard n >= 1_000 else { return "\(n)" }
        return "\(n / 1_000),\(String(format: "%03d", n % 1_000))"
    }
}

// MARK: - Text helper

private extension Text {
    func col(_ width: CGFloat, _ align: Alignment) -> some View {
        self
            .font(.system(size: 11, weight: .medium))
            .foregroundColor(OptionChainTheme.textPrimary)
            .frame(width: width, alignment: align)
            .padding(.vertical, 6)
            .colDivider()
    }
}

private extension View {
    /// Draws a 1 pt trailing border that acts as a column divider.
    /// Uses an overlay so it never adds to the view's layout width.
    @ViewBuilder
    func colDivider(_ visible: Bool = true) -> some View {
        if visible {
            overlay(alignment: .trailing) {
                Rectangle()
                    .fill(Color.white.opacity(0.07))
                    .frame(width: 1)
            }
        } else {
            self
        }
    }
}
