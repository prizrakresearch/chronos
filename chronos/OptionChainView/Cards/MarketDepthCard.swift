//
//  MarketDepthCard.swift
//  chronos
//
//  Order-book depth (bid/ask) chart for the Option Chain view.
//  Draws cumulative bid & ask volume as a V-shaped staircase,
//  with spread indicator, crosshair hover interaction, and key stats.
//

import SwiftUI

// MARK: - Models

private struct DepthLevel {
    let price:  Double
    let cumVol: Double   // cumulative volume in BTC
}

private struct DepthData {
    let symbol:  String
    let bestBid: Double
    let bestAsk: Double
    /// Price-ascending (xMin first → bestBid last), cumVol descending.
    let bids:    [DepthLevel]
    /// Price-ascending (bestAsk first → xMax last), cumVol ascending.
    let asks:    [DepthLevel]

    var midPrice:    Double { (bestBid + bestAsk) / 2 }
    var spread:      Double { bestAsk - bestBid }
    var spreadPct:   Double { midPrice > 0 ? spread / midPrice * 100 : 0 }
    var totalBidVol: Double { bids.first?.cumVol ?? 0 }   // far side = highest cumVol
    var totalAskVol: Double { asks.last?.cumVol  ?? 0 }
    var bidAskRatio: Double { totalAskVol > 0 ? totalBidVol / totalAskVol : 1 }
    var xMin:        Double { bids.first?.price ?? bestBid - 2_500 }
    var xMax:        Double { asks.last?.price  ?? bestAsk + 2_500 }
    var maxVol:      Double { max(totalBidVol, totalAskVol) * 1.12 }
}

// MARK: - Static Mock Data

private let mockDepth = DepthData(
    symbol:  "BTC",
    bestBid: 85_340,
    bestAsk: 85_360,
    bids: [
        DepthLevel(price: 83_000, cumVol: 29.84),
        DepthLevel(price: 83_500, cumVol: 26.42),
        DepthLevel(price: 83_800, cumVol: 24.18),
        DepthLevel(price: 84_000, cumVol: 21.74),  // wall at 84K
        DepthLevel(price: 84_300, cumVol: 18.52),
        DepthLevel(price: 84_500, cumVol: 16.88),
        DepthLevel(price: 84_600, cumVol: 15.44),
        DepthLevel(price: 84_700, cumVol: 13.92),
        DepthLevel(price: 84_800, cumVol: 11.64),
        DepthLevel(price: 84_900, cumVol: 10.22),
        DepthLevel(price: 85_000, cumVol:  9.48),  // wall at 85K
        DepthLevel(price: 85_100, cumVol:  5.82),
        DepthLevel(price: 85_200, cumVol:  4.22),
        DepthLevel(price: 85_300, cumVol:  2.84),
        DepthLevel(price: 85_340, cumVol:  0.52),  // best bid
    ],
    asks: [
        DepthLevel(price: 85_360, cumVol:  0.38),  // best ask
        DepthLevel(price: 85_400, cumVol:  1.62),
        DepthLevel(price: 85_500, cumVol:  3.24),
        DepthLevel(price: 85_700, cumVol:  5.82),
        DepthLevel(price: 86_000, cumVol: 10.24),  // wall at 86K
        DepthLevel(price: 86_200, cumVol: 12.84),
        DepthLevel(price: 86_500, cumVol: 15.62),
        DepthLevel(price: 86_800, cumVol: 18.24),
        DepthLevel(price: 87_000, cumVol: 21.88),  // wall at 87K
        DepthLevel(price: 87_300, cumVol: 24.42),
        DepthLevel(price: 87_500, cumVol: 26.84),
        DepthLevel(price: 87_800, cumVol: 29.42),  // far right
    ]
)

// MARK: - Card

struct MarketDepthCard: View {
    @State private var isHovered: Bool     = false
    @State private var hoverX:    CGFloat? = nil

    private let data   = mockDepth
    private let green  = OptionChainTheme.highlightGreen
    private let purple = Color(red: 0.76, green: 0.50, blue: 0.88)

