//
//  RiskCard.swift
//  chronos
//

import SwiftUI
import Charts

// MARK: - Risk Card

struct RiskCard: View {

    var body: some View {
        CardContainer(title: "Risk Management") {
            HStack(alignment: .top, spacing: 0) {

                DrawdownSection()
                    .frame(maxWidth: .infinity)
                    .padding(16)

                sectionDivider

                ExposureSection()
                    .frame(maxWidth: .infinity)
                    .padding(16)

                sectionDivider

                ProjectedLossSection()
                    .frame(maxWidth: .infinity)
                    .padding(16)
            }
            .frame(maxHeight: .infinity, alignment: .top)
        }
        .frame(maxHeight: .infinity)
    }

    private var sectionDivider: some View {
        Rectangle()
            .fill(Color.white.opacity(0.07))
            .frame(width: 1)
    }
}

// MARK: - Section 1: Drawdown

private struct DDSample: Identifiable {
    let id = UUID()
    let time: Date
    let value: Double
}

private struct DrawdownSection: View {
    @State private var hoveredIndex: Int? = nil
    @State private var hoverX: CGFloat?  = nil

    private let ddHistory: [DDSample] = {
        let values: [Double] = [
            0.0, -0.05, -0.10, -0.08, -0.15, -0.20, -0.18, -0.25, -0.30,
            -0.45, -0.60, -0.55, -0.70, -0.80, -0.75, -0.90, -0.85, -0.70,
            -0.60, -0.50, -0.45, -0.40, -0.35, -0.38, -0.32, -0.30, -0.28,
            -0.30, -0.32, -0.30
        ]
        let now = Date()
        return values.enumerated().map { i, v in
            DDSample(time: now.addingTimeInterval(Double(i - values.count + 1) * 60), value: v)
        }
    }()

    private let maxDDLimit: Double = -1.0

    private func peakDD(upTo index: Int) -> Double {
        ddHistory.prefix(index + 1).map(\.value).min() ?? 0
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            RiskRow(label: "Max DD Limit",         value: "1.00%")
            RiskRow(label: "Current Drawdown",     value: "-0.30%")
            RiskRow(label: "Dist. to Liquidation", value: "6,000 pips", valueColor: .blue)
            RiskRow(label: "Dist. to Breakeven",   value: "320 pips",   valueColor: .blue)
            RiskRow(label: "Max DD (Session)",     value: "-0.90%")
            RiskRow(label: "1W Recovery Factor",   value: "1.20×")

            // Chart — no hover marks inside; crosshair drawn as overlay
            Chart {
                ForEach(ddHistory) { s in
                    AreaMark(
                        x: .value("T", s.time),
                        yStart: .value("zero", 0.0),
                        yEnd: .value("DD", s.value)
                    )
                    .foregroundStyle(LinearGradient(
                        colors: [OptionChainTheme.highlightGreen.opacity(0.05),
                                 OptionChainTheme.highlightGreen.opacity(0.35)],
                        startPoint: .top, endPoint: .bottom
                    ))
                }
                ForEach(ddHistory) { s in
                    LineMark(x: .value("T", s.time), y: .value("DD", s.value))
                        .foregroundStyle(OptionChainTheme.highlightGreen.opacity(0.8))
                        .lineStyle(StrokeStyle(lineWidth: 1))
                }
                RuleMark(y: .value("Max DD", maxDDLimit))
                    .foregroundStyle(OptionChainTheme.highlightGreen)
                    .lineStyle(StrokeStyle(lineWidth: 1, dash: [4, 3]))
                    .annotation(position: .top, alignment: .trailing) {
                        Text("limit").font(.system(size: 8))
                            .foregroundColor(OptionChainTheme.highlightGreen)
                    }
            }
            .chartXAxis(.hidden)
            .chartYAxis(.hidden)
            .chartLegend(.hidden)
            .chartYScale(domain: -1.15...0.05)
            .frame(maxWidth: .infinity)
            .frame(height: 54)
            .padding(.top, 8)
            // Thin crosshair drawn outside Chart so it never triggers a Chart redraw
            .overlay(alignment: .topLeading) {
                if let x = hoverX {
                    Rectangle()
                        .fill(.white.opacity(0.20))
                        .frame(width: 0.5)
                        .frame(maxHeight: .infinity)
                        .offset(x: x)
                        .allowsHitTesting(false)
                }
            }
            .overlay {
                if let idx = hoveredIndex, let x = hoverX {
                    GeometryReader { geo in
                        let tipW: CGFloat = 108
                        let gap:  CGFloat = 8
                        let tx = x + gap + tipW > geo.size.width ? x - gap - tipW : x + gap
                        DDTooltip(
                            time:   ddHistory[idx].time,
                            dd:     ddHistory[idx].value,
                            peakDD: peakDD(upTo: idx)
                        )
                        .frame(width: tipW)
                        .offset(x: max(0, tx), y: 10)
                    }
                    .allowsHitTesting(false)
                }
            }
            .chartOverlay { proxy in
                GeometryReader { _ in
                    Rectangle().fill(.clear).contentShape(Rectangle())
                        .onContinuousHover { phase in
                            switch phase {
                            case .active(let loc):
                                hoverX = loc.x
                                // Only update index when proxy returns a valid date — never clear mid-move
                                if let date: Date = proxy.value(atX: loc.x, as: Date.self) {
                                    hoveredIndex = ddHistory.enumerated().min {
                                        abs($0.element.time.timeIntervalSince(date)) <
                                        abs($1.element.time.timeIntervalSince(date))
                                    }?.offset
                                }
                            case .ended:
                                hoverX      = nil
                                hoveredIndex = nil
                            }
                        }
                }
            }
        }
    }
}

