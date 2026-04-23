//
//  GreeksCard.swift
//  chronos
//

import SwiftUI
import Charts

// MARK: - Greeks Card

struct GreeksCard: View {

    private let rows: [GreekRowData] = [
        GreekRowData(name: "Delta",     symbol: "Δ", current: "+0.04",  limit: "±0.20",  median: "+0.01", currentColor: .blue),
        GreekRowData(name: "Gamma",     symbol: "Γ", current: "-0.12",  limit: "-0.50",  median: "-0.08", currentColor: .blue),
        GreekRowData(name: "Theta",     symbol: "Θ", current: "+$45.2", limit: "—",      median: "+$38"),
        GreekRowData(name: "Vega",      symbol: "ν", current: "-$120",  limit: "-$500",  median: "-$90"),
        GreekRowData(name: "Rho",       symbol: "ρ", current: "—",      limit: "—",      median: "—"),
        GreekRowData(name: "Θ/V Ratio", symbol: "",  current: "0.38",   limit: "—",      median: "0.42"),
    ]

    private let greeksHistory: [GreeksSample] = {
        let deltas: [Double] = [0.03,  0.04,  0.03,  0.05,  0.04,  0.06,  0.05,  0.04,  0.06,  0.05,
                                0.04,  0.05,  0.07,  0.06,  0.05,  0.06,  0.04,  0.05,  0.06,  0.07,
                                0.05,  0.04,  0.06,  0.05,  0.07,  0.06,  0.05,  0.04,  0.05,  0.04]
        let gammas: [Double] = [-0.10, -0.11, -0.10, -0.12, -0.11, -0.13, -0.12, -0.11, -0.13, -0.14,
                                -0.12, -0.13, -0.15, -0.14, -0.13, -0.14, -0.12, -0.13, -0.14, -0.15,
                                -0.13, -0.12, -0.14, -0.13, -0.15, -0.14, -0.13, -0.12, -0.13, -0.12]
        let thetas: [Double] = [44.0,  44.5,  43.8,  45.2,  44.8,  46.1,  45.5,  44.9,  46.3,  45.8,
                                44.6,  45.1,  47.0,  46.2,  45.4,  46.5,  44.7,  45.3,  46.1,  47.2,
                                45.5,  44.3,  46.0,  45.2,  47.1,  46.3,  45.1,  44.0,  45.0,  44.2]
        let vegas:  [Double] = [-118,  -120,  -117,  -122,  -119,  -124,  -121,  -118,  -125,  -122,
                                -119,  -121,  -127,  -124,  -120,  -123,  -118,  -121,  -124,  -128,
                                -122,  -117,  -123,  -120,  -127,  -124,  -121,  -117,  -121,  -118]
        let now = Date()
        return (0..<30).map { i in
            GreeksSample(
                time:  now.addingTimeInterval(Double(i - 30 + 1) * 10),
                delta: deltas[i], gamma: gammas[i],
                theta: thetas[i], vega:  vegas[i]
            )
        }
    }()

    var body: some View {
        CardContainer(title: "Greeks") {
            VStack(spacing: 0) {

                GreeksHero(greeksHistory: greeksHistory)
                    .zIndex(999)

                GreeksColumnHeader()
                rowDivider
                ForEach(rows.indices, id: \.self) { i in
                    GreekRow(data: rows[i])
                    if i < rows.count - 1 { rowDivider }
                }
            }
            .padding(16)
        }
    }

    private var rowDivider: some View {
        Rectangle().fill(Color.white.opacity(0.07)).frame(height: 1)
    }
}

// MARK: - Greeks Hero

private struct GreeksHero: View {
    let greeksHistory: [GreeksSample]
    @State private var hoveredIndex: Int? = nil
    @State private var hoverX: CGFloat?  = nil

