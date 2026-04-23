//
//  TradeHistoryCard.swift
//  chronos
//

import SwiftUI

// MARK: - Model

private struct TradeRecord: Identifiable {
    let id = UUID()
    let tradeId:  String
    let date:     String
    let time:     String
    let type:     String
    let legs:     Int
    let premium:  Double
    let pnl:      Double
    let maxDD:    Double
    let medDD:    Double
    let duration: String
    let isWin:    Bool
}

// MARK: - Column percentages  (must sum to 100)

private enum ThColPct {
    static let tradeId:  Double = 15
    static let date:     Double = 10
    static let time:     Double = 7
    static let strategy: Double = 15
    static let legs:     Double = 4
    static let premium:  Double = 8
    static let pnl:      Double = 8
    static let maxDD:    Double = 8
    static let medDD:    Double = 8
    static let duration: Double = 9
    static let outcome:  Double = 6
    // total: 100
}

private struct ThColWidths {
    let tradeId, date, time, strategy, legs, premium, pnl, maxDD, medDD, duration, outcome: CGFloat

    init(totalWidth: CGFloat) {
        let w = totalWidth / 100
        tradeId  = CGFloat(ThColPct.tradeId)  * w
        date     = CGFloat(ThColPct.date)     * w
        time     = CGFloat(ThColPct.time)     * w
        strategy = CGFloat(ThColPct.strategy) * w
        legs     = CGFloat(ThColPct.legs)     * w
        premium  = CGFloat(ThColPct.premium)  * w
        pnl      = CGFloat(ThColPct.pnl)      * w
        maxDD    = CGFloat(ThColPct.maxDD)    * w
        medDD    = CGFloat(ThColPct.medDD)    * w
        duration = CGFloat(ThColPct.duration) * w
        outcome  = CGFloat(ThColPct.outcome)  * w
    }
}

// MARK: - Card

struct TradeHistoryCard: View {
    private let trades: [TradeRecord] = [
        TradeRecord(tradeId: "T8-AUR001-210426", date: "2024-04-26", time: "10:32", type: "Systematic / Aurora 0.0.1", legs: 4, premium:  2340, pnl:  295, maxDD:  -8.2, medDD:  -3.1, duration: "3d 2h",  isWin: true),
        TradeRecord(tradeId: "T7-AUR001-210426", date: "2024-04-25", time: "09:00", type: "Systematic / Aurora 0.0.1", legs: 2, premium: -1860, pnl: -180, maxDD: -22.5, medDD: -11.3, duration: "1d 6h",  isWin: false),
        TradeRecord(tradeId: "T6-AUR001-200426", date: "2024-04-24", time: "16:15", type: "Systematic / Aurora 0.0.1", legs: 2, premium:   920, pnl:  420, maxDD:  -5.1, medDD:  -2.8, duration: "4d 1h",  isWin: true),
        TradeRecord(tradeId: "T5-AUR001-200426", date: "2024-04-23", time: "13:24", type: "Systematic / Aurora 0.0.1", legs: 1, premium:   620, pnl:  155, maxDD: -12.7, medDD:  -6.4, duration: "2d 8h",  isWin: true),
        TradeRecord(tradeId: "T4-AUR001-190426", date: "2024-04-22", time: "09:38", type: "Systematic / Aurora 0.0.1", legs: 4, premium:  1950, pnl: -340, maxDD: -31.2, medDD: -15.8, duration: "5d 3h",  isWin: false),
        TradeRecord(tradeId: "T3-AUR001-190426", date: "2024-04-21", time: "17:45", type: "Systematic / Aurora 0.0.1", legs: 2, premium:  -480, pnl:  210, maxDD:  -7.4, medDD:  -3.2, duration: "1d 14h", isWin: true),
        TradeRecord(tradeId: "T2-AUR001-190426", date: "2024-04-20", time: "11:22", type: "Systematic / Aurora 0.0.1", legs: 2, premium:  1740, pnl:  680, maxDD:  -4.8, medDD:  -2.1, duration: "6d 2h",  isWin: true),
        TradeRecord(tradeId: "T1-AUR001-190426", date: "2024-04-19", time: "14:07", type: "Discretionary / U001-AH",      legs: 1, premium:   840, pnl: -125, maxDD: -18.9, medDD:  -9.5, duration: "3d 5h",  isWin: false),
    ]