    var body: some View {
        CardContainer(title: "Market Depth") {
            VStack(alignment: .leading, spacing: 0) {

                // ── Hero ───────────────────────────────────────────────
                HStack(alignment: .top, spacing: 0) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(priceStr(data.midPrice))
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(OptionChainTheme.textPrimary)
                        Text("\(data.symbol)/USDT  ·  Mid Price")
                            .font(.system(size: 11, weight: .regular))
                            .foregroundColor(OptionChainTheme.textSecondary)
                    }
                    Spacer()
                    VStack(alignment: .trailing, spacing: 4) {
                        Text("Sprd  $\(String(format: "%.0f", data.spread))")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundColor(OptionChainTheme.textSecondary)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.white.opacity(0.07))
                            .clipShape(RoundedRectangle(cornerRadius: 4))
                        Text(String(format: "%.4f%%", data.spreadPct))
                            .font(.system(size: 10, weight: .regular))
                            .foregroundColor(OptionChainTheme.textSecondary)
                    }
                }
                .padding(.bottom, 10)

                // ── Depth Chart ────────────────────────────────────────
                GeometryReader { geo in
                    depthChartZStack(
                        gw:      geo.size.width,
                        gh:      geo.size.height,
                        hoverX:  hoverX,
                        hovered: isHovered
                    )
                }
                .frame(height: 180)
                .onHover { hovering in
                    withAnimation(.easeInOut(duration: 0.15)) {
                        isHovered = hovering
                        if !hovering { hoverX = nil }
                    }
                }

                // ── X-axis labels ──────────────────────────────────────
                HStack {
                    Text(kLabel(data.xMin))
                    Spacer()
                    Text(priceStr(data.midPrice))
                    Spacer()
                    Text(kLabel(data.xMax))
                }
                .font(.system(size: 9))
                .foregroundColor(OptionChainTheme.textSecondary)
                .padding(.top, 4)
                .padding(.bottom, 6)

                cardDivider

