//
//  OpenInterestCard.swift
//  chronos
//
//  Open Interest & Put/Call Ratio card for the Option Chain view.
//  Shows total OI, PCR gauge, strike-level OI leaders,
//  max pain, and 24h OI change for a crypto instrument.
//

import SwiftUI

// MARK: - Mock Model

private struct OIData {
    let symbol:          String
    let expiry:          String
    let callOI:          Double   // USD notional
    let putOI:           Double   // USD notional
    let callOIChange24h: Double   // signed USD notional change
    let putOIChange24h:  Double
    let maxPainStrike:   Double
    let maxCallOIStrike: Double
    let maxPutOIStrike:  Double
    // Top-3 strike buckets for the inline bar chart (strike → callOI, putOI)
    let topStrikes:      [StrikeBucket]

    var totalOI:  Double { callOI + putOI }
    var pcr:      Double { callOI > 0 ? putOI / callOI : 1 }
    // fraction of total OI that is puts (0 → all calls, 1 → all puts)
    var putShare: Double { totalOI > 0 ? putOI / totalOI : 0.5 }

    var pcrSentiment: String {
        switch pcr {
        case ..<0.70: return "Bullish"
        case 0.70..<0.90: return "Sl. Bullish"
        case 0.90..<1.10: return "Neutral"
        case 1.10..<1.30: return "Sl. Bearish"
        default:          return "Bearish"
        }
    }
    var pcrSentimentIsNegative: Bool { pcr >= 1.0 }
}

private struct StrikeBucket: Identifiable {
    let id        = UUID()
    let strike:   String
    let callOI:   Double   // normalised 0–1 for bar width
    let putOI:    Double
    let callOIVal: Double  // USD notional (shown on hover)
    let putOIVal:  Double
}

// MARK: - Static Mock Data

private let mockOI = OIData(
    symbol:          "BTC",
    expiry:          "24 APR 26",
    callOI:          6_580_000_000,
    putOI:           5_790_000_000,
    callOIChange24h: +320_000_000,
    putOIChange24h:  -150_000_000,
    maxPainStrike:   85_000,
    maxCallOIStrike: 86_000,
    maxPutOIStrike:  84_000,
    topStrikes: [
        StrikeBucket(strike: "84K",  callOI: 0.58, putOI: 0.82,
                     callOIVal: 1_218_000_000, putOIVal: 1_894_000_000),
        StrikeBucket(strike: "85K",  callOI: 0.74, putOI: 0.70,
                     callOIVal: 1_554_000_000, putOIVal: 1_617_000_000),
        StrikeBucket(strike: "86K",  callOI: 1.00, putOI: 0.54,
                     callOIVal: 2_100_000_000, putOIVal: 1_247_000_000),
        StrikeBucket(strike: "87K",  callOI: 0.62, putOI: 0.38,
                     callOIVal: 1_302_000_000, putOIVal:   878_000_000),
        StrikeBucket(strike: "88K",  callOI: 0.40, putOI: 0.24,
                     callOIVal:   840_000_000, putOIVal:   554_000_000),
    ]
)

// MARK: - Card

struct OpenInterestCard: View {
    private let data = mockOI

    private let blue   = Color(red: 0.25, green: 0.55, blue: 1.00)
    private let purple = Color(red: 0.76, green: 0.50, blue: 0.88)
    @State private var hoveredStrikeID: UUID? = nil