    var body: some View {
        CardContainer(title: "Trade History", headerPadding: 16) {
            GeometryReader { geo in
                let cols = ThColWidths(totalWidth: geo.size.width)
                VStack(alignment: .leading, spacing: 0) {
                    TradeHistoryHeader(cols: cols)
                    Rectangle().fill(Color.white.opacity(0.12)).frame(height: 1)
                    ForEach(trades) { trade in
                        TradeHistoryRow(data: trade, cols: cols)
                        Rectangle().fill(Color.white.opacity(0.05)).frame(height: 1)
                    }
                    TradeHistorySummaryRow(trades: trades, cols: cols)
                }
                .padding(.bottom, 8)
                
            }.padding(.horizontal, 16)
        }
    }
}

// MARK: - Header

private struct TradeHistoryHeader: View {
    let cols: ThColWidths

    var body: some View {
        HStack(spacing: 0) {
            thHdr("Trade ID",  cols.tradeId,  .leading)
            thHdr("Date",      cols.date,     .center)
            thHdr("Time",      cols.time,     .center)
            thHdr("Strategy",  cols.strategy, .leading)
            thHdr("Legs",      cols.legs,     .center)
            thHdr("Premium",   cols.premium,  .trailing)
            thHdr("Net P&L",   cols.pnl,      .trailing)
            thHdr("Max DD",    cols.maxDD,    .trailing)
            thHdr("Med DD",    cols.medDD,    .trailing)
            thHdr("Duration",  cols.duration, .center)
            thHdr("Outcome",   cols.outcome,  .center, divider: false)
        }
        .padding(.vertical, 7)
    }

    private func thHdr(_ text: String, _ w: CGFloat, _ align: Alignment, divider: Bool = true) -> some View {
        Text(text)
            .font(.system(size: 10, weight: .semibold))
            .foregroundColor(OptionChainTheme.textSecondary)
            .frame(width: w, alignment: align)
            .thColDivider(divider)
    }
}

// MARK: - Data Row

private struct TradeHistoryRow: View {
    let data: TradeRecord
    let cols: ThColWidths
    @State private var isHovered: Bool = false

    private let purple = Color(red: 0.76, green: 0.50, blue: 0.88)

    private func premiumText(_ val: Double) -> String {
        let abs = Swift.abs(Int(val))
        let formatted = abs >= 1_000
            ? String(format: "%d,%03d", abs / 1_000, abs % 1_000)
            : "\(abs)"
        return val >= 0 ? "+$\(formatted)" : "-$\(formatted)"
    }

    var body: some View {
        HStack(spacing: 0) {
            Text(data.tradeId)
                .font(.system(size: 10))
                .foregroundColor(OptionChainTheme.textSecondary)
                .frame(width: cols.tradeId, alignment: .leading)
                .thColDivider()

            Text(data.date)
                .font(.system(size: 10))
                .foregroundColor(OptionChainTheme.textPrimary)
                .frame(width: cols.date, alignment: .center)
                .thColDivider()

            Text(data.time)
                .font(.system(size: 10))
                .foregroundColor(OptionChainTheme.textPrimary)
                .frame(width: cols.time, alignment: .center)
                .thColDivider()

            Text(data.type)
                .font(.system(size: 10))
                .foregroundColor(OptionChainTheme.textPrimary)
                .frame(width: cols.strategy, alignment: .leading)
                .thColDivider()

            Text("\(data.legs)")
                .font(.system(size: 10))
                .foregroundColor(OptionChainTheme.textPrimary)
                .frame(width: cols.legs, alignment: .center)
                .thColDivider()

            Text(premiumText(data.premium))
                .font(.system(size: 10))
                .foregroundColor(.white.opacity(0.75))
                .frame(width: cols.premium, alignment: .trailing)
                .thColDivider()

            Text(premiumText(data.pnl))
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(data.pnl >= 0 ? OptionChainTheme.highlightGreen : purple)
                .frame(width: cols.pnl, alignment: .trailing)
                .thColDivider()

            Text(String(format: "%.1f%%", data.maxDD))
                .font(.system(size: 10))
                .foregroundColor(.white.opacity(0.75))
                .frame(width: cols.maxDD, alignment: .trailing)
                .thColDivider()

            Text(String(format: "%.1f%%", data.medDD))
                .font(.system(size: 10))
                .foregroundColor(.white.opacity(0.75))
                .frame(width: cols.medDD, alignment: .trailing)
                .thColDivider()

            Text(data.duration)
                .font(.system(size: 10))
                .foregroundColor(OptionChainTheme.textPrimary)
                .frame(width: cols.duration, alignment: .center)
                .thColDivider()

            outcomeBadge(isWin: data.isWin)
                .frame(width: cols.outcome, alignment: .center)
        }
        .padding(.vertical, 5)
        .background(isHovered ? Color.white.opacity(0.04) : Color.clear)
        .onHover { isHovered = $0 }
    }