// MARK: - DD Tooltip

private struct DDTooltip: View {
    let time: Date
    let dd: Double
    let peakDD: Double

    private static let fmt: DateFormatter = {
        let f = DateFormatter(); f.dateFormat = "HH:mm"; return f
    }()

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(Self.fmt.string(from: time))
                .font(.system(size: 10, weight: .semibold))
                .foregroundColor(.white)
            Rectangle().fill(Color.white.opacity(0.07)).frame(height: 0.5)
            tipRow("DD",   String(format: "%.2f%%", dd),     color: OptionChainTheme.highlightGreen)
            tipRow("Peak", String(format: "%.2f%%", peakDD), color: OptionChainTheme.textSecondary)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .background(Color(white: 0.04).opacity(0.88))
        .overlay(RoundedRectangle(cornerRadius: 4).stroke(.white.opacity(0.08), lineWidth: 0.5))
        .cornerRadius(4)
    }

    private func tipRow(_ label: String, _ value: String, color: Color) -> some View {
        HStack {
            Text(label)
                .font(.system(size: 10))
                .foregroundColor(OptionChainTheme.textSecondary)
            Spacer(minLength: 16)
            Text(value)
                .font(.system(size: 10, weight: .medium))
                .foregroundColor(color)
        }
    }
}

// MARK: - Section 2: Exposure

private struct ExposureSection: View {
    private let marginFraction: Double = 0.03

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            RiskRow(label: "Margin Utilisation", value: "3.00%", valueColor: .blue)

            Rectangle()
                .fill(Color.white.opacity(0.07))
                .frame(height: 8)
                .overlay(alignment: .leading) {
                    GeometryReader { geo in
                        Rectangle()
                            .fill(LinearGradient(
                                colors: [OptionChainTheme.highlightGreen.opacity(0.4),
                                         OptionChainTheme.highlightGreen],
                                startPoint: .leading, endPoint: .trailing
                            ))
                            .frame(width: geo.size.width * marginFraction, height: 8)
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: 2))
                .padding(.bottom, 6)

            RiskRow(label: "Gross Notional",     value: "$42,000")
            RiskRow(label: "Net Exposure",       value: "$1,840")
            RiskRow(label: "Leverage",           value: "200×")
            RiskRow(label: "Implied Volatility", value: "72.4%")
            RiskRow(label: "Realised Vol",       value: "58.1%")
            RiskRow(label: "Max DTE",            value: "14d")
            RiskRow(label: "VaR (95%)",          value: "-$820")
        }
    }
}

// MARK: - Section 3: Projected Loss (scatter chart)

private struct ScenarioPoint: Identifiable {
    let id = UUID()
    let label: String
    let prob: Double
    let loss: Double
    let color: Color
}

private struct ProjectedLossSection: View {
    @State private var hoveredScenario: ScenarioPoint? = nil
    @State private var hoverX: CGFloat? = nil
    @State private var hoverY: CGFloat? = nil

