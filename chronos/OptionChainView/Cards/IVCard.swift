//
//  IVCard.swift
//  chronos
//
//  Implied Volatility summary card for the Option Chain view.
//  Shows ATM IV, IV Rank/Percentile, historical vol comparison,
//  25-delta skew, and term structure for a crypto instrument.
//

import SwiftUI

// MARK: - Mock Model

private struct IVData {
    let symbol:        String   // e.g. "BTC"
    let expiry:        String   // e.g. "24 APR 26"
    let atmStrike:     Double
    let atmIV:         Double   // e.g. 0.1482  (14.82%)
    let ivRank1Y:      Double   // 0–100
    let ivPercentile:  Double   // 0–100
    let hv30d:         Double   // e.g. 0.1240
    let dvolIndex:     Double   // Deribit DVOL index, e.g. 54.20
    let putSkew25d:    Double   // signed, e.g. +0.021
    let callSkew25d:   Double   // signed, e.g. -0.013
    let termStructure: String   // "Contango" / "Backwardation" / "Flat"
    /// 48 × 30-min ATM IV samples over the last 24 h, oldest → newest
    let ivHistory:     [Double]

    var ivHvRatio:    Double { hv30d > 0 ? atmIV / hv30d : 1 }
    var ivPremium:    Double { atmIV - hv30d }               // IV over-/under-shoot vs HV
}

// MARK: - Static Mock Data

private let mockIV = IVData(
    symbol:       "BTC",
    expiry:       "24 APR 26",
    atmStrike:    85_300,
    atmIV:        0.1482,
    ivRank1Y:     42.1,
    ivPercentile: 38.6,
    hv30d:        0.1240,
    dvolIndex:    54.20,
    putSkew25d:   +0.0210,
    callSkew25d:  -0.0130,
    termStructure: "Contango",
    ivHistory: [
        // 48 × 30-min samples — two clear excursions beyond ±1 pp
        0.1482, 0.1485, 0.1488, 0.1483, 0.1479, 0.1474,   //  0– 5  flat open
        0.1470, 0.1476, 0.1480, 0.1485, 0.1490, 0.1496,   //  6–11  gentle rise
        0.1510, 0.1535, 0.1558, 0.1580, 0.1592, 0.1600,   // 12–17  spike UP  (+1.18 pp)
        0.1588, 0.1570, 0.1551, 0.1530, 0.1510, 0.1493,   // 18–23  fade back
        0.1484, 0.1479, 0.1474, 0.1468, 0.1460, 0.1452,   // 24–29  drift lower
        0.1440, 0.1428, 0.1415, 0.1402, 0.1392, 0.1380,   // 30–35  spike DOWN (−1.02 pp)
        0.1390, 0.1405, 0.1422, 0.1440, 0.1455, 0.1468,   // 36–41  recovery
        0.1476, 0.1481, 0.1483, 0.1483, 0.1482, 0.1482,   // 42–47  settle back
    ]
)

// MARK: - Card

struct IVCard: View {
    private let data = mockIV

    // accent palette
    private let blue   = Color(red: 0.25, green: 0.55, blue: 1.00)
    private let purple = Color(red: 0.76, green: 0.50, blue: 0.88)
    @State private var ivChartHoverX: CGFloat? = nil

    var body: some View {
        CardContainer(title: "Implied Volatility") {
            VStack(alignment: .leading, spacing: 0) {

                // ── Hero ───────────────────────────────────────────────
                HStack(alignment: .top, spacing: 0) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(pctStr(data.atmIV))
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(blue)
                        Text("ATM IV  ·  \(data.symbol)  \(data.expiry)")
                            .font(.system(size: 11, weight: .regular))
                            .foregroundColor(OptionChainTheme.textSecondary)
                    }
                    Spacer()
                    VStack(alignment: .trailing, spacing: 4) {
                        ivRankBadge
                        Text("HV: \(pctStr(data.hv30d))")
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundColor(purple)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 3)
                            .background(purple.opacity(0.12))
                            .clipShape(RoundedRectangle(cornerRadius: 3))
                    }
                }
                .padding(.bottom, 8)

                cardDivider

                // ── IV Level Metrics ───────────────────────────────────
                metricRow("IV Rank (1Y)",
                          String(format: "%.1f", data.ivRank1Y),
                          valueColor: OptionChainTheme.textPrimary)

                metricRow("IV Percentile",
                          String(format: "%.1f%%", data.ivPercentile),
                          valueColor: blue)

                metricRow("30d Hist. Vol",
                          pctStr(data.hv30d),
                          valueColor: OptionChainTheme.textPrimary)

                metricRow("IV / HV Ratio",
                          String(format: "%.2f×", data.ivHvRatio),
                          valueColor: OptionChainTheme.textPrimary)

