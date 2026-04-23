import SwiftUI

struct StatusBarView: View {
    let isConnected: Bool
    @StateObject private var systemMonitor = SystemMonitor()

    var body: some View {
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

            Text(isConnected ? "DATA: LIVE" : "DATA: MOCK / REDIS PENDING")
                .font(.system(size: 9))
                .foregroundColor(isConnected ? OptionChainTheme.highlightGreen : OptionChainTheme.textSecondary)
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
