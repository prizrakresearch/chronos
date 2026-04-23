//
//  OptionChainView.swift
//  chronos
//

import SwiftUI

enum ChainRow: Identifiable {
    case contract(OptionContract)
    case spotDivider(Double)

    var id: String {
        switch self {
        case .contract(let c): return c.id.uuidString
        case .spotDivider: return "spot-divider"
        }
    }
}

struct OptionChainView: View {
    @StateObject private var viewModel = OptionChainViewModel()
    @State private var searchText = ""
    @State private var selectedType = "ALL"
    @State private var selectedExpiry = "ALL"
    @State private var logPaneHeight: CGFloat = 200
    @State private var scrollToSpot: (() -> Void)? = nil
    @State private var showCandidatesOnly = false

    @StateObject private var systemMonitor = SystemMonitor()

    // MARK: - Expiry Options
    var expiryOptions: [(label: String, subtitle: String, date: String)] {
        let calendar = Calendar.current
        let today = Date()
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"

        func fridayDate(weeksAhead: Int) -> Date {
            let thisFriday = calendar.nextDate(after: today, matching: DateComponents(weekday: 6), matchingPolicy: .nextTimePreservingSmallerComponents) ?? today
            return calendar.date(byAdding: .weekOfYear, value: weeksAhead, to: thisFriday) ?? today
        }

        func lastFridayOfMonth(monthsAhead: Int) -> Date {
            var comp = calendar.dateComponents([.year, .month], from: today)
            comp.month! += monthsAhead
            if comp.month! > 12 { comp.month! -= 12; comp.year! += 1 }
            comp.day = 1
            let firstOfMonth = calendar.date(from: comp)!
            let range = calendar.range(of: .day, in: .month, for: firstOfMonth)!
            let lastDay = calendar.date(byAdding: .day, value: range.count - 1, to: firstOfMonth)!
            var current = lastDay
            while calendar.component(.weekday, from: current) != 6 {
                current = calendar.date(byAdding: .day, value: -1, to: current)!
            }
            return current
        }

        func lastFridayOfQuarter(quartersAhead: Int) -> Date {
            let month = calendar.component(.month, from: today)
            let quarterEndMonth = ((month - 1) / 3 + 1) * 3 + quartersAhead * 3
            var comp = DateComponents()
            comp.year = calendar.component(.year, from: today) + (quarterEndMonth > 12 ? 1 : 0)
            comp.month = quarterEndMonth > 12 ? quarterEndMonth - 12 : quarterEndMonth
            comp.day = 1
            let firstOfMonth = calendar.date(from: comp)!
            let range = calendar.range(of: .day, in: .month, for: firstOfMonth)!
            let lastDay = calendar.date(byAdding: .day, value: range.count - 1, to: firstOfMonth)!
            var current = lastDay
            while calendar.component(.weekday, from: current) != 6 {
                current = calendar.date(byAdding: .day, value: -1, to: current)!
            }
            return current
        }

        func lastFridayOfYear() -> Date {
            let year = calendar.component(.year, from: today)
            let comp = DateComponents(year: year, month: 12, day: 31)
            let lastDay = calendar.date(from: comp)!
            var current = lastDay
            while calendar.component(.weekday, from: current) != 6 {
                current = calendar.date(byAdding: .day, value: -1, to: current)!
            }
            return current
        }

        let tomorrow = calendar.date(byAdding: .day, value: 1, to: today)!

        return [
            ("ALL", "",     ""),
            ("D1",  "0DTE", formatter.string(from: today)),
            ("D2",  "1DTE", formatter.string(from: tomorrow)),
            ("W1",  "0WTE", formatter.string(from: fridayDate(weeksAhead: 0))),
            ("W2",  "1WTE", formatter.string(from: fridayDate(weeksAhead: 1))),
            ("W3",  "2WTE", formatter.string(from: fridayDate(weeksAhead: 2))),
        ]
    }

    // MARK: - Chain Rows
    var chainRows: [ChainRow] {
        let source = showCandidatesOnly ? viewModel.candidates : viewModel.contracts
        let filtered = source.filter { contract in
            if selectedType != "ALL" {
                let isCall = contract.type == .call
                if selectedType == "CALLS" && !isCall { return false }
                if selectedType == "PUTS"  &&  isCall { return false }
            }
            if selectedExpiry != "ALL" {
                let matchDate = expiryOptions.first(where: { $0.label == selectedExpiry })?.date ?? ""
                if contract.expiry != matchDate { return false }
            }
            if !searchText.isEmpty {
                if !contract.contract.localizedCaseInsensitiveContains(searchText) { return false }
            }
            return true
        }

        let calls = filtered.filter { $0.type == .call }.sorted { $0.strike > $1.strike }
        let puts  = filtered.filter { $0.type == .put  }.sorted { $0.strike < $1.strike }

        var rows: [ChainRow] = calls.map { .contract($0) }
        rows.append(.spotDivider(viewModel.spotPrice))
        rows += puts.map { .contract($0) }
        return rows
    }

