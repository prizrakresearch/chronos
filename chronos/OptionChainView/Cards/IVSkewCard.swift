//
//  IVSkewCard.swift
//  chronos
//
//  Volatility Smile / Skew card for the Option Chain view.
//  Expiry selector + legend sit in a horizontal ScrollView directly
//  above the chart so they never take space away from the title bar.
//

import SwiftUI

// MARK: - Models

private struct SkewPoint {
    let strike: Double   // e.g. 85_000
    let iv:     Double   // annualised IV fraction, e.g. 0.1482
}

private struct ExpirySkewData: Identifiable {
    let id         = UUID()
    let label:     String   // "24 APR"
    let daysToExp: Int      // days until expiry; negative = expired
    let callPoints: [SkewPoint]   // sorted strike ascending
    let putPoints:  [SkewPoint]
}

// MARK: - Mock Data

private let skewATMStrike: Double = 85_000

private let mockExpiries: [ExpirySkewData] = [
    ExpirySkewData(label: "24 APR", daysToExp: -1,
        callPoints: [
            SkewPoint(strike:  70_000, iv: 0.310),
            SkewPoint(strike:  75_000, iv: 0.252),
            SkewPoint(strike:  80_000, iv: 0.198),
            SkewPoint(strike:  85_000, iv: 0.148),
            SkewPoint(strike:  90_000, iv: 0.150),
            SkewPoint(strike:  95_000, iv: 0.158),
            SkewPoint(strike: 100_000, iv: 0.170),
            SkewPoint(strike: 105_000, iv: 0.184),
        ],
        putPoints: [
            SkewPoint(strike:  70_000, iv: 0.296),
            SkewPoint(strike:  75_000, iv: 0.240),
            SkewPoint(strike:  80_000, iv: 0.193),
            SkewPoint(strike:  85_000, iv: 0.150),
            SkewPoint(strike:  90_000, iv: 0.153),
            SkewPoint(strike:  95_000, iv: 0.161),
            SkewPoint(strike: 100_000, iv: 0.173),
            SkewPoint(strike: 105_000, iv: 0.186),
        ]
    ),
    ExpirySkewData(label: "01 MAY", daysToExp: 6,
        callPoints: [
            SkewPoint(strike:  70_000, iv: 0.278),
            SkewPoint(strike:  75_000, iv: 0.234),
            SkewPoint(strike:  80_000, iv: 0.192),
            SkewPoint(strike:  85_000, iv: 0.158),
            SkewPoint(strike:  90_000, iv: 0.161),
            SkewPoint(strike:  95_000, iv: 0.167),
            SkewPoint(strike: 100_000, iv: 0.175),
            SkewPoint(strike: 105_000, iv: 0.183),
        ],
        putPoints: [
            SkewPoint(strike:  70_000, iv: 0.265),
            SkewPoint(strike:  75_000, iv: 0.222),
            SkewPoint(strike:  80_000, iv: 0.186),
            SkewPoint(strike:  85_000, iv: 0.160),
            SkewPoint(strike:  90_000, iv: 0.163),
            SkewPoint(strike:  95_000, iv: 0.169),
            SkewPoint(strike: 100_000, iv: 0.177),
            SkewPoint(strike: 105_000, iv: 0.185),
        ]
    ),
    ExpirySkewData(label: "29 MAY", daysToExp: 34,
        callPoints: [
            SkewPoint(strike:  70_000, iv: 0.250),
            SkewPoint(strike:  75_000, iv: 0.218),
            SkewPoint(strike:  80_000, iv: 0.185),
            SkewPoint(strike:  85_000, iv: 0.163),
            SkewPoint(strike:  90_000, iv: 0.165),
            SkewPoint(strike:  95_000, iv: 0.170),
            SkewPoint(strike: 100_000, iv: 0.176),
            SkewPoint(strike: 105_000, iv: 0.182),
        ],
        putPoints: [
            SkewPoint(strike:  70_000, iv: 0.240),
            SkewPoint(strike:  75_000, iv: 0.210),
            SkewPoint(strike:  80_000, iv: 0.181),
            SkewPoint(strike:  85_000, iv: 0.165),
            SkewPoint(strike:  90_000, iv: 0.167),
            SkewPoint(strike:  95_000, iv: 0.171),
            SkewPoint(strike: 100_000, iv: 0.177),
            SkewPoint(strike: 105_000, iv: 0.183),
        ]
    ),
]

