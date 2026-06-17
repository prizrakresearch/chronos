//
//  UnderlyingCard.swift
//  chronos
//
//  Underlying asset summary card for the Option Chain view.
//  Displays spot price, session stats, perpetual futures data,
//  and funding rate for a cryptocurrency instrument.
//

import SwiftUI

// MARK: - Mock Model

private struct UnderlyingData {
    let symbol:       String   // e.g. "BTC"
    let base:         String   // e.g. "USDT"
    let exchange:     String   // e.g. "DERIBIT"
    let spot:         Double
    let prevClose:    Double
    let dayHigh:      Double
    let dayLow:       Double
    let weekHigh:     Double   // 52-week high
    let weekLow:      Double   // 52-week low
    let perpPrice:    Double
    let volume24h:    Double   // USD notional
    /// 48 × 30-min close prices over the last 24 h, oldest → newest
    let priceHistory: [Double]

    var change:     Double { spot - prevClose }
    var changePct:  Double { prevClose > 0 ? change / prevClose : 0 }
    var basis:      Double { perpPrice - spot }
    var basisPct:   Double { spot > 0 ? basis / spot : 0 }
}

// MARK: - Static Mock Data  (swap for @Observable model later)

private let mockBTC = UnderlyingData(
    symbol:      "BTC",
    base:        "USDT",
    exchange:    "DERIBIT",
    spot:        85_347.60,
    prevClose:   84_106.80,
    dayHigh:     86_124.00,
    dayLow:      83_980.50,
    weekHigh:    109_588.00,
    weekLow:     49_050.00,
    perpPrice:   85_412.50,
    volume24h:   4_820_000_000,
    priceHistory: [
        84_106, 84_280, 84_195, 84_412, 84_388, 84_520,
        84_615, 84_780, 84_920, 85_140, 85_088, 84_962,
        84_840, 84_755, 84_682, 84_590, 84_680, 84_820,
        84_960, 85_080, 85_240, 85_360, 85_290, 85_180,
        85_090, 84_980, 84_890, 84_812, 84_720, 84_650,
        84_588, 84_490, 84_380, 84_320, 84_260, 84_170,
        84_220, 84_380, 84_520, 84_780, 84_960, 85_120,
        85_280, 85_420, 85_512, 85_488, 85_380, 85_347,
    ]
)

// MARK: - Card

struct UnderlyingCard: View {
    private let data = mockBTC
    @State private var chartHoverX: CGFloat? = nil

    var body: some View {
        CardContainer(title: "Underlying") {
            VStack(alignment: .leading, spacing: 0) {

                // ── Hero ───────────────────────────────────────────────
                HStack(alignment: .top, spacing: 0) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(priceStr(data.spot))
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(OptionChainTheme.textPrimary)
                        Text("\(data.symbol)/\(data.base)  ·  Spot")
                            .font(.system(size: 11, weight: .regular))
                            .foregroundColor(OptionChainTheme.textSecondary)
                    }
                    Spacer()
                    VStack(alignment: .trailing, spacing: 4) {
                        changeBadge
                        Text(exchangeBadgeText)
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundColor(OptionChainTheme.textSecondary)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 3)
                            .background(Color.white.opacity(0.07))
                            .clipShape(RoundedRectangle(cornerRadius: 3))
                    }
                }
                .padding(.bottom, 8)

                cardDivider

                // ── Session Stats ─────────────────────────────────────
                metricRow("Previous Close",
                          priceStr(data.prevClose),
                          valueColor: OptionChainTheme.textPrimary)

                metricRow("Day High",
                          priceStr(data.dayHigh),
                          valueColor: OptionChainTheme.textPrimary)

                metricRow("Day Low",
                          priceStr(data.dayLow),
                          valueColor: OptionChainTheme.textPrimary)

                metricRow("24h Volume",
                          compactUSD(data.volume24h),
                          valueColor: OptionChainTheme.textPrimary)

                cardDivider

