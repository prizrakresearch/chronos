//
//  AccountCard.swift
//  chronos
//

import SwiftUI
import Charts

// MARK: - Account Card

struct AccountCard: View {
    var body: some View {
        CardContainer(title: "Account Value") {
            VStack(spacing: 0) {

                AccountColumnHeader()

                rowDivider

                AccountRow(currency: "INR", value: "₹85,42,000",
                           d1: "+1.2%", w1: "+4.5%", m1: "+12.3%")

                rowDivider

                AccountRow(currency: "USD", value: "$102,500",
                           d1: "+1.2%", w1: "+4.5%", m1: "+12.3%")

                rowDivider

                AccountChart()
                    .padding(.top, 10)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .zIndex(999)
            }
            .padding(16)
        }
    }

    private var rowDivider: some View {
        Rectangle().fill(Color.white.opacity(0.07)).frame(height: 1)
    }
}

// MARK: - Column Header

private struct AccountColumnHeader: View {
    var body: some View {
        HStack(spacing: 0) {
            Spacer()
            columnLabel("1D")
            columnLabel("1W")
            columnLabel("1M")
        }
        .padding(.vertical, 6)
    }

    private func columnLabel(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 9, weight: .semibold))
            .foregroundColor(OptionChainTheme.textSecondary)
            .tracking(0.5)
            .frame(width: 44, alignment: .trailing)
    }
}

// MARK: - Account Row

private struct AccountRow: View {
    let currency: String
    let value: String
    let d1: String, w1: String, m1: String

    var body: some View {
        HStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 2) {
                Text(currency)
                    .font(.system(size: 9, weight: .semibold))
                    .foregroundColor(OptionChainTheme.textSecondary)
                    .tracking(0.5)
                Text(value)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(OptionChainTheme.textPrimary)
            }
            Spacer()
            changeCell(d1); changeCell(w1); changeCell(m1)
        }
        .padding(.vertical, 8)
    }

    private func changeCell(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 11, weight: .medium))
            .foregroundColor(text.hasPrefix("+") ? OptionChainTheme.highlightGreen : OptionChainTheme.highlightRed)
            .frame(width: 44, alignment: .trailing)
    }
}

// MARK: - Account Chart

private struct DailyClose: Identifiable {
    let id = UUID()
    let day: String
    let value: Double           // closing capital
    let trades: Int
    let openingCapital: Double
    var pnl: Double { value - openingCapital }
}

private struct AccountChart: View {
    @State private var hoveredIndex: Int? = nil
    @State private var hoverX: CGFloat?  = nil

    private let closes: [DailyClose] = [
        DailyClose(day: "Mon", value:  98_200, trades:  8, openingCapital:  97_000),
        DailyClose(day: "Tue", value:  99_800, trades: 11, openingCapital:  98_200),
        DailyClose(day: "Wed", value:  97_500, trades:  6, openingCapital:  99_800),
        DailyClose(day: "Thu", value: 101_200, trades: 14, openingCapital:  97_500),
        DailyClose(day: "Fri", value: 100_400, trades:  9, openingCapital: 101_200),
        DailyClose(day: "Sat", value: 103_100, trades: 13, openingCapital: 100_400),
        DailyClose(day: "Sun", value: 102_500, trades:  7, openingCapital: 103_100),
    ]

    private var median: Double {
        let s = closes.map(\.value).sorted(); return s[s.count / 2]
    }
    private var minVal: Double { closes.map(\.value).min()! * 0.998 }
    private var maxVal: Double { closes.map(\.value).max()! * 1.002 }
    private func fmt(_ v: Double) -> String { String(format: "%.1fk", v / 1_000) }

    var body: some View {
        Chart {
            ForEach(closes) { c in
                AreaMark(
                    x: .value("Day", c.day),
                    yStart: .value("Base", minVal),
                    yEnd: .value("Value", c.value)
                )
                .foregroundStyle(LinearGradient(
                    colors: [OptionChainTheme.highlightGreen.opacity(0.25),
                             OptionChainTheme.highlightGreen.opacity(0.0)],
                    startPoint: .top, endPoint: .bottom
                ))
            }
            ForEach(closes) { c in
                LineMark(x: .value("Day", c.day), y: .value("Value", c.value))
                    .foregroundStyle(OptionChainTheme.highlightGreen)
                    .lineStyle(StrokeStyle(lineWidth: 1.5))
            }
            ForEach(closes) { c in
                PointMark(x: .value("Day", c.day), y: .value("Value", c.value))
                    .foregroundStyle(OptionChainTheme.highlightGreen)
                    .symbolSize(18)
            }
            RuleMark(y: .value("Median", median))
                .foregroundStyle(OptionChainTheme.textSecondary)
                .lineStyle(StrokeStyle(lineWidth: 1, dash: [4, 3]))
                .annotation(position: .top, alignment: .trailing) {
                    Text("Median").font(.system(size: 8))
                        .foregroundColor(OptionChainTheme.textSecondary)
                }
        }
        .chartXAxis {
            AxisMarks { value in
                AxisValueLabel {
                    if let v = value.as(String.self) {
                        Text(v).font(.system(size: 9))
                            .foregroundColor(OptionChainTheme.textSecondary)
                    }
                }
                AxisGridLine().foregroundStyle(Color.white.opacity(0.07))
            }
        }
        .chartYAxis(.hidden)
        .chartYScale(domain: minVal...maxVal)
        .chartLegend(.hidden)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        // Crosshair
        .overlay(alignment: .topLeading) {
            if let x = hoverX {
                Rectangle()
                    .fill(.white.opacity(0.18))
                    .frame(width: 0.5)
                    .frame(maxHeight: .infinity)
                    .offset(x: x)
                    .allowsHitTesting(false)
            }
        }
        .overlay {
            if let idx = hoveredIndex, let x = hoverX {
                GeometryReader { geo in
                    let tipW: CGFloat = 120
                    let gap:  CGFloat = 8
                    let tx = x + gap + tipW > geo.size.width ? x - gap - tipW : x + gap
                    AccountTooltip(data: closes[idx])
                        .frame(width: tipW)
                        .offset(x: max(0, tx), y: 4)
                }
                .allowsHitTesting(false)
            }
        }
        .chartOverlay { proxy in
            GeometryReader { geo in
                Rectangle().fill(.clear).contentShape(Rectangle())
                    .onContinuousHover { phase in
                        switch phase {
                        case .active(let loc):
                            hoverX = loc.x
                            let itemW = geo.size.width / CGFloat(closes.count)
                            hoveredIndex = max(0, min(closes.count - 1, Int(loc.x / itemW)))
                        case .ended:
                            hoverX       = nil
                            hoveredIndex = nil
                        }
                    }
            }
        }
    }
}

// MARK: - Account Tooltip

private struct AccountTooltip: View {
    let data: DailyClose
    private func fmt(_ v: Double) -> String { String(format: "%.1fk", v / 1_000) }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(data.day)
                .font(.system(size: 10, weight: .semibold))
                .foregroundColor(.white)
            Rectangle().fill(Color.white.opacity(0.07)).frame(height: 0.5)
            tipRow("Trades", "\(data.trades)",         color: OptionChainTheme.textPrimary)
            tipRow("Open",   fmt(data.openingCapital), color: OptionChainTheme.textPrimary)
            tipRow("Close",  fmt(data.value),          color: OptionChainTheme.textPrimary)
            tipRow("P&L",    (data.pnl >= 0 ? "+" : "") + fmt(data.pnl),
                   color: data.pnl >= 0 ? OptionChainTheme.highlightGreen : Color(red: 0.76, green: 0.50, blue: 0.88))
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