    var body: some View {
        let minVal = greeksHistory.map(\.gamma).min() ?? 0
        let maxVal = greeksHistory.map(\.gamma).max() ?? 1

        Chart {
            ForEach(greeksHistory) { s in
                AreaMark(
                    x: .value("T", s.time),
                    yStart: .value("bottom", minVal),
                    yEnd: .value("V", s.gamma)
                )
                .foregroundStyle(LinearGradient(
                    colors: [OptionChainTheme.highlightGreen.opacity(0.25),
                             OptionChainTheme.highlightGreen.opacity(0)],
                    startPoint: .top, endPoint: .bottom
                ))
                LineMark(x: .value("T", s.time), y: .value("V", s.gamma))
                    .foregroundStyle(OptionChainTheme.highlightGreen)
                    .lineStyle(StrokeStyle(lineWidth: 1.5))
            }
        }
        .chartXAxis(.hidden)
        .chartYAxis(.hidden)
        .chartLegend(.hidden)
        .chartYScale(domain: minVal...maxVal)
        .frame(maxWidth: .infinity)
        .frame(height: 50)
        .padding(.bottom, 12)
        // Crosshair — lightweight overlay, never forces Chart redraw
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
                    let tipW: CGFloat = 132
                    let gap:  CGFloat = 8
                    let tx = x + gap + tipW > geo.size.width ? x - gap - tipW : x + gap
                    GreeksTooltip(sample: greeksHistory[idx])
                        .frame(width: tipW)
                        .offset(x: max(0, tx), y: 2)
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
                            if let date: Date = proxy.value(atX: loc.x, as: Date.self) {
                                hoveredIndex = greeksHistory.enumerated().min {
                                    abs($0.element.time.timeIntervalSince(date)) <
                                    abs($1.element.time.timeIntervalSince(date))
                                }?.offset
                            }
                        case .ended:
                            hoverX       = nil
                            hoveredIndex = nil
                        }
                    }
            }
        }
    }
}

// MARK: - Greeks Tooltip

private struct GreeksTooltip: View {
    let sample: GreeksSample

    private static let fmt: DateFormatter = {
        let f = DateFormatter(); f.dateFormat = "HH:mm:ss"; return f
    }()

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(Self.fmt.string(from: sample.time))
                .font(.system(size: 10, weight: .semibold))
                .foregroundColor(.white)
            Rectangle().fill(Color.white.opacity(0.07)).frame(height: 0.5)
            tipRow("Δ", String(format: "%+.2f",  sample.delta))
            tipRow("Γ", String(format: "%+.2f",  sample.gamma))
            tipRow("Θ", String(format: "+$%.1f", sample.theta))
            tipRow("ν", String(format: "$%.0f",  sample.vega))
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .background(Color(white: 0.04).opacity(0.88))
        .overlay(RoundedRectangle(cornerRadius: 4).stroke(.white.opacity(0.08), lineWidth: 0.5))
        .cornerRadius(4)
    }

    private func tipRow(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label)
                .font(.system(size: 10))
                .foregroundColor(OptionChainTheme.textSecondary)
            Spacer(minLength: 16)
            Text(value)
                .font(.system(size: 10, weight: .medium))
                .foregroundColor(OptionChainTheme.textPrimary)
        }
    }
}

// MARK: - Column Header

private struct GreeksColumnHeader: View {
    var body: some View {
        HStack(spacing: 0) {
            Spacer()
            columnLabel("Current")
            columnLabel("Limit")
            columnLabel("Median")
        }
        .padding(.vertical, 6)
    }

    private func columnLabel(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 9, weight: .semibold))
            .foregroundColor(OptionChainTheme.textSecondary)
            .tracking(0.5)
            .frame(width: 64, alignment: .trailing)
    }
}

// MARK: - Greek Row

private struct GreekRow: View {
    let data: GreekRowData

    var body: some View {
        HStack(spacing: 0) {
            HStack(spacing: 5) {
                Text(data.name)
                    .font(.system(size: 11, weight: .regular))
                    .foregroundColor(OptionChainTheme.textSecondary)
                if !data.symbol.isEmpty {
                    Text("(\(data.symbol))")
                        .font(.system(size: 11, weight: .regular))
                        .foregroundColor(OptionChainTheme.textSecondary)
                }
            }
            .padding(.vertical, 6)
            Spacer()
            cell(data.current, color: data.currentColor)
            cell(data.limit,  dim: data.limit  == "—")
            cell(data.median, dim: data.median == "—")
        }
    }

    private func cell(_ value: String, dim: Bool = false, color: Color? = nil) -> some View {
        Text(value)
            .font(.system(size: 11, weight: .medium))
            .foregroundColor(dim ? OptionChainTheme.textSecondary : (color ?? OptionChainTheme.textPrimary))
            .padding(.vertical, 6)
            .frame(width: 64, alignment: .trailing)
    }
}

// MARK: - Models

struct GreekRowData: Identifiable {
    let id = UUID()
    let name: String
    let symbol: String
    let current: String
    let limit: String
    let median: String
    var currentColor: Color = OptionChainTheme.textPrimary
}

struct GreeksSample: Identifiable {
    let id = UUID()
    let time: Date
    let delta: Double
    let gamma: Double
    let theta: Double
    let vega: Double
}

typealias GammaSample = GreeksSample