    private let scenarios: [ScenarioPoint] = [
        ScenarioPoint(label: "Optimistic",   prob: 25, loss: -1.0, color: .cyan),
        ScenarioPoint(label: "Normal",       prob: 30, loss: -2.0, color: Color(white: 0.60)),
        ScenarioPoint(label: "Conservative", prob: 40, loss: -5.0, color: Color(red: 0.76, green: 0.50, blue: 0.88)),
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Projected Losses")
                .font(.system(size: 11, weight: .regular))
                .foregroundColor(OptionChainTheme.textSecondary)
                .frame(maxWidth: .infinity, alignment: .center)
                .padding(.top, 6)
                .padding(.bottom, 12)

            Chart {
                ForEach(scenarios) { s in
                    LineMark(
                        x: .value("Probability", s.prob),
                        y: .value("Loss", s.loss)
                    )
                    .foregroundStyle(Color.white.opacity(0.10))
                    .lineStyle(StrokeStyle(lineWidth: 1))
                }
                ForEach(scenarios) { s in
                    PointMark(
                        x: .value("Probability", s.prob),
                        y: .value("Loss", s.loss)
                    )
                    .foregroundStyle(s.color)
                    .symbolSize(hoveredScenario?.id == s.id ? 90 : 50)
                    .annotation(position: .top, spacing: 5) {
                        VStack(spacing: 2) {
                            Text(s.label)
                                .font(.system(size: 11, weight: .medium))
                                .foregroundColor(s.color)
                            Text(String(format: "%.1f%% (%.0f%%)", s.loss, s.prob))
                                .font(.system(size: 11))
                                .foregroundColor(OptionChainTheme.textSecondary)
                        }
                    }
                }
            }
            .chartXScale(domain: 20...45)
            .chartYScale(domain: -6.5...0.5)
            .chartXAxis {
                AxisMarks(values: [25.0, 30.0, 40.0]) { value in
                    AxisValueLabel {
                        if let v = value.as(Double.self) {
                            Text("\(Int(v))%").font(.system(size: 9))
                                .foregroundColor(OptionChainTheme.textSecondary)
                        }
                    }
                    AxisGridLine().foregroundStyle(Color.white.opacity(0.07))
                    AxisTick().foregroundStyle(Color.white.opacity(0.07))
                }
            }
            .chartYAxis {
                AxisMarks(values: [-1.0, -2.0, -5.0]) { value in
                    AxisValueLabel {
                        if let v = value.as(Double.self) {
                            Text(String(format: "%.0f%%", v)).font(.system(size: 9))
                                .foregroundColor(OptionChainTheme.textSecondary)
                        }
                    }
                    AxisGridLine().foregroundStyle(Color.white.opacity(0.07))
                    AxisTick().foregroundStyle(Color.white.opacity(0.07))
                }
            }
            .chartLegend(.hidden)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .overlay {
                if let s = hoveredScenario, let x = hoverX, let y = hoverY {
                    GeometryReader { geo in
                        let tipW: CGFloat = 96
                        let gap:  CGFloat = 8
                        let tx = x + gap + tipW > geo.size.width ? x - gap - tipW : x + gap
                        let ty = max(4, min(geo.size.height - 44, y - 20))
                        Text(String(format: "%.1f%%  (%.0f%%)", s.loss, s.prob))
                            .font(.system(size: 10, weight: .medium))
                            .foregroundColor(s.color)
                            .padding(.horizontal, 7)
                            .padding(.vertical, 5)
                            .background(Color(white: 0.04).opacity(0.88))
                            .overlay(RoundedRectangle(cornerRadius: 4)
                                .stroke(s.color.opacity(0.25), lineWidth: 0.5))
                            .cornerRadius(4)
                            .offset(x: max(0, tx), y: ty)
                    }
                    .allowsHitTesting(false)
                }
            }
            .chartOverlay { proxy in
                GeometryReader { _ in
                    Rectangle().fill(.clear).contentShape(Rectangle())
                        .onContinuousHover { phase in
                            switch phase {
                            case .active(let loc):
                                hoverX = loc.x
                                hoverY = loc.y
                                if let prob: Double = proxy.value(atX: loc.x, as: Double.self) {
                                    hoveredScenario = scenarios.min {
                                        abs($0.prob - prob) < abs($1.prob - prob)
                                    }
                                }
                            case .ended:
                                hoverX          = nil
                                hoverY          = nil
                                hoveredScenario = nil
                            }
                        }
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - Shared Risk Row

private struct RiskRow: View {
    let label: String
    let value: String
    var valueColor: Color = OptionChainTheme.textPrimary

    var body: some View {
        HStack(spacing: 6) {
            Text(label)
                .font(.system(size: 11, weight: .regular))
                .foregroundColor(OptionChainTheme.textSecondary)
            Spacer()
            Text(value)
                .font(.system(size: 11, weight: .medium))
                .foregroundColor(valueColor)
        }
        .padding(.vertical, 6)
    }
}
