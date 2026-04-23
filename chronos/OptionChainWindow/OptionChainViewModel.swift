//
//  OptionChainViewModel.swift
//  chronos
//
//  Created by Adyot Huria on 07/03/26.
//

import Foundation
import Combine

class OptionChainViewModel: ObservableObject {
    @Published var contracts: [OptionContract] = []
    @Published var candidates: [OptionContract] = []
    @Published var spotPrice: Double = 0.0
    @Published var isConnected: Bool = false
    @Published var lastUpdate: Date? = nil
    @Published var totalCalls: Int = 0
    @Published var totalPuts: Int = 0

    private let redis = RedisService.shared

    init() {
        guard !ProcessInfo.processInfo.environment.keys.contains("XCODE_RUNNING_FOR_PLAYGROUNDS") else { return }
        setupRedis()
        redis.connect()
    }

    private func setupRedis() {
        redis.$isConnected
            .receive(on: DispatchQueue.main)
            .assign(to: &$isConnected)

        redis.onSpotUpdate = { [weak self] spot in
            self?.spotPrice = spot
        }

        redis.onChainUpdate = { [weak self] json in
            guard let self = self else { return }
            print("[ViewModel] received \(json.keys.count) instruments")
            let parsed = self.parseContracts(from: json)
            print("[ViewModel] parsed \(parsed.count) contracts")
            if !parsed.isEmpty {
                self.contracts = parsed
                self.lastUpdate = Date()
                self.totalCalls = parsed.filter { $0.type == .call }.count
                self.totalPuts  = parsed.filter { $0.type == .put  }.count
            }
        }

        redis.onCandidatesUpdate = { [weak self] json in
            guard let self = self else { return }
            let parsed = self.parseContracts(from: json)
            DispatchQueue.main.async {
                self.candidates = parsed
            }
        }
    }

    // MARK: - Parsing

    func parseContracts(from json: [String: Any]) -> [OptionContract] {
        var result: [OptionContract] = []

        for (_, value) in json {
            guard let item = value as? [String: Any] else {
                print("[ViewModel] failed: value is not a dict")
                continue
            }

            func d(_ key: String) -> Double {
                if let v = item[key] as? Double { return v }
                if let s = item[key] as? String, let v = Double(s) { return v }
                return 0
            }
            func i(_ key: String) -> Int {
                if let v = item[key] as? Int { return v }
                if let s = item[key] as? String, let v = Int(s) { return v }
                if let v = item[key] as? Double { return Int(v) }
                return 0
            }

            guard let instrument = item["instrument"] as? String else {
                print("[ViewModel] failed: no instrument key — keys: \(item.keys.sorted())")
                continue
            }
            guard let contractStr = item["contract_type"] as? String else {
                print("[ViewModel] failed: no contract_type for \(instrument) — value: \(item["contract_type"] ?? "nil")")
                continue
            }
            guard let expiry = item["expiry_date"] as? String else {
                print("[ViewModel] failed: no expiry_date for \(instrument) — value: \(item["expiry_date"] ?? "nil")")
                continue
            }

            let type: OptionType = contractStr == "call_options" ? .call : .put

            let contract = OptionContract(
                contract:  instrument,
                type:      type,
                expiry:    expiry,
                strike:    d("strike_price"),
                spot:      d("spot_price"),
                mark:      d("mark_price"),
                bid:       d("bid"),
                ask:       d("ask"),
                delta:     d("delta"),
                gamma:     d("gamma"),
                theta:     d("theta"),
                vega:      d("vega"),
                markIV:    d("mark_iv"),
                oi:        i("oi_contracts"),
                vol:       i("volume_contracts"),
                premium:   d("min_premium_received"),
                margin:    d("margin_required"),
                netYield:  d("net_margin_yield")*100,
                LiqDist:   d("liquidation_distance")
            )
            result.append(contract)
        }

        print("[ViewModel] result count before sort: \(result.count)")
        let calls = result.filter { $0.type == .call }.sorted { $0.strike > $1.strike }
        let puts  = result.filter { $0.type == .put  }.sorted { $0.strike < $1.strike }
        return calls + puts
    }

    // MARK: - Helpers

    var lastUpdateString: String {
        guard let date = lastUpdate else { return "--:--" }
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm:ss"
        return formatter.string(from: date)
    }

    deinit {
        redis.disconnect()
    }
}