                metricRow("DVOL Index",
                          String(format: "%.2f", data.dvolIndex),
                          valueColor: OptionChainTheme.textPrimary)

                cardDivider

                // ── Skew ───────────────────────────────────────────────
                skewSectionHeader

                metricRow("Put Skew  (25Δ)",
                          signedPct(data.putSkew25d),
                          valueColor: data.putSkew25d >= 0 ? purple : blue)

                metricRow("Call Skew  (25Δ)",
                          signedPct(data.callSkew25d),
                          valueColor: data.callSkew25d >= 0 ? purple : blue)

                cardDivider

                // ── Term Structure ─────────────────────────────────────
                metricRow("Term Structure",
                          data.termStructure,
                          valueColor: OptionChainTheme.textPrimary)

                metricRow("IV Premium  (vs HV)",
                          signedPct(data.ivPremium),
                          valueColor: OptionChainTheme.textPrimary)

                cardDivider

                // ── 1D IV Soundwave ────────────────────────────────────
                HStack {
                    Text("1D IV")
                        .font(.system(size: 9, weight: .semibold))
                        .foregroundColor(OptionChainTheme.textSecondary)
                        .tracking(0.6)
                    Spacer()
                    Text("±1% baseline")
                        .font(.system(size: 9, weight: .regular))
                        .foregroundColor(OptionChainTheme.textSecondary.opacity(0.6))
                }
                .padding(.bottom, 6)