    // MARK: - Body
    var body: some View {
        VStack(spacing: 0) {
            topBar
            filterBar
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(spacing: 0, pinnedViews: [.sectionHeaders]) {
                        Section(header: headerSection) {
                            ForEach(chainRows) { row in
                                switch row {
                                case .contract(let contract):
                                    OptionRowView(contract: contract)
                                        .id(contract.contract)
                                    Divider().background(OptionChainTheme.border).opacity(0.4)
                                case .spotDivider(let spot):
                                    SpotDividerView(spot: spot)
                                }
                            }
                        }
                    }
                }
                .onAppear {
                    scrollToSpot = {
                        proxy.scrollTo("spot-divider", anchor: .center)
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                        proxy.scrollTo("spot-divider", anchor: .center)
                    }
                }
                .onChange(of: viewModel.contracts.count) { _, _ in
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                        proxy.scrollTo("spot-divider", anchor: .center)
                    }
                }
            }
            LogPaneView(paneHeight: $logPaneHeight)
            statusBar
        }
        .background(OptionChainTheme.background)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .ignoresSafeArea()
    }

    // MARK: - Top Bar
    private var topBar: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("Chronos")
                    .font(OptionChainTheme.font(size: 18, weight: .semibold))
                    .foregroundColor(OptionChainTheme.textPrimary)
                Text("V 1.1")
                    .font(OptionChainTheme.font(size: 10))
                    .foregroundColor(OptionChainTheme.textSecondary)
            }

            Spacer()

            HStack(spacing: 24) {
                topBarStat(value: "\(viewModel.totalCalls)", label: "CALLS")
                topBarStat(value: "\(viewModel.totalPuts)",  label: "PUTS")
                topBarStat(value: "$\(Int(viewModel.spotPrice).formatted())", label: "BTC SPOT PRICE")
                topBarStat(value: viewModel.lastUpdateString, label: "LAST UPDATE")
                topBarStat(value: currentTimeString, label: "CURRENT TIME")

                Text(viewModel.isConnected ? "CONNECTED" : "ERROR")
                    .font(OptionChainTheme.font(size: 10, weight: .bold))
                    .foregroundColor(viewModel.isConnected ? OptionChainTheme.connectedStatusText : OptionChainTheme.errorStatusText)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 8)
                    .background(viewModel.isConnected ? OptionChainTheme.connectedStatusBackground : OptionChainTheme.errorStatusBackground)
                    .cornerRadius(10)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(OptionChainTheme.secondaryBackground)
    }

    private var currentTimeString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm:ss"
        return formatter.string(from: Date())
    }

    private func topBarStat(value: String, label: String) -> some View {
        VStack(alignment: .trailing, spacing: 2) {
            Text(value)
                .font(OptionChainTheme.font(size: 14, weight: .medium))
                .foregroundColor(OptionChainTheme.textPrimary)
            Text(label)
                .font(OptionChainTheme.font(size: 9))
                .foregroundColor(OptionChainTheme.textSecondary)
        }
    }

    // MARK: - Filter Bar
    private var filterBar: some View {
        HStack {
            HStack(spacing: 30) {
                filterGroup(label: "Type", options: ["ALL", "CALLS", "PUTS"], selection: $selectedType)

                HStack(spacing: 10) {
                    Text("Expiry")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(OptionChainTheme.textSecondary)

                    HStack(spacing: 8) {
                        ForEach(expiryOptions, id: \.label) { option in
                            ExpiryFilterButton(
                                label: option.label,
                                subtitle: option.subtitle,
                                date: option.date,
                                isSelected: option.label == selectedExpiry,
                                onTap: { selectedExpiry = option.label }
                            )
                        }
                    }
                }

                HStack(spacing: 10) {
                    Text("View")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(OptionChainTheme.textSecondary)

                    HStack(spacing: 8) {
                        ForEach(["ALL OPTIONS", "CANDIDATES"], id: \.self) { option in
                            Text(option)
                                .font(.system(size: 10, weight: .medium))
                                .foregroundColor(
                                    (option == "CANDIDATES") == showCandidatesOnly
                                        ? OptionChainTheme.highlightGreen
                                        : OptionChainTheme.textSecondary
                                )
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .contentShape(Rectangle())
                                .onTapGesture { showCandidatesOnly = (option == "CANDIDATES") }
                                .overlay(
                                    RoundedRectangle(cornerRadius: 8)
                                        .stroke(
                                            (option == "CANDIDATES") == showCandidatesOnly
                                                ? OptionChainTheme.highlightGreen
                                                : OptionChainTheme.border,
                                            lineWidth: 1
                                        )
                                )
                        }
                    }
                }
            }

            Spacer()

            Button(action: { scrollToSpot?() }) {
                Image(systemName: "scope")
                    .foregroundColor(OptionChainTheme.textSecondary)
                    .font(.system(size: 11, weight: .medium))
            }
            .buttonStyle(PlainButtonStyle())
            .padding(7)
            .background(Color.white.opacity(0.05))
            .clipShape(Circle())
            .help("Center to spot price")

            HStack(spacing: 6) {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(OptionChainTheme.textSecondary)
                    .font(.system(size: 13, weight: .medium))
                TextField("Search Contracts", text: $searchText)
                    .textFieldStyle(PlainTextFieldStyle())
                    .font(.system(size: 13))
                    .foregroundColor(OptionChainTheme.textPrimary)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(Color.white.opacity(0.05))
            .clipShape(Capsule())
            .frame(width: 250)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
    }

    private func filterGroup(label: String, options: [String], selection: Binding<String>) -> some View {
        HStack(spacing: 10) {
            Text(label)
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(OptionChainTheme.textSecondary)

            HStack(spacing: 8) {
                ForEach(options, id: \.self) { option in
                    Text(option)
                        .font(.system(size: 10, weight: .medium))
                        .foregroundColor(option == selection.wrappedValue ? OptionChainTheme.highlightGreen : OptionChainTheme.textSecondary)
                        .padding(.horizontal, 15)
                        .padding(.vertical, 6)
                        .contentShape(Rectangle())
                        .onTapGesture { selection.wrappedValue = option }
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(option == selection.wrappedValue ? OptionChainTheme.highlightGreen : OptionChainTheme.border, lineWidth: 1)
                        )
                }
            }
        }
    }

    // MARK: - Header
    private var headerSection: some View {
        VStack(spacing: 0) { headerRow }
    }

    private var headerRow: some View {
        HStack(spacing: 0) {
            headerCell("CONTRACTS", alignment: .leading, minWidth: 140)
            headerCell("TYPE",      minWidth: 50)
            headerCell("EXPIRY",    minWidth: 80)
            headerCell("STRIKE",    minWidth: 60)
            headerCell("SPOT",      minWidth: 60)
            headerCell("MARK",      minWidth: 70)
            headerCell("BID",       minWidth: 70)
            headerCell("ASK",       minWidth: 70)
            headerCell("DELTA",     minWidth: 60)
            headerCell("GAMMA",     minWidth: 70)
            headerCell("THETA",     minWidth: 70)
            headerCell("VEGA",      minWidth: 60)
            headerCell("MARK IV",   minWidth: 60)
            headerCell("OI",        minWidth: 60)
            headerCell("VOL",       minWidth: 60)
            headerCell("PREMIUM",   minWidth: 60)
            headerCell("MARGIN",    minWidth: 60)
            headerCell("NET YIELD", minWidth: 70)
            headerCell("LIQ DIST",  alignment: .trailing, minWidth: 60)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12.5)
        .background(OptionChainTheme.secondaryBackground)
    }

    private func headerCell(_ title: String, alignment: Alignment = .center, minWidth: CGFloat) -> some View {
        Text(title)
            .font(OptionChainTheme.font(size: 9, weight: .semibold))
            .foregroundColor(OptionChainTheme.textSecondary)
            .frame(minWidth: minWidth, maxWidth: .infinity, alignment: alignment)
    }

    // MARK: - Status Bar
    private var statusBar: some View {
        HStack(spacing: 16) {
            HStack(spacing: 6) {
                Image(systemName: "desktopcomputer")
                    .foregroundColor(OptionChainTheme.textSecondary)
                Text(systemMonitor.deviceName)
                    .fontWeight(.bold)
                    .foregroundColor(OptionChainTheme.textSecondary)
            }
            .font(.system(size: 11))

            Divider().background(OptionChainTheme.border).frame(height: 14)

            statusItem(icon: "memorychip", label: "Memory", value: systemMonitor.memoryStatus)
            statusItem(icon: "cpu",        label: "CPU",    value: String(format: "%.1f %%", systemMonitor.cpuUsage))
            statusItem(icon: "network",    label: "Network", value: systemMonitor.networkStatus)

            Spacer()

            Text(viewModel.isConnected ? "DATA: LIVE" : "DATA: MOCK / REDIS PENDING")
                .font(.system(size: 9))
                .foregroundColor(viewModel.isConnected ? OptionChainTheme.highlightGreen : OptionChainTheme.textSecondary)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(OptionChainTheme.secondaryBackground)
    }

    private func statusItem(icon: String, label: String, value: String) -> some View {
        HStack(spacing: 4) {
            Image(systemName: icon).foregroundColor(OptionChainTheme.textSecondary)
            Text("\(label):").foregroundColor(OptionChainTheme.textSecondary)
            Text(value).foregroundColor(OptionChainTheme.textSecondary).frame(minWidth: 40, alignment: .leading)
        }
        .font(.system(size: 11))
    }
}

// MARK: - Expiry Filter Button
struct ExpiryFilterButton: View {
    let label: String
    let subtitle: String
    let date: String
    let isSelected: Bool
    let onTap: () -> Void

    var body: some View {
        Text(label)
            .font(.system(size: 10, weight: .medium))
            .foregroundColor(isSelected ? OptionChainTheme.highlightGreen : OptionChainTheme.textSecondary)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .contentShape(Rectangle())
            .onTapGesture { onTap() }
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(isSelected ? OptionChainTheme.highlightGreen : OptionChainTheme.border, lineWidth: 1)
            )
    }
}

