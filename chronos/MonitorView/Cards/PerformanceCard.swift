//
//  PerformanceCard.swift
//  chronos
//

import SwiftUI
import Charts

// MARK: - Performance Card

struct PerformanceCard: View {

    private let metrics: [PerformanceMetric] = [
        PerformanceMetric(name: "Sharpe",         value: "2.14",   trend: [1.8, 1.9, 2.0, 1.85, 2.1, 2.05, 2.14]),
        PerformanceMetric(name: "Sortino",         value: "3.40",   trend: [2.8, 3.0, 3.1, 2.9,  3.2, 3.35, 3.40]),
        PerformanceMetric(name: "Profit Factor",   value: "2.30",   trend: [1.9, 2.1, 2.0, 2.2,  2.1, 2.25, 2.30]),
        PerformanceMetric(name: "Win Rate",        value: "68%",    trend: [62,  64,  65,  63,   66,  67,   68  ], valueColor: .blue),
        PerformanceMetric(name: "Win/Loss Ratio",  value: "1.74×",  trend: [1.4, 1.5, 1.6, 1.55, 1.65, 1.7, 1.74]),
        PerformanceMetric(name: "Expectancy",      value: "$48.20", trend: [32,  38,  40,  36,   42,  45,   48.2]),
        PerformanceMetric(name: "Avg Hold Time",   value: "2h 14m", trend: [1.5, 2.0, 1.8, 2.2,  2.1, 2.0,  2.23]),
        PerformanceMetric(name: "Recovery Factor", value: "3.20",   trend: [2.0, 2.4, 2.6, 2.5,  2.8, 3.0,  3.20]),
    ]

    var body: some View {
        CardContainer(title: "Performance") {
            VStack(spacing: 0) {
                ForEach(metrics.indices, id: \.self) { i in
                    MetricRow(metric: metrics[i])
                    if i < metrics.count - 1 {
                        Rectangle()
                            .fill(Color.white.opacity(0.07))
                            .frame(height: 1)
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 16)
            .padding(.top, 8)
        }
    }
}

// MARK: - Metric Row

private struct MetricRow: View {
    let metric: PerformanceMetric

    var body: some View {
        HStack(spacing: 12) {
            Text(metric.name)
                .font(.system(size: 11, weight: .regular))
                .foregroundColor(OptionChainTheme.textSecondary)
                .frame(maxWidth: .infinity, alignment: .leading)

            Text(metric.value)
                .font(.system(size: 11, weight: .medium))
                .foregroundColor(metric.valueColor)
                .frame(width: 60, alignment: .trailing)

            MiniSparkline(data: metric.trend)
                .frame(width: 72, height: 20)
        }
        .padding(.vertical, 6)
    }
}

// MARK: - Mini Sparkline

private struct MiniSparkline: View {
    let data: [Double]

    private var minVal: Double { data.min() ?? 0 }
    private var maxVal: Double { data.max() ?? 1 }
    private var isRising: Bool { (data.last ?? 0) >= (data.first ?? 0) }

    var body: some View {
        let color: Color = isRising ? OptionChainTheme.highlightGreen : OptionChainTheme.highlightRed

        Chart {
            ForEach(Array(data.enumerated()), id: \.offset) { i, val in
                AreaMark(
                    x: .value("Day", i),
                    yStart: .value("Min", minVal),
                    yEnd: .value("Val", val)
                )
                .foregroundStyle(LinearGradient(
                    colors: [color.opacity(0.25), color.opacity(0)],
                    startPoint: .top,
                    endPoint: .bottom
                ))
                LineMark(
                    x: .value("Day", i),
                    y: .value("Val", val)
                )
                .foregroundStyle(color)
                .lineStyle(StrokeStyle(lineWidth: 1.2))
            }
        }
        .chartXAxis(.hidden)
        .chartYAxis(.hidden)
        .chartLegend(.hidden)
        .chartYScale(domain: minVal...maxVal)
    }
}

// MARK: - Model

struct PerformanceMetric: Identifiable {
    let id = UUID()
    let name: String
    let value: String
    let trend: [Double]
    var valueColor: Color = OptionChainTheme.textPrimary
}
