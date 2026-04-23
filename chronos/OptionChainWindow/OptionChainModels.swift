//
//  OptionChainModels.swift
//  chronos
//

import Foundation

enum OptionType: String, CaseIterable {
    case call = "CALL"
    case put = "PUT"
}

struct OptionContract: Identifiable {
    let id = UUID()
    let contract: String
    let type: OptionType
    let expiry: String
    let strike: Double
    let spot: Double
    let mark: Double
    let bid: Double
    let ask: Double
    let delta: Double
    let gamma: Double
    let theta: Double
    let vega: Double
    let markIV: Double
    let oi: Int
    let vol: Int
    let premium: Double
    let margin: Double
    let netYield: Double
    let LiqDist: Double
}

struct OptionChainDataStore {
    static func dateString(offsetDays: Int) -> String {
        let calendar = Calendar.current
        if let newDate = calendar.date(byAdding: .day, value: offsetDays, to: Date()) {
            let formatter = DateFormatter()
            formatter.dateFormat = "yyyy-MM-dd"
            return formatter.string(from: newDate)
        }
        return "2026-03-06"
    }

    static let sampleData: [OptionContract] = [
        OptionContract(contract: "C-BTC-76000-\(dateString(offsetDays: 1))", type: .call, expiry: dateString(offsetDays: 1), strike: 76000, spot: 73427, mark: 295.1518, bid: 294.0000, ask: 299.0000, delta: 0.1922, gamma: 0.000006, theta: -268.0153, vega: 13.7758, markIV: 58.3, oi: 15997, vol: 519064, premium: 0.20, margin: 0.38, netYield: 61.025, LiqDist: 1530),
        OptionContract(contract: "C-BTC-73200-\(dateString(offsetDays: 0))", type: .call, expiry: dateString(offsetDays: 0), strike: 75200, spot: 73427, mark: 134.6797, bid: 133.0000, ask: 138.0000, delta: 0.1536, gamma: 0.000130, theta: -279.2468, vega: 7.7257, markIV: 52.0, oi: 93886, vol: 481107, premium: 0.13, margin: 0.38, netYield: 28.298, LiqDist: 868),
        OptionContract(contract: "C-BTC-76000-\(dateString(offsetDays: 1))", type: .call, expiry: dateString(offsetDays: 1), strike: 76000, spot: 73427, mark: 295.1518, bid: 294.0000, ask: 299.0000, delta: 0.1922, gamma: 0.000006, theta: -268.0153, vega: 13.7758, markIV: 58.3, oi: 15997, vol: 519064, premium: 0.20, margin: 0.38, netYield: 61.025, LiqDist: 1530),
        OptionContract(contract: "C-BTC-73200-\(dateString(offsetDays: 0))", type: .call, expiry: dateString(offsetDays: 0), strike: 75200, spot: 73427, mark: 134.6797, bid: 133.0000, ask: 138.0000, delta: 0.1536, gamma: 0.000130, theta: -279.2468, vega: 7.7257, markIV: 52.0, oi: 93886, vol: 481107, premium: 0.13, margin: 0.38, netYield: 28.298, LiqDist: 868),
        OptionContract(contract: "C-BTC-76000-\(dateString(offsetDays: 1))", type: .call, expiry: dateString(offsetDays: 1), strike: 76000, spot: 73427, mark: 295.1518, bid: 294.0000, ask: 299.0000, delta: 0.1922, gamma: 0.000006, theta: -268.0153, vega: 13.7758, markIV: 58.3, oi: 15997, vol: 519064, premium: 0.20, margin: 0.38, netYield: 61.025, LiqDist: 1530),
        
        OptionContract(contract: "P-BTC-73200-\(dateString(offsetDays: 0))", type: .put, expiry: dateString(offsetDays: 0), strike: 75200, spot: 73427, mark: 134.6797, bid: 133.0000, ask: 138.0000, delta: -0.1536, gamma: 0.000130, theta: -279.2468, vega: 7.7257, markIV: 52.0, oi: 93886, vol: 481107, premium: 0.13, margin: 0.38, netYield: 28.298, LiqDist: 868),
        OptionContract(contract: "P-BTC-76000-\(dateString(offsetDays: 1))", type: .put, expiry: dateString(offsetDays: 1), strike: 76000, spot: 73427, mark: 295.1518, bid: 294.0000, ask: 299.0000, delta: -0.1922, gamma: 0.000006, theta: -268.0153, vega: 13.7758, markIV: 58.3, oi: 15997, vol: 519064, premium: 0.20, margin: 0.38, netYield: 61.025, LiqDist: 1530),
        OptionContract(contract: "P-BTC-73200-\(dateString(offsetDays: 0))", type: .put, expiry: dateString(offsetDays: 0), strike: 75200, spot: 73427, mark: 134.6797, bid: 133.0000, ask: 138.0000, delta: -0.1536, gamma: 0.000130, theta: -279.2468, vega: 7.7257, markIV: 52.0, oi: 93886, vol: 481107, premium: 0.13, margin: 0.38, netYield: 28.298, LiqDist: 868),
        OptionContract(contract: "P-BTC-76000-\(dateString(offsetDays: 1))", type: .put, expiry: dateString(offsetDays: 1), strike: 76000, spot: 73427, mark: 295.1518, bid: 294.0000, ask: 299.0000, delta: -0.1922, gamma: 0.000006, theta: -268.0153, vega: 13.7758, markIV: 58.3, oi: 15997, vol: 519064, premium: 0.20, margin: 0.38, netYield: 61.025, LiqDist: 1530),
        OptionContract(contract: "P-BTC-73200-\(dateString(offsetDays: 0))", type: .put, expiry: dateString(offsetDays: 0), strike: 75200, spot: 73427, mark: 134.6797, bid: 133.0000, ask: 138.0000, delta: -0.1536, gamma: 0.000130, theta: -279.2468, vega: 7.7257, markIV: 52.0, oi: 93886, vol: 481107, premium: 0.13, margin: 0.38, netYield: 28.298, LiqDist: 868),
        OptionContract(contract: "P-BTC-76000-\(dateString(offsetDays: 1))", type: .put, expiry: dateString(offsetDays: 1), strike: 76000, spot: 73427, mark: 295.1518, bid: 294.0000, ask: 299.0000, delta: -0.1922, gamma: 0.000006, theta: -268.0153, vega: 13.7758, markIV: 58.3, oi: 15997, vol: 519064, premium: 0.20, margin: 0.38, netYield: 61.025, LiqDist: 1530)
    ]
    
    static func generateMoreSampleData() -> [OptionContract] {
        var data: [OptionContract] = []
        for _ in 0..<3 {
            data.append(contentsOf: sampleData)
        }
        return data
    }
}