    private func outcomeBadge(isWin: Bool) -> some View {
        let bg   = isWin ? OptionChainTheme.highlightGreen.opacity(0.15) : purple.opacity(0.15)
        let fg   = isWin ? OptionChainTheme.highlightGreen : purple
        let text = isWin ? "WIN" : "LOSS"
        return Text(text)
            .font(.system(size: 9, weight: .bold))
            .foregroundColor(fg)
            .frame(width: 36, height: 16, alignment: .center)
            .background(RoundedRectangle(cornerRadius: 3).fill(bg))
    }
}

// MARK: - Summary Row

private struct TradeHistorySummaryRow: View {
    let trades: [TradeRecord]
    let cols:   ThColWidths

    private let purple = Color(red: 0.76, green: 0.50, blue: 0.88)

    private var winCount:    Int    { trades.filter(\.isWin).count }
    private var winRate:     Double { trades.isEmpty ? 0 : Double(winCount) / Double(trades.count) * 100 }
    private var totalPrem:   Double { trades.map(\.premium).reduce(0, +) }
    private var totalPnl:    Double { trades.map(\.pnl).reduce(0, +) }
    private var avgMaxDD:    Double { trades.isEmpty ? 0 : trades.map(\.maxDD).reduce(0, +) / Double(trades.count) }
    private var avgMedDD:    Double { trades.isEmpty ? 0 : trades.map(\.medDD).reduce(0, +) / Double(trades.count) }

    private func premText(_ val: Double) -> String {
        let abs = Swift.abs(Int(val))
        let formatted = abs >= 1_000
            ? String(format: "%d,%03d", abs / 1_000, abs % 1_000)
            : "\(abs)"
        return val >= 0 ? "+$\(formatted)" : "-$\(formatted)"
    }

    var body: some View {
        HStack(spacing: 0) {
            Text("Summary")
                .font(.system(size: 10, weight: .semibold))
                .foregroundColor(OptionChainTheme.textSecondary)
                .frame(width: cols.tradeId, alignment: .leading)
                .thColDivider()

            Text("-")
                .font(.system(size: 10))
                .foregroundColor(OptionChainTheme.textPrimary)
                .frame(width: cols.date, alignment: .center)
                .thColDivider()

            Text("-")
                .font(.system(size: 10))
                .foregroundColor(OptionChainTheme.textPrimary)
                .frame(width: cols.time, alignment: .center)
                .thColDivider()

            Text(String(format: "%.1f%% WR", winRate))
                .font(.system(size: 10))
                .foregroundColor(OptionChainTheme.textPrimary)
                .frame(width: cols.strategy + cols.legs, alignment: .leading)
                .thColDivider()

            Text(premText(totalPrem))
                .font(.system(size: 10))
                .foregroundColor(totalPrem >= 0 ? OptionChainTheme.highlightGreen : purple)
                .frame(width: cols.premium, alignment: .trailing)
                .thColDivider()

            Text(premText(totalPnl))
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(totalPnl >= 0 ? OptionChainTheme.highlightGreen : purple)
                .frame(width: cols.pnl, alignment: .trailing)
                .thColDivider()

            Text(String(format: "%.1f%%", avgMaxDD))
                .font(.system(size: 10))
                .foregroundColor(purple)
                .frame(width: cols.maxDD, alignment: .trailing)
                .thColDivider()

            Text(String(format: "%.1f%%", avgMedDD))
                .font(.system(size: 10))
                .foregroundColor(purple.opacity(0.75))
                .frame(width: cols.medDD, alignment: .trailing)
                .thColDivider()

            Color.clear.frame(width: cols.duration + cols.outcome)
        }
        .padding(.vertical, 6)
        .overlay(alignment: .top) {
            Rectangle().fill(Color.white.opacity(0.12)).frame(height: 1)
        }
    }
}

// MARK: - Column divider helper

private extension View {
    @ViewBuilder
    func thColDivider(_ visible: Bool = true) -> some View {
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
