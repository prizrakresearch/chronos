//
//  PnLCard.swift
//  chronos
//

import SwiftUI

// MARK: - P&L Card

struct PnLCard: View {
    var body: some View {
        CardContainer(title: "Profitability") {
            VStack(alignment: .leading, spacing: 0) {

                // Hero
                HStack(alignment: .top, spacing: 0) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("+$5,786.00")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(OptionChainTheme.highlightGreen)
                        Text("Trade P&L")
                            .font(.system(size: 11, weight: .regular))
                            .foregroundColor(OptionChainTheme.textSecondary)
                    }
                    Spacer()
                    Text("+7.23%")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(OptionChainTheme.highlightGreen)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(OptionChainTheme.highlightGreen.opacity(0.15))
                        .clipShape(RoundedRectangle(cornerRadius: 4))
                }
                .padding(.bottom, 6)

                pnlDivider

                PnLRow(label: "Unrealised",          value: "+$1,250.00")
                PnLRow(label: "+  Realised",          value: "+$4,320.00")
                PnLRow(label: "-  Funding & Fees",    value: "-$234.00")

                pnlDivider

                PnLRow(label: "Net",                  value: "+$5,336.00", valueColor: .blue, isSummary: true)
                PnLRow(label: "+  Other Realised",    value: "+$450.00")

                pnlDivider

                PnLRow(label: "Daily P&L",            value: "+$5,786.00", isSummary: true)
                PnLRow(label: "% of Opening Margin",  value: "+7.23%")
            }
            .padding(16)
            .padding(.top, 6)
        }
    }

    private var pnlDivider: some View {
        Rectangle()
            .fill(Color.white.opacity(0.07))
            .frame(height: 1)
            .padding(.vertical, 6)
    }
}

// MARK: - P&L Row

struct PnLRow: View {
    let label: String
    let value: String
    var valueColor: Color = OptionChainTheme.textPrimary
    var isSummary: Bool = false

    var body: some View {
        HStack(spacing: 6) {
            Text(label)
                .font(.system(size: 11, weight: isSummary ? .semibold : .regular))
                .foregroundColor(isSummary ? OptionChainTheme.textPrimary : OptionChainTheme.textSecondary)

            Spacer()

            Text(value)
                .font(.system(size: isSummary ? 12 : 11, weight: .medium))
                .foregroundColor(OptionChainTheme.textPrimary)
        }
        .padding(.vertical, 4)
    }
}