// MARK: - Card

struct IVSkewCard: View {
    private let expiries = mockExpiries
    private let blue     = Color(red: 0.25, green: 0.55, blue: 1.00)
    private let purple   = Color(red: 0.76, green: 0.50, blue: 0.88)

    @State private var selectedLabel: String = mockExpiries[0].label
    @State private var hoverX: CGFloat? = nil

    private var current: ExpirySkewData {
        expiries.first { $0.label == selectedLabel } ?? expiries[0]
    }

    var body: some View {
        CardContainer(title: "IV Skew · Smile") {
            VStack(alignment: .leading, spacing: 0) {

                // ── Controls bar (expiry pills · days · legend) ────────
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        // Expiry selector
                        ForEach(expiries) { exp in
                            expiryButton(exp)
                        }

                        controlSep

                        // Days to expiry
                        let d = current.daysToExp
                        Text("Days: \(d > 0 ? "+" : "")\(d)")
                            .font(.system(size: 10, weight: .medium))
                            .foregroundColor(d < 0
                                ? OptionChainTheme.highlightRed.opacity(0.75)
                                : OptionChainTheme.textSecondary)

                        controlSep

                        // Legend
                        HStack(spacing: 10) {
                            legendDot(color: blue,   label: "Call IV")
                            legendDot(color: purple, label: "Put IV")
                        }
                    }
                    .padding(.vertical, 6)
                    .padding(.horizontal, 16)
                }
                .frame(maxWidth: .infinity)

                cardDivider.padding(.horizontal, 0)

                // ── Smile chart ────────────────────────────────────────
                GeometryReader { geo in
                    skewChartView(
                        callPts: current.callPoints,
                        putPts:  current.putPoints,
                        width:   geo.size.width,
                        height:  geo.size.height,
                        hoverX:  hoverX
                    )
                }
                .frame(height: 130)
                .padding(.horizontal, 16)
                .onContinuousHover { phase in
                    switch phase {
                    case .active(let loc): hoverX = loc.x
                    case .ended:           hoverX = nil
                    }
                }
                .animation(.easeInOut(duration: 0.18), value: selectedLabel)

                // ── X-axis strike labels ───────────────────────────────
                HStack(spacing: 0) {
                    ForEach(current.callPoints.indices, id: \.self) { i in
                        let s = current.callPoints[i].strike
                        Text("\(Int(s / 1_000))K")
                            .font(.system(size: 8))
                            .foregroundColor(
                                s == skewATMStrike
                                    ? OptionChainTheme.textPrimary.opacity(0.70)
                                    : OptionChainTheme.textSecondary.opacity(0.45)
                            )
                            .frame(maxWidth: .infinity)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 4)
                .padding(.bottom, 10)

                cardDivider

                // ── Key metrics ────────────────────────────────────────
                VStack(spacing: 0) {
                    metricRow("25Δ Put Skew",  "+2.10%",  valueColor: purple)
                    metricRow("25Δ Call Skew", "−1.30%",  valueColor: blue)
                    metricRow("Skew Ratio",    "1.62×",   valueColor: OptionChainTheme.textPrimary)
                    metricRow("Skew Regime",   "Put Skew", valueColor: purple)
                    metricRow("ATM Strike",    "$85,000",  valueColor: OptionChainTheme.textPrimary)
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 16)
            }
        }
    }

    // MARK: - Control bar sub-views

    private func expiryButton(_ exp: ExpirySkewData) -> some View {
        let isSel = selectedLabel == exp.label
        return Button {
            withAnimation(.easeInOut(duration: 0.15)) { selectedLabel = exp.label }
        } label: {
            Text(exp.label)
                .font(.system(size: 10, weight: isSel ? .semibold : .regular))
                .foregroundColor(isSel
                    ? OptionChainTheme.textPrimary
                    : OptionChainTheme.textSecondary)
                .padding(.horizontal, 8)
                .padding(.vertical, 3)
                .background(
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.white.opacity(isSel ? 0.10 : 0))
                        .overlay(
                            RoundedRectangle(cornerRadius: 4)
                                .stroke(Color.white.opacity(isSel ? 0.22 : 0.09),
                                        lineWidth: 0.5)
                        )
                )
        }
        .buttonStyle(.plain)
    }

    private func legendDot(color: Color, label: String) -> some View {
        HStack(spacing: 4) {
            Circle()
                .fill(color)
                .frame(width: 6, height: 6)
            Text(label)
                .font(.system(size: 10, weight: .medium))
                .foregroundColor(color)
        }
    }

    private var controlSep: some View {
        Rectangle()
            .fill(Color.white.opacity(0.15))
            .frame(width: 1, height: 14)
    }

    // MARK: - Smile Chart

    private func skewChartView(
        callPts: [SkewPoint],
        putPts:  [SkewPoint],
        width:   CGFloat,
        height:  CGFloat,
        hoverX:  CGFloat?
    ) -> some View {
        guard callPts.count >= 2, putPts.count >= 2 else { return AnyView(EmptyView()) }

        let minStrike = callPts.first!.strike
        let maxStrike = callPts.last!.strike
        let allIVs    = callPts.map(\.iv) + putPts.map(\.iv)
        let rawMinIV  = allIVs.min() ?? 0.10
        let rawMaxIV  = allIVs.max() ?? 0.35
        let minIV     = rawMinIV - 0.014
        let maxIV     = rawMaxIV + 0.014
        let ivRange   = maxIV - minIV

        func xOf(_ s: Double) -> CGFloat {
            CGFloat((s - minStrike) / (maxStrike - minStrike)) * width
        }
        func yOf(_ iv: Double) -> CGFloat {
            CGFloat(1.0 - (iv - minIV) / ivRange) * height
        }

        let atmX     = xOf(skewATMStrike)
        let gridIVs: [Double] = [0.15, 0.20, 0.25, 0.30]

        // Build paths
        let callPts2D = callPts.map { CGPoint(x: xOf($0.strike), y: yOf($0.iv)) }
        let putPts2D  = putPts.map  { CGPoint(x: xOf($0.strike), y: yOf($0.iv)) }

        let callLine = Path { p in
            p.move(to: callPts2D[0])
            callPts2D.dropFirst().forEach { p.addLine(to: $0) }
        }
        let callArea = Path { p in
            p.move(to: CGPoint(x: callPts2D[0].x, y: height))
            callPts2D.forEach { p.addLine(to: $0) }
            p.addLine(to: CGPoint(x: callPts2D.last!.x, y: height))
            p.closeSubpath()
        }
        let putLine = Path { p in
            p.move(to: putPts2D[0])
            putPts2D.dropFirst().forEach { p.addLine(to: $0) }
        }
        let putArea = Path { p in
            p.move(to: CGPoint(x: putPts2D[0].x, y: height))
            putPts2D.forEach { p.addLine(to: $0) }
            p.addLine(to: CGPoint(x: putPts2D.last!.x, y: height))
            p.closeSubpath()
        }

        // Hover
        var hoverStrike: Double? = nil
        var hoverCallIV: Double  = 0
        var hoverPutIV:  Double  = 0
        if let hx = hoverX {
            let s = minStrike + Double(hx / width) * (maxStrike - minStrike)
            let clamped = min(max(s, minStrike), maxStrike)
            hoverStrike  = clamped
            hoverCallIV  = interpolateIV(callPts, at: clamped) ?? 0
            hoverPutIV   = interpolateIV(putPts,  at: clamped) ?? 0
        }

        let tipIsRight: Bool    = (hoverX ?? 0) < width * 0.55
        let tipHalfW:   CGFloat = 60

        return AnyView(
            ZStack(alignment: .topLeading) {

                // Horizontal IV gridlines
                ForEach(gridIVs.indices, id: \.self) { i in
                    let gy = yOf(gridIVs[i])
                    if gy >= 0 && gy <= height {
                        Path { p in
                            p.move(to:    CGPoint(x: 0,     y: gy))
                            p.addLine(to: CGPoint(x: width, y: gy))
                        }
                        .stroke(Color.white.opacity(0.05), lineWidth: 0.5)

                        Text("\(Int(gridIVs[i] * 100))%")
                            .font(.system(size: 7))
                            .foregroundColor(OptionChainTheme.textSecondary.opacity(0.30))
                            .position(x: width - 10, y: gy - 6)
                    }
                }

                // ATM reference line + label
                Path { p in
                    p.move(to:    CGPoint(x: atmX, y: 0))
                    p.addLine(to: CGPoint(x: atmX, y: height))
                }
                .stroke(Color.white.opacity(0.13),
                        style: StrokeStyle(lineWidth: 0.75, dash: [3, 3]))

                Text("ATM")
                    .font(.system(size: 7, weight: .medium))
                    .foregroundColor(Color.white.opacity(0.22))
                    .position(x: atmX, y: height - 6)

                // Put fill + line (drawn first, call on top)
                putArea.fill(LinearGradient(
                    colors: [purple.opacity(0.10), purple.opacity(0.01)],
                    startPoint: .top, endPoint: .bottom
                ))
                putLine.stroke(purple.opacity(0.85), lineWidth: 1.3)

                // Call fill + line
                callArea.fill(LinearGradient(
                    colors: [blue.opacity(0.10), blue.opacity(0.01)],
                    startPoint: .top, endPoint: .bottom
                ))
                callLine.stroke(blue.opacity(0.88), lineWidth: 1.3)

                // ── Hover overlay ─────────────────────────────────────
                if let hs = hoverStrike {
                    let hx = xOf(hs)

                    // Crosshair
                    Path { p in
                        p.move(to:    CGPoint(x: hx, y: 0))
                        p.addLine(to: CGPoint(x: hx, y: height))
                    }
                    .stroke(Color.white.opacity(0.25),
                            style: StrokeStyle(lineWidth: 0.75, dash: [2, 2]))

                    // Dots
                    Circle().fill(blue).frame(width: 5, height: 5)
                        .position(x: hx, y: yOf(hoverCallIV))
                    Circle().fill(purple).frame(width: 5, height: 5)
                        .position(x: hx, y: yOf(hoverPutIV))

                    // Tooltip
                    let strikeK   = Int((hs / 1_000).rounded())
                    let topDotY   = min(yOf(hoverCallIV), yOf(hoverPutIV))
                    let tipY: CGFloat = max(38, topDotY - 24)
                    let tipX: CGFloat = tipIsRight
                        ? hx + 6 + tipHalfW
                        : hx - 6 - tipHalfW

                    VStack(alignment: .leading, spacing: 3) {
                        Text("$\(strikeK)K")
                            .font(.system(size: 8, weight: .semibold))
                            .foregroundColor(OptionChainTheme.textSecondary)
                        HStack(spacing: 4) {
                            Circle().fill(blue).frame(width: 5, height: 5)
                            Text("Call")
                                .foregroundColor(OptionChainTheme.textSecondary.opacity(0.65))
                            Spacer(minLength: 4)
                            Text(String(format: "%.2f%%", hoverCallIV * 100))
                                .foregroundColor(blue)
                        }
                        .font(.system(size: 8, weight: .medium))
                        .frame(width: 88)
                        HStack(spacing: 4) {
                            Circle().fill(purple).frame(width: 5, height: 5)
                            Text("Put")
                                .foregroundColor(OptionChainTheme.textSecondary.opacity(0.65))
                            Spacer(minLength: 4)
                            Text(String(format: "%.2f%%", hoverPutIV * 100))
                                .foregroundColor(purple)
                        }
                        .font(.system(size: 8, weight: .medium))
                        .frame(width: 88)
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 5)
                    .background(Color(white: 0.10).opacity(0.95))
                    .clipShape(RoundedRectangle(cornerRadius: 4))
                    .position(x: tipX, y: tipY)
                }
            }
        )
    }

    // MARK: - Helpers

    private func interpolateIV(_ points: [SkewPoint], at strike: Double) -> Double? {
        guard points.count >= 2 else { return nil }
        if strike <= points.first!.strike { return points.first!.iv }
        if strike >= points.last!.strike  { return points.last!.iv  }
        for i in 0..<points.count - 1 {
            let lo = points[i], hi = points[i + 1]
            if strike >= lo.strike && strike <= hi.strike {
                let t = (strike - lo.strike) / (hi.strike - lo.strike)
                return lo.iv + t * (hi.iv - lo.iv)
            }
        }
        return nil
    }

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
}

// MARK: - Preview

#Preview {
    IVSkewCard()
        .frame(width: 640)
        .background(Color.black)
        .environment(\.colorScheme, .dark)
}