// MARK: - Spot Divider
struct SpotDividerView: View {
    let spot: Double
    var body: some View {
        HStack {
            Rectangle()
                .fill(OptionChainTheme.highlightGreen.opacity(0.4))
                .frame(height: 1)
            Text("SPOT  $\(Int(spot).formatted())")
                .font(.system(size: 9, weight: .semibold, design: .monospaced))
                .foregroundColor(OptionChainTheme.highlightGreen)
                .padding(.horizontal, 10)
            Rectangle()
                .fill(OptionChainTheme.highlightGreen.opacity(0.4))
                .frame(height: 1)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 6)
        .id("spot-divider")
    }
}

// MARK: - Row View
struct OptionRowView: View {
    let contract: OptionContract

    var body: some View {
        let rowTextColor = contract.type == .call ? OptionChainTheme.callTextTint : OptionChainTheme.putTextTint
        HStack(spacing: 0) {
            cell(contract.contract, alignment: .leading, minWidth: 140, color: rowTextColor)

            Text(contract.type.rawValue)
                .font(OptionChainTheme.font(size: 11, weight: .bold))
                .foregroundColor(contract.type == .call ? OptionChainTheme.callColor : OptionChainTheme.putColor)
                .frame(minWidth: 50, maxWidth: .infinity, alignment: .center)

            cell(contract.expiry,                                    minWidth: 80,  color: rowTextColor)
            cell(formatInt(contract.strike),                         minWidth: 60,  color: rowTextColor)
            cell(formatInt(contract.spot),                           minWidth: 60,  color: rowTextColor)
            cell(formatDouble(contract.mark,    decimals: 4),        minWidth: 70,  color: rowTextColor)
            cell(formatDouble(contract.bid,     decimals: 4),        minWidth: 70,  color: rowTextColor)
            cell(formatDouble(contract.ask,     decimals: 4),        minWidth: 70,  color: rowTextColor)
            cell(formatDouble(contract.delta,   decimals: 4),        minWidth: 60,  color: rowTextColor)
            cell(formatDouble(contract.gamma,   decimals: 6),        minWidth: 70,  color: rowTextColor)
            cell(formatDouble(contract.theta,   decimals: 4),        minWidth: 70,  color: rowTextColor)
            cell(formatDouble(contract.vega,    decimals: 4),        minWidth: 60,  color: rowTextColor)
            cell(formatDouble(contract.markIV,  decimals: 1) + "%",  minWidth: 60,  color: rowTextColor)
            cell(formatInt(Double(contract.oi)),                     minWidth: 60,  color: rowTextColor)
            cell(formatInt(Double(contract.vol)),                    minWidth: 60,  color: rowTextColor)
            cell("$" + formatDouble(contract.premium, decimals: 2),  minWidth: 60,  color: rowTextColor)
            cell("$" + formatDouble(contract.margin,  decimals: 2),  minWidth: 60,  color: rowTextColor)
            cell(formatDouble(contract.netYield, decimals: 3) + "%", minWidth: 70,  color: OptionChainTheme.highlightGreen)
            cell(formatInt(contract.LiqDist), alignment: .trailing,  minWidth: 60,  color: rowTextColor)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(OptionChainTheme.background)
    }

    private func cell(_ text: String, alignment: Alignment = .center, minWidth: CGFloat, color: Color) -> some View {
        Text(text)
            .font(OptionChainTheme.font(size: 11, weight: .regular))
            .foregroundColor(color)
            .frame(minWidth: minWidth, maxWidth: .infinity, alignment: alignment)
    }

    private func formatDouble(_ value: Double, decimals: Int) -> String {
        String(format: "%.\(decimals)f", value)
    }

    private func formatInt(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: value)) ?? "\(Int(value))"
    }
}

#Preview {
    OptionChainView()
}