                // ── Best Bid / Spread / Best Ask ───────────────────────
                HStack(spacing: 0) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("BEST BID")
                            .font(.system(size: 9, weight: .semibold))
                            .foregroundColor(OptionChainTheme.textSecondary)
                            .tracking(0.4)
                        Text(priceStr(data.bestBid))
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(green)
                    }
                    Spacer()
                    VStack(alignment: .center, spacing: 2) {
                        Text("SPREAD")
                            .font(.system(size: 9, weight: .semibold))
                            .foregroundColor(OptionChainTheme.textSecondary)
                            .tracking(0.4)
                        Text("$\(String(format: "%.0f", data.spread))")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(OptionChainTheme.textPrimary)
                    }
                    Spacer()
                    VStack(alignment: .trailing, spacing: 2) {
                        Text("BEST ASK")
                            .font(.system(size: 9, weight: .semibold))
                            .foregroundColor(OptionChainTheme.textSecondary)
                            .tracking(0.4)
                        Text(priceStr(data.bestAsk))
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(purple)
                    }
                }
                .padding(.vertical, 6)

                cardDivider

                // ── Volume stats ───────────────────────────────────────
                metricRow("Total Bid Vol",
                          String(format: "%.2f BTC", data.totalBidVol),
                          valueColor: green)

                metricRow("Total Ask Vol",
                          String(format: "%.2f BTC", data.totalAskVol),
                          valueColor: purple)

                metricRow("Bid / Ask Ratio",
                          String(format: "%.2f×", data.bidAskRatio),
                          valueColor: data.bidAskRatio >= 1.0 ? green : purple)
            }
            .padding(16)
            .padding(.top, 4)
        }
    }

    // MARK: - Chart (non-@ViewBuilder to allow local functions)

    private func depthChartZStack(
        gw:      CGFloat,
        gh:      CGFloat,
        hoverX:  CGFloat?,
        hovered: Bool
    ) -> some View {
        let plotW  = gw
        let xRange = data.xMax - data.xMin
        let maxVol = data.maxVol

        // Coordinate helpers
        func xOf(_ price: Double) -> CGFloat {
            guard xRange > 0 else { return 0 }
            return CGFloat((price - data.xMin) / xRange) * plotW
        }
        func yOf(_ vol: Double) -> CGFloat {
            guard maxVol > 0 else { return gh }
            return gh * CGFloat(1.0 - vol / maxVol)
        }

        let midX = xOf(data.midPrice)

        // Always-on accent colours
        let bidCurve: Color = green
        let askCurve: Color = purple
        let midLine:  Color = Color.white.opacity(0.20)

        // Hover interaction
        let cx: CGFloat? = hoverX.map { min(max($0, 0), gw) }
        let hPrice: Double? = cx.map { data.xMin + Double($0) / Double(plotW) * xRange }
        let isBid:  Bool = (hPrice ?? data.midPrice) <= data.midPrice

        let hVol: Double? = hPrice.map { hp -> Double in
            if hp <= data.midPrice {
                return data.bids.last(where: { $0.price <= hp })?.cumVol
                    ?? data.bids.last?.cumVol ?? 0
            } else {
                return data.asks.last(where: { $0.price <= hp })?.cumVol
                    ?? data.asks.first?.cumVol ?? 0
            }
        }
        let hY: CGFloat? = hVol.map { yOf($0) }

        // Staircase paths (computed once, used for both fill and stroke)
        let bidPath = buildBidPath(xOf: xOf, yOf: yOf, gh: gh)
        let askPath = buildAskPath(xOf: xOf, yOf: yOf, gh: gh)

        return ZStack(alignment: .topLeading) {

            // Bid area fill — green gradient
            bidPath
                .fill(LinearGradient(
                    colors: [green.opacity(0.22), green.opacity(0.02)],
                    startPoint: .top, endPoint: .bottom
                ))

            // Ask area fill — purple gradient
            askPath
                .fill(LinearGradient(
                    colors: [purple.opacity(0.22), purple.opacity(0.02)],
                    startPoint: .top, endPoint: .bottom
                ))

            // Bid staircase stroke
            bidPath.stroke(bidCurve, lineWidth: 1.2)

            // Ask staircase stroke
            askPath.stroke(askCurve, lineWidth: 1.2)

            // Spread gap zone (subtle highlight between best bid & best ask)
            Path { p in
                let bx = xOf(data.bestBid)
                let ax = xOf(data.bestAsk)
                p.addRect(CGRect(x: bx, y: 0, width: max(ax - bx, 1), height: gh))
            }
            .fill(Color.white.opacity(0.03))

            // Mid-price vertical guide
            Path { p in
                p.move(to:    CGPoint(x: midX, y: 0))
                p.addLine(to: CGPoint(x: midX, y: gh))
            }
            .stroke(midLine, style: StrokeStyle(lineWidth: 0.75, dash: [3, 3]))

            // Baseline
            Path { p in
                p.move(to:    CGPoint(x: 0,  y: gh))
                p.addLine(to: CGPoint(x: gw, y: gh))
            }
            .stroke(Color.white.opacity(0.10), lineWidth: 0.5)

            // Crosshair + dot + tooltip
            if let cx, let hVol, let hY {
                Path { p in
                    p.move(to:    CGPoint(x: cx, y: 0))
                    p.addLine(to: CGPoint(x: cx, y: gh))
                }
                .stroke(Color.white.opacity(0.45), lineWidth: 0.75)

                Circle()
                    .fill(isBid ? bidCurve : askCurve)
                    .frame(width: 5, height: 5)
                    .position(x: cx, y: hY)

                let flipRight = cx < gw / 2
                VStack(alignment: flipRight ? .leading : .trailing, spacing: 2) {
                    Text(hPrice.map { priceStr($0) } ?? "")
                        .font(.system(size: 9))
                        .foregroundColor(Color.white.opacity(0.50))
                    Text(String(format: "%.2f BTC", hVol))
                        .font(.system(size: 9, weight: .semibold))
                        .foregroundColor(isBid ? green : purple)
                    Text(isBid ? "CUM. BIDS" : "CUM. ASKS")
                        .font(.system(size: 8, weight: .semibold))
                        .foregroundColor(Color.white.opacity(0.35))
                        .tracking(0.3)
                }
                .padding(.horizontal, 6)
                .padding(.vertical, 4)
                .background(Color.black.opacity(0.76))
                .cornerRadius(4)
                .position(
                    x: flipRight ? cx + 52 : cx - 52,
                    y: min(max(hY, 30), gh - 30)
                )
            }

            // Hit area — must be last (on top) for reliable hover detection
            Color.clear
                .contentShape(Rectangle())
                .onContinuousHover { phase in
                    switch phase {
                    case .active(let loc): self.hoverX = loc.x
                    case .ended:           self.hoverX = nil
                    }
                }
        }
    }

    // MARK: - Staircase Path Builders

    /// Bid wall — traverses right-to-left (bestBid → xMin), vol increases going left.
    private func buildBidPath(
        xOf: (Double) -> CGFloat,
        yOf: (Double) -> CGFloat,
        gh:  CGFloat
    ) -> Path {
        Path { p in
            guard data.bids.count >= 2 else { return }
            // bids[last] = bestBid (right, lowest cumVol)
            // bids[0]    = xMin    (left,  highest cumVol)
            let rightmost = data.bids.last!
            let leftmost  = data.bids.first!

            p.move(to: CGPoint(x: xOf(rightmost.price), y: gh))             // baseline at best bid
            p.addLine(to: CGPoint(x: xOf(rightmost.price), y: yOf(rightmost.cumVol))) // rise

            for i in stride(from: data.bids.count - 1, through: 1, by: -1) {
                let curr = data.bids[i]
                let prev = data.bids[i - 1]
                p.addLine(to: CGPoint(x: xOf(prev.price), y: yOf(curr.cumVol))) // step left
                p.addLine(to: CGPoint(x: xOf(prev.price), y: yOf(prev.cumVol))) // rise
            }

            p.addLine(to: CGPoint(x: xOf(leftmost.price), y: gh))  // down to baseline
            p.closeSubpath()
        }
    }

    /// Ask wall — traverses left-to-right (bestAsk → xMax), vol increases going right.
    private func buildAskPath(
        xOf: (Double) -> CGFloat,
        yOf: (Double) -> CGFloat,
        gh:  CGFloat
    ) -> Path {
        Path { p in
            guard data.asks.count >= 2 else { return }
            // asks[0]    = bestAsk (left,  lowest cumVol)
            // asks[last] = xMax   (right, highest cumVol)
            let leftmost  = data.asks.first!
            let rightmost = data.asks.last!

            p.move(to: CGPoint(x: xOf(leftmost.price), y: gh))              // baseline at best ask
            p.addLine(to: CGPoint(x: xOf(leftmost.price), y: yOf(leftmost.cumVol))) // rise

            for i in 0..<(data.asks.count - 1) {
                let curr = data.asks[i]
                let next = data.asks[i + 1]
                p.addLine(to: CGPoint(x: xOf(next.price), y: yOf(curr.cumVol))) // step right
                p.addLine(to: CGPoint(x: xOf(next.price), y: yOf(next.cumVol))) // rise
            }

            p.addLine(to: CGPoint(x: xOf(rightmost.price), y: gh))  // down to baseline
            p.closeSubpath()
        }
    }

    // MARK: - Supporting Views & Helpers

    private var cardDivider: some View {
        Rectangle()
            .fill(Color.white.opacity(0.07))
            .frame(height: 1)
            .padding(.vertical, 6)
    }

    private func metricRow(_ label: String, _ value: String, valueColor: Color) -> some View {
        HStack(spacing: 6) {
            Text(label)
                .font(.system(size: 11, weight: .regular))
                .foregroundColor(OptionChainTheme.textSecondary)
            Spacer()
            Text(value)
                .font(.system(size: 11, weight: .medium))
                .foregroundColor(valueColor)
        }
        .padding(.vertical, 4)
    }

    private func priceStr(_ val: Double) -> String {
        let a = abs(val)
        let fmt = String(format: "%.2f", a)
        let parts = fmt.split(separator: ".")
        let dec   = parts.count > 1 ? String(parts[1]) : "00"
        var rev   = ""
        for (i, c) in String(parts[0]).reversed().enumerated() {
            if i > 0 && i % 3 == 0 { rev.insert(",", at: rev.startIndex) }
            rev.insert(c, at: rev.startIndex)
        }
        return "$\(rev).\(dec)"
    }

    private func kLabel(_ val: Double) -> String {
        String(format: "%.0fK", val / 1_000)
    }
}

// MARK: - Preview

#Preview {
    MarketDepthCard()
        .frame(width: 320)
        .background(Color.black)
        .environment(\.colorScheme, .dark)
}