                GeometryReader { geo in
                    ivSoundwaveChart(width: geo.size.width,
                                     height: geo.size.height,
                                     hoverX: ivChartHoverX)
                }
                .frame(height: 32)
                .onContinuousHover { phase in
                    switch phase {
                    case .active(let loc): ivChartHoverX = loc.x
                    case .ended:           ivChartHoverX = nil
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

    private var ivRankBadge: some View {
        Text("Rank  \(String(format: "%.0f", data.ivRank1Y))")
            .font(.system(size: 11, weight: .medium))
            .foregroundColor(blue)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(blue.opacity(0.15))
            .clipShape(RoundedRectangle(cornerRadius: 4))
    }

    private var skewSectionHeader: some View {
        Text("25Δ SKEW")
            .font(.system(size: 9, weight: .semibold))
            .foregroundColor(OptionChainTheme.textSecondary)
            .tracking(0.6)
            .padding(.bottom, 2)
    }

    private var cardDivider: some View {
        Rectangle()
            .fill(Color.white.opacity(0.07))
            .frame(height: 1)
            .padding(.vertical, 6)
    }

    // MARK: - Computed Colors

    private var ivHvColor: Color {
        switch data.ivHvRatio {
        case ..<0.90: return OptionChainTheme.highlightGreen   // IV cheap vs HV
        case 0.90..<1.15: return OptionChainTheme.textPrimary  // roughly fair
        default: return purple                                  // IV rich vs HV
        }
    }

    private var termStructureColor: Color {
        switch data.termStructure {
        case "Contango":     return blue
        case "Backwardation": return purple
        default:             return OptionChainTheme.textSecondary
        }
    }

    // MARK: - Formatting Helpers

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

    private func pctStr(_ val: Double) -> String {
        String(format: "%.2f%%", val * 100)
    }

    private func signedPct(_ val: Double) -> String {
        let sign = val >= 0 ? "+" : ""
        return "\(sign)\(String(format: "%.2f%%", val * 100))"
    }

    // MARK: - 1D IV Soundwave Chart

    /// Flat-center waveform: deviations > ±1 pp from baseline appear as coloured bumps.
    /// Blue bumps above the line = IV spiked up; purple bumps below = IV dropped.
    private func ivSoundwaveChart(width: CGFloat, height: CGFloat, hoverX: CGFloat?) -> some View {
        let ivs = data.ivHistory
        guard ivs.count >= 2 else { return AnyView(EmptyView()) }

        let baseline:  Double  = ivs.first ?? data.atmIV
        let threshold: Double  = 0.01          // ±1 percentage-point
        let n                  = ivs.count

        let devs      = ivs.map { $0 - baseline }
        let maxAbsDev = devs.map { abs($0) }.max() ?? 0.03
        let scale     = maxAbsDev > 0 ? CGFloat(height / 2 - 4) / CGFloat(maxAbsDev) : 1
        let centerY   = height / 2

        func xOf(_ i: Int) -> CGFloat { CGFloat(i) / CGFloat(n - 1) * width }
        /// y-position for data point i: clamped to centerY when inside threshold
        func waveY(_ i: Int) -> CGFloat {
            let dev     = devs[i]
            let clamped = abs(dev) > threshold ? dev : 0
            return centerY - CGFloat(clamped) * scale
        }

        // Upper fill (blue): area between centerY and points that spike UP
        let upperFill = Path { p in
            p.move(to: CGPoint(x: 0, y: centerY))
            for i in 0..<n {
                p.addLine(to: CGPoint(x: xOf(i), y: min(waveY(i), centerY)))
            }
            p.addLine(to: CGPoint(x: width, y: centerY))
            p.closeSubpath()
        }

        // Lower fill (purple): area between centerY and points that drop DOWN
        let lowerFill = Path { p in
            p.move(to: CGPoint(x: 0, y: centerY))
            for i in 0..<n {
                p.addLine(to: CGPoint(x: xOf(i), y: max(waveY(i), centerY)))
            }
            p.addLine(to: CGPoint(x: width, y: centerY))
            p.closeSubpath()
        }

        // Full waveform line (dim white) — follows clamped y so it goes flat in calm zones
        let waveLine = Path { p in
            p.move(to: CGPoint(x: xOf(0), y: waveY(0)))
            for i in 1..<n {
                p.addLine(to: CGPoint(x: xOf(i), y: waveY(i)))
            }
        }

        // ── Hover state ───────────────────────────────────────────────
        let hoverIdxOpt: Int? = hoverX.map { hx in
            min(max(Int((hx / width * CGFloat(n - 1)).rounded()), 0), n - 1)
        }
        let isHovering: Bool    = hoverIdxOpt != nil
        let hoverPtX:   CGFloat = hoverIdxOpt.map { xOf($0) } ?? 0
        let hoverPtY:   CGFloat = hoverIdxOpt.map { waveY($0) } ?? centerY
        let hoverIV:    Double  = hoverIdxOpt.map { ivs[$0] } ?? baseline
        let hoverDev:   Double  = hoverIdxOpt.map { devs[$0] } ?? 0

        let tipIsRight:  Bool    = hoverPtX < width * 0.5
        let tipHalfW:    CGFloat = 42
        let tipX:        CGFloat = tipIsRight
            ? hoverPtX + 6 + tipHalfW
            : hoverPtX - 6 - tipHalfW
        let tipY:        CGFloat = max(16, min(hoverPtY, height - 16))
        let dotColor: Color = hoverDev >  threshold ? blue
                            : hoverDev < -threshold ? purple
                            : Color.white

        return AnyView(
            ZStack(alignment: .topLeading) {

                // Blue upper fill
                upperFill.fill(
                    LinearGradient(
                        colors: [blue.opacity(0.55), blue.opacity(0.06)],
                        startPoint: .top, endPoint: .bottom
                    )
                )

                // Purple lower fill
                lowerFill.fill(
                    LinearGradient(
                        colors: [purple.opacity(0.06), purple.opacity(0.55)],
                        startPoint: .top, endPoint: .bottom
                    )
                )

                // Baseline centre line
                Path { p in
                    p.move(to:    CGPoint(x: 0,     y: centerY))
                    p.addLine(to: CGPoint(x: width, y: centerY))
                }
                .stroke(Color.white.opacity(0.15), lineWidth: 0.75)

                // Waveform line
                waveLine.stroke(Color.white.opacity(0.50), lineWidth: 1.0)

                // ── Hover overlay ─────────────────────────────────────
                if isHovering {
                    // Crosshair
                    Path { p in
                        p.move(to:    CGPoint(x: hoverPtX, y: 0))
                        p.addLine(to: CGPoint(x: hoverPtX, y: height))
                    }
                    .stroke(Color.white.opacity(0.25),
                            style: StrokeStyle(lineWidth: 0.75, dash: [2, 2]))

                    // Dot on waveform
                    Circle()
                        .fill(dotColor)
                        .frame(width: 5, height: 5)
                        .position(x: hoverPtX, y: hoverPtY)

                    // Tooltip: IV value + deviation
                    VStack(spacing: 1) {
                        Text(String(format: "%.2f%%", hoverIV * 100))
                            .font(.system(size: 9, weight: .semibold))
                            .foregroundColor(OptionChainTheme.textPrimary)
                        let devSign = hoverDev >= 0 ? "+" : ""
                        Text("\(devSign)\(String(format: "%.2f%%", hoverDev * 100))")
                            .font(.system(size: 8, weight: .regular))
                            .foregroundColor(dotColor)
                    }
                    .padding(.horizontal, 6)
                    .padding(.vertical, 3)
                    .background(Color(white: 0.10).opacity(0.95))
                    .clipShape(RoundedRectangle(cornerRadius: 3))
                    .position(x: tipX, y: tipY)
                }
            }
        )
    }
}

// MARK: - Preview

#Preview {
    IVCard()
        .frame(width: 320)
        .background(Color.black)
        .environment(\.colorScheme, .dark)
}