    var body: some View {
        CardContainer(title: "Open Interest") {
            VStack(alignment: .leading, spacing: 0) {

                // ── Hero ───────────────────────────────────────────────
                HStack(alignment: .top, spacing: 0) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(compactUSD(data.totalOI))
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(OptionChainTheme.textPrimary)
                        Text("Total OI  ·  \(data.symbol)  \(data.expiry)")
                            .font(.system(size: 11, weight: .regular))
                            .foregroundColor(OptionChainTheme.textSecondary)
                    }
                    Spacer()
                    VStack(alignment: .trailing, spacing: 4) {
                        pcrBadge
                        Text(data.pcrSentiment)
                            .font(.system(size: 10, weight: .regular))
                            .foregroundColor(OptionChainTheme.textSecondary)
                    }
                }
                .padding(.bottom, 10)

                // ── PCR Gauge ──────────────────────────────────────────
                pcrGauge
                    .padding(.bottom, 10)

                cardDivider

                // ── OI Breakdown ───────────────────────────────────────
                metricRow("Call OI",
                          compactUSD(data.callOI),
                          valueColor: blue)

                metricRow("Put OI",
                          compactUSD(data.putOI),
                          valueColor: purple)

                metricRow("24h Call OI Δ",
                          signedCompactUSD(data.callOIChange24h),
                          valueColor: OptionChainTheme.textPrimary)

                metricRow("24h Put OI Δ",
                          signedCompactUSD(data.putOIChange24h),
                          valueColor: OptionChainTheme.textPrimary)

                cardDivider

                // ── Strike Leaders ─────────────────────────────────────
                Text("OI BY STRIKE")
                    .font(.system(size: 9, weight: .semibold))
                    .foregroundColor(OptionChainTheme.textSecondary)
                    .tracking(0.6)
                    .padding(.bottom, 6)

                strikeBarChart
                    .padding(.bottom, 4)

                cardDivider

                // ── Key Levels ─────────────────────────────────────────
                metricRow("Max Pain",
                          strikeStr(data.maxPainStrike),
                          valueColor: OptionChainTheme.textPrimary)

                metricRow("Max OI  (CE)",
                          strikeStr(data.maxCallOIStrike),
                          valueColor: OptionChainTheme.textPrimary)

                metricRow("Max OI  (PE)",
                          strikeStr(data.maxPutOIStrike),
                          valueColor: OptionChainTheme.textPrimary)
            }
            .padding(16)
            .padding(.top, 4)
        }
    }

    // MARK: - Sub-views

    private var pcrBadge: some View {
        let color = data.pcrSentimentIsNegative ? purple : OptionChainTheme.highlightGreen
        return Text(String(format: "PCR  %.2f", data.pcr))
            .font(.system(size: 11, weight: .medium))
            .foregroundColor(color)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(color.opacity(0.15))
            .clipShape(RoundedRectangle(cornerRadius: 4))
    }

    /// Horizontal bar: left = call share (blue), right = put share (purple),
    /// centre tick marks PCR = 1 (50/50).
    private var pcrGauge: some View {
        let putFill = CGFloat(min(max(data.putShare, 0), 1))

        return VStack(spacing: 4) {
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    // Track
                    RoundedRectangle(cornerRadius: 2)
                        .fill(Color.white.opacity(0.07))
                        .frame(height: 6)

                    // Put fill (grows from left when put-heavy, i.e. fill > 0.5)
                    // We draw the dominant side fill:
                    if putFill >= 0.5 {
                        // Put-heavy: fill purple from center outward to the right
                        RoundedRectangle(cornerRadius: 2)
                            .fill(
                                LinearGradient(colors: [purple.opacity(0.5), purple],
                                               startPoint: .leading, endPoint: .trailing)
                            )
                            .frame(width: geo.size.width * putFill, height: 6)
                    } else {
                        // Call-heavy: fill blue from left
                        RoundedRectangle(cornerRadius: 2)
                            .fill(
                                LinearGradient(colors: [blue.opacity(0.5), blue],
                                               startPoint: .leading, endPoint: .trailing)
                            )
                            .frame(width: geo.size.width * (1 - putFill), height: 6)
                    }

                    // Center 50/50 tick
                    Rectangle()
                        .fill(Color.white.opacity(0.35))
                        .frame(width: 1, height: 10)
                        .offset(x: geo.size.width / 2)
                        .offset(y: -2)
                }
            }
            .frame(height: 6)

            HStack {
                Text("CE  \(String(format: "%.1f%%", (1 - data.putShare) * 100))")
                    .font(.system(size: 9, weight: .medium))
                    .foregroundColor(blue)
                Spacer()
                Text("PE  \(String(format: "%.1f%%", data.putShare * 100))")
                    .font(.system(size: 9, weight: .medium))
                    .foregroundColor(purple)
            }
        }
    }

    /// Paired horizontal bar for each key strike: CE bar (blue) on top, PE bar (purple) below.
    /// Hovering a row brightens both bars and overlays a CE · PE value tooltip.
    private var strikeBarChart: some View {
        VStack(spacing: 3) {
            ForEach(data.topStrikes) { bucket in
                let isHov = hoveredStrikeID == bucket.id
                HStack(spacing: 6) {
                    Text(bucket.strike)
                        .font(.system(size: 10, weight: .medium))
                        .foregroundColor(isHov
                            ? OptionChainTheme.textPrimary
                            : OptionChainTheme.textSecondary)
                        .frame(width: 28, alignment: .leading)

                    GeometryReader { geo in
                        let barArea = geo.size.width
                        VStack(spacing: 2) {
                            // CE bar
                            ZStack(alignment: .leading) {
                                RoundedRectangle(cornerRadius: 1.5)
                                    .fill(Color.white.opacity(0.06))
                                RoundedRectangle(cornerRadius: 1.5)
                                    .fill(LinearGradient(
                                        colors: [
                                            blue.opacity(isHov ? 0.55 : 0.40),
                                            blue.opacity(isHov ? 1.00 : 0.75),
                                        ],
                                        startPoint: .leading, endPoint: .trailing))
                                    .frame(width: barArea * CGFloat(bucket.callOI))
                            }
                            .frame(height: 4)
                            // PE bar
                            ZStack(alignment: .leading) {
                                RoundedRectangle(cornerRadius: 1.5)
                                    .fill(Color.white.opacity(0.06))
                                RoundedRectangle(cornerRadius: 1.5)
                                    .fill(LinearGradient(
                                        colors: [
                                            purple.opacity(isHov ? 0.55 : 0.40),
                                            purple.opacity(isHov ? 1.00 : 0.75),
                                        ],
                                        startPoint: .leading, endPoint: .trailing))
                                    .frame(width: barArea * CGFloat(bucket.putOI))
                            }
                            .frame(height: 4)
                        }
                    }
                    .frame(height: 10)
                }
                .padding(.vertical, 3)
                .padding(.horizontal, 2)
                .background(
                    RoundedRectangle(cornerRadius: 3)
                        .fill(Color.white.opacity(isHov ? 0.05 : 0))
                )
                // Value tooltip — floats over the right edge of the bar area
                .overlay(alignment: .trailing) {
                    if isHov {
                        (
                            Text("CE ").foregroundColor(OptionChainTheme.textSecondary.opacity(0.6))
                            + Text(compactUSD(bucket.callOIVal)).foregroundColor(blue)
                            + Text("  ·  ").foregroundColor(OptionChainTheme.textSecondary.opacity(0.4))
                            + Text("PE ").foregroundColor(OptionChainTheme.textSecondary.opacity(0.6))
                            + Text(compactUSD(bucket.putOIVal)).foregroundColor(purple)
                        )
                        .font(.system(size: 9, weight: .medium))
                        .padding(.horizontal, 6)
                        .padding(.vertical, 3)
                        .background(Color(white: 0.08).opacity(0.96))
                        .clipShape(RoundedRectangle(cornerRadius: 3))
                        .transition(.opacity)
                    }
                }
                .contentShape(Rectangle())
                .onHover { isHovered in
                    withAnimation(.easeInOut(duration: 0.10)) {
                        hoveredStrikeID = isHovered ? bucket.id : nil
                    }
                }
            }
        }
    }

    private var cardDivider: some View {
        Rectangle()
            .fill(Color.white.opacity(0.07))
            .frame(height: 1)
            .padding(.vertical, 6)
    }

    // MARK: - Formatting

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

    private func compactUSD(_ val: Double) -> String {
        switch abs(val) {
        case 1_000_000_000...: return String(format: "$%.2fB", val / 1_000_000_000)
        case 1_000_000...:     return String(format: "$%.2fM", val / 1_000_000)
        case 1_000...:         return String(format: "$%.2fK", val / 1_000)
        default:               return String(format: "$%.2f",  val)
        }
    }

    private func signedCompactUSD(_ val: Double) -> String {
        let sign = val >= 0 ? "+" : ""
        return "\(sign)\(compactUSD(val))"
    }

    private func strikeStr(_ val: Double) -> String {
        let k = Int(val) / 1_000
        let r = Int(val) % 1_000
        return r == 0 ? "$\(k),000" : "$\(Int(val))"
    }
}

// MARK: - Preview

#Preview {
    OpenInterestCard()
        .frame(width: 320)
        .background(Color.black)
        .environment(\.colorScheme, .dark)
}