                // ── 52-week range ─────────────────────────────────────
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text("52W Range")
                            .font(.system(size: 11, weight: .regular))
                            .foregroundColor(OptionChainTheme.textSecondary)
                        Spacer()
                        Text("\(priceStr(data.weekLow))  –  \(priceStr(data.weekHigh))")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundColor(OptionChainTheme.textPrimary)
                    }
                    rangeBar
                }
                .padding(.vertical, 4)

                cardDivider

                // ── Perp / Funding ────────────────────────────────────
                metricRow("Perpetual",
                          priceStr(data.perpPrice),
                          valueColor: Color(red: 1, green: 1, blue: 1))

                metricRow("Basis",
                          basisLabel,
                          valueColor: data.basis >= 0
                              ? Color(red: 1, green: 1, blue: 1)
                              : OptionChainTheme.highlightRed)

                cardDivider

                HStack {
                    Text("24H PRICE")
                        .font(.system(size: 9, weight: .semibold))
                        .foregroundColor(OptionChainTheme.textSecondary)
                        .tracking(0.6)
                    Spacer()
                    let chg = data.change
                    Text((chg >= 0 ? "+" : "") + priceStr(chg))
                        .font(.system(size: 9, weight: .medium))
                        .foregroundColor(chg >= 0
                            ? OptionChainTheme.highlightGreen
                            : OptionChainTheme.highlightRed)
                }
                .padding(.bottom, 6)

                GeometryReader { geo in
                    priceChartView(width: geo.size.width,
                                   height: geo.size.height,
                                   hoverX: chartHoverX)
                }
                .frame(height: 80)
                .onContinuousHover { phase in
                    switch phase {
                    case .active(let loc): chartHoverX = loc.x
                    case .ended:           chartHoverX = nil
                    }
                }

                HStack {
                    Text("24h ago")
                    Spacer()
                    Text("Now")
                }
                .font(.system(size: 9))
                .foregroundColor(OptionChainTheme.textSecondary)
                .padding(.top, 3)
            }
            .padding(16)
            .padding(.top, 4)
        }
    }

    // MARK: - Sub-views

    private var changeBadge: some View {
        let isPositive = data.change >= 0
        let color = isPositive ? OptionChainTheme.highlightGreen : OptionChainTheme.highlightRed
        let sign  = isPositive ? "+" : ""
        let label = "\(sign)\(String(format: "%.2f%%", data.changePct * 100))"
        return Text(label)
            .font(.system(size: 11, weight: .medium))
            .foregroundColor(color)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(color.opacity(0.15))
            .clipShape(RoundedRectangle(cornerRadius: 4))
    }

    private var rangeBar: some View {
        let range = data.weekHigh - data.weekLow
        let fill  = range > 0 ? (data.spot - data.weekLow) / range : 0.5
        return GeometryReader { geo in
            ZStack(alignment: .leading) {
                // Track
                RoundedRectangle(cornerRadius: 1.5)
                    .fill(Color.white.opacity(0.07))
                // Fill
                RoundedRectangle(cornerRadius: 1.5)
                    .fill(
                        LinearGradient(
                            colors: [
                                OptionChainTheme.highlightGreen.opacity(0.50),
                                OptionChainTheme.highlightGreen
                            ],
                            startPoint: .leading,
                            endPoint:   .trailing
                        )
                    )
                    .frame(width: geo.size.width * CGFloat(min(max(fill, 0), 1)))
                // Spot thumb
                Circle()
                    .fill(Color.white)
                    .frame(width: 5, height: 5)
                    .offset(x: geo.size.width * CGFloat(min(max(fill, 0), 1)) - 2.5)
            }
            .frame(height: 3)
        }
        .frame(height: 3)
    }

    // MARK: - 24h Price Chart

    private func priceChartView(width: CGFloat, height: CGFloat, hoverX: CGFloat?) -> some View {
        let prices = data.priceHistory
        guard prices.count >= 2 else { return AnyView(EmptyView()) }

        let lo     = (prices.min() ?? 0) - 200
        let hi     = (prices.max() ?? 1) + 200
        let range  = hi - lo
        let n      = prices.count
        let isUp   = (prices.last ?? 0) >= (prices.first ?? 0)
        let accent = isUp ? OptionChainTheme.highlightGreen
                          : Color(red: 0.76, green: 0.50, blue: 0.88)

        func xOf(_ i: Int) -> CGFloat { CGFloat(i) / CGFloat(n - 1) * width }
        func yOf(_ p: Double) -> CGFloat { height * CGFloat(1 - (p - lo) / range) }

        let pts = prices.indices.map { CGPoint(x: xOf($0), y: yOf(prices[$0])) }

        // Area fill path
        let area = Path { p in
            p.move(to: CGPoint(x: 0, y: height))
            p.addLine(to: pts[0])
            pts.dropFirst().forEach { p.addLine(to: $0) }
            p.addLine(to: CGPoint(x: width, y: height))
            p.closeSubpath()
        }

        // Line path
        let line = Path { p in
            p.move(to: pts[0])
            pts.dropFirst().forEach { p.addLine(to: $0) }
        }

        let openY = yOf(prices.first ?? lo)

        // ── Hover state ───────────────────────────────────────────────
        let hoverIdxOpt: Int? = hoverX.map { hx in
            min(max(Int((hx / width * CGFloat(n - 1)).rounded()), 0), n - 1)
        }
        let isHovering:    Bool     = hoverIdxOpt != nil
        let hoverPtX:      CGFloat  = hoverIdxOpt.map { xOf($0) }         ?? 0
        let hoverPtY:      CGFloat  = hoverIdxOpt.map { yOf(prices[$0]) } ?? 0
        let hoverPrice:    Double   = hoverIdxOpt.map { prices[$0] }       ?? 0
        let tipIsRight:    Bool     = hoverPtX < width * 0.5
        let tipHalfW:      CGFloat  = 38
        let tipX:          CGFloat  = tipIsRight
            ? hoverPtX + 6 + tipHalfW
            : hoverPtX - 6 - tipHalfW
        let tipY:          CGFloat  = max(10, min(hoverPtY, height - 10))

        return AnyView(
            ZStack(alignment: .topLeading) {
                // Area fill
                area.fill(LinearGradient(
                    colors: [accent.opacity(0.18), accent.opacity(0.01)],
                    startPoint: .top, endPoint: .bottom
                ))

                // Open reference line
                Path { p in
                    p.move(to:    CGPoint(x: 0,     y: openY))
                    p.addLine(to: CGPoint(x: width, y: openY))
                }
                .stroke(Color.white.opacity(0.12),
                        style: StrokeStyle(lineWidth: 0.75, dash: [3, 3]))

                // Price line
                line.stroke(accent, lineWidth: 1.2)

                // Current price dot — hidden while hovering
                if !isHovering {
                    Circle()
                        .fill(accent)
                        .frame(width: 4, height: 4)
                        .position(x: width, y: yOf(prices.last ?? lo))
                }

                // ── Hover overlay ─────────────────────────────────────
                if isHovering {
                    // Vertical crosshair
                    Path { p in
                        p.move(to:    CGPoint(x: hoverPtX, y: 0))
                        p.addLine(to: CGPoint(x: hoverPtX, y: height))
                    }
                    .stroke(Color.white.opacity(0.30),
                            style: StrokeStyle(lineWidth: 0.75, dash: [2, 2]))

                    // Dot on curve
                    Circle()
                        .fill(accent)
                        .frame(width: 5, height: 5)
                        .position(x: hoverPtX, y: hoverPtY)

                    // Price tooltip
                    Text(priceStr(hoverPrice))
                        .font(.system(size: 9, weight: .medium))
                        .foregroundColor(OptionChainTheme.textPrimary)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 3)
                        .background(Color(white: 0.10).opacity(0.95))
                        .clipShape(RoundedRectangle(cornerRadius: 3))
                        .position(x: tipX, y: tipY)
                }
            }
        )
    }

    private var cardDivider: some View {
        Rectangle()
            .fill(Color.white.opacity(0.07))
            .frame(height: 1)
            .padding(.vertical, 6)
    }

    // MARK: - Helpers

    private var exchangeBadgeText: String { data.exchange }

    private var basisLabel: String {
        let sign = data.basis >= 0 ? "+" : ""
        return "\(sign)\(priceStr(data.basis))  (\(sign)\(String(format: "%.3f%%", data.basisPct * 100)))"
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

    /// Format a price to a localized string with 2 dp, e.g. "$85,347.60"
    private func priceStr(_ val: Double) -> String {
        let formatted = String(format: "%.2f", abs(val))
        // Insert comma separators into the integer part
        let parts = formatted.split(separator: ".")
        let intPart = String(parts[0])
        let decPart = parts.count > 1 ? String(parts[1]) : "00"
        var result = ""
        for (i, char) in intPart.reversed().enumerated() {
            if i > 0 && i % 3 == 0 { result.insert(",", at: result.startIndex) }
            result.insert(char, at: result.startIndex)
        }
        return "$\(result).\(decPart)"
    }

    /// Compact USD: $4.82B, $9.14B, etc.
    private func compactUSD(_ val: Double) -> String {
        switch val {
        case 1_000_000_000...: return String(format: "$%.2fB", val / 1_000_000_000)
        case 1_000_000...:     return String(format: "$%.2fM", val / 1_000_000)
        case 1_000...:         return String(format: "$%.2fK", val / 1_000)
        default:               return String(format: "$%.2f",  val)
        }
    }
}

// MARK: - Preview

#Preview {
    HStack(spacing: 0) {
        UnderlyingCard()
            .frame(width: 320)
    }
    .frame(height: 520)
    .background(Color.black)
    .environment(\.colorScheme, .dark)
}
