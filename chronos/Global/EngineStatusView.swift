//
//  EngineStatusView.swift
//  chronos
//
//  Created by Adyot Huria on 28/02/26.
//

import SwiftUI
import Combine

// MARK: - Delta Ping Service

class DeltaPingService: ObservableObject {
    @Published var isReachable: Bool = false
    @Published var lastPingText: String = "Never"

    private var timer: Timer?
    private let pingURL = URL(string: "https://api.india.delta.exchange/v2/assets")!

    init() {
        guard !ProcessInfo.processInfo.environment.keys.contains("XCODE_RUNNING_FOR_PLAYGROUNDS") else { return }
        ping()
        timer = Timer.scheduledTimer(withTimeInterval: 60, repeats: true) { [weak self] _ in
            self?.ping()
        }
    }

    deinit { timer?.invalidate() }

    private func ping() {
        var request = URLRequest(url: pingURL)
        request.httpMethod = "HEAD"
        request.timeoutInterval = 5

        URLSession.shared.dataTask(with: request) { [weak self] _, response, error in
            DispatchQueue.main.async {
                let success = error == nil && (response as? HTTPURLResponse)?.statusCode != nil
                self?.isReachable = success
                self?.lastPingText = success ? "Just Now" : "Failed"
            }
        }.resume()
    }
}

// MARK: - View

struct EngineStatusView: View {
    @StateObject private var deltaPing = DeltaPingService()

    var body: some View {

        // Strategy Engine (CSE)
        EngineRow(
            color: .green,
            title: "Strategy Engine (CSE)",
            lines: [("Active", .green), ("Uptime: 14h 32m", .gray)]
        )
        .padding(.bottom, 12)

        // Logging Engine (CLE)
        EngineRow(
            color: .green,
            title: "Logging Engine (CLE)",
            lines: [("Active", .green), ("Uptime: 14h 15m", .gray)]
        )
        .padding(.bottom, 12)

        // Alert Engine (CAE)
        EngineRow(
            color: .green,
            title: "Alert Engine (CAE)",
            lines: [("Active", .green), ("Uptime: 14h 20m", .gray)]
        )
        .padding(.bottom, 12)

        // Overwatch Engine (COE)
        EngineRow(
            color: .green,
            title: "Overwatch Engine (COE)",
            lines: [("Active", .green), ("Uptime: 14h 20m", .gray)]
        )
        .padding(.bottom, 12)

        // Guard Engine (CGE)
        EngineRow(
            color: .green,
            title: "Guard Engine (CGE)",
            lines: [("Active", .green), ("Uptime: 14h 20m", .gray)]
        )
        .padding(.bottom, 12)

        // Risk Engine (CRE)
        EngineRow(
            color: .green,
            title: "Risk Engine (CRE)",
            lines: [("Active", .green), ("Uptime: 14h 20m", .gray)]
        )
        .padding(.bottom, 12)

        // Ingestion Engine (CIE)
        EngineRow(
            color: .green,
            title: "Ingestion Engine (CIE)",
            lines: [("Active", .green), ("Uptime: 14h 20m", .gray)]
        )
        .padding(.bottom, 12)

        // Transformation Engine (CTE)
        EngineRow(
            color: .green,
            title: "Transformation Engine (CTE)",
            lines: [("Active", .green), ("Uptime: 14h 20m", .gray)]
        )
        .padding(.bottom, 12)

        // Processing Engine (CPE)
        EngineRow(
            color: .green,
            title: "Processing Engine (CPE)",
            lines: [("Active", .green), ("Uptime: 14h 20m", .gray)]
        )

        sectionDivider

        // Delta Exchange — live ping
        EngineRow(
            color: deltaPing.isReachable ? .green : .red,
            title: "Delta Exchange",
            lines: [("Last Ping:  \(deltaPing.lastPingText)", .gray)]
        )
        .padding(.bottom, 8)

        // Binance
        EngineRow(
            color: .green,
            title: "Binance",
            lines: [("Last Ping:  0 Minutes Ago", .gray)]
        )
        .padding(.bottom, 8)

        // Dhan
        EngineRow(
            color: .red,
            title: "Dhan",
            lines: [("Last Ping:  NA", .gray)]
        )
        .padding(.bottom, 8)

        // NSE
        EngineRow(
            color: .green,
            title: "NSE",
            lines: [("Last Ping:  0 Minutes Ago", .gray)]
        )
        .padding(.bottom, 8)

        // AngelOne
        EngineRow(
            color: .green,
            title: "AngelOne",
            lines: [("Last Ping:  0 Minutes Ago", .gray)]
        )

        sectionDivider

        // Network Connection
        EngineRow(
            color: .purple,
            title: "Network Connection",
            lines: [
                ("Last Ping:  5 Minutes Ago", .gray),
                ("Upload Speed:  90 Mbps", .gray),
                ("Download Speed:  120 Mbps", .gray)
            ]
        )

        sectionDivider

        // Mac Mini
        EngineRow(
            color: .blue,
            title: Host.current().localizedName ?? "Mac",
            lines: [
                ("Uptime:  15h 00m", .gray),
                ("Last Restart:  28 Feb 26, 02:24", .gray)
            ]
        )
    }

    private var sectionDivider: some View {
        Divider()
            .background(Color.white.opacity(0.04))
            .padding(.vertical, 12.5)
    }
}

// MARK: - Reusable Row

private struct EngineRow: View {
    let color: Color
    let title: String
    let lines: [(String, Color)]

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .center, spacing: 6) {
                Circle()
                    .fill(color)
                    .frame(width: 6, height: 6)
                Text(title)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(.white.opacity(0.8))
            }
            .padding(.bottom, 2)

            ForEach(lines.indices, id: \.self) { i in
                Text(lines[i].0)
                    .font(.system(size: 11))
                    .foregroundColor(lines[i].1)
                    .padding(.leading, 12)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .opacity(0.8)
    }
}
