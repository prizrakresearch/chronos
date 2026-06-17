//
//  RedisService.swift
//  chronos
//

import Foundation
import Combine
import RediStack
import NIOCore
import NIOPosix

class RedisService: ObservableObject {
    static let shared = RedisService()
    
    private var connection: RedisConnection?
    private let eventLoopGroup = MultiThreadedEventLoopGroup(numberOfThreads: 1)
    private var pollTimer: Timer?
    
    @Published var isConnected: Bool = false
    
    private let structChainKey = RedisKey("chronos:enriched:BTC:chain")
    private let spotKey         = RedisKey("chronos:spot:BTC")
    private let candidatesKey   = RedisKey("chronos:short_candidates:BTC:chain")
    
    var onChainUpdate:      (([String: Any]) -> Void)?
    var onSpotUpdate:       ((Double) -> Void)?
    var onCandidatesUpdate: (([String: Any]) -> Void)?
    
    private init() {}
    
    func connect() {
        let eventLoop = eventLoopGroup.next()
        do {
            let config = try RedisConnection.Configuration(
                hostname: "127.0.0.1",
                port: 6379
            )
            RedisConnection.make(configuration: config, boundEventLoop: eventLoop)
                .whenComplete { [weak self] result in
                    guard let self = self else { return }
                    switch result {
                    case .success(let conn):
                        self.connection = conn
                        DispatchQueue.main.async { self.isConnected = true }
                        self.pingTest()
                        self.startPolling()
                    case .failure(let error):
                        print("[RedisService] Connection failed: \(error)")
                        DispatchQueue.main.async { self.isConnected = false }
                    }
                }
        } catch {
            print("[RedisService] Config error: \(error)")
        }
    }
    
    func disconnect() {
        stopPolling()
        connection?.close().whenComplete { _ in }
        connection = nil
        DispatchQueue.main.async { self.isConnected = false }
    }
    
    // MARK: - Polling
    
    private func startPolling() {
        DispatchQueue.main.async {
            self.pollTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
                self?.poll()
            }
        }
    }
    
    private func stopPolling() {
        DispatchQueue.main.async {
            self.pollTimer?.invalidate()
            self.pollTimer = nil
        }
    }
    
    private func poll() {
        fetchChain()
        fetchSpot()
        fetchCandidates()
    }
    
    // MARK: - Fetchers
    
    private func fetchChain() {
        guard let conn = connection else { return }
        conn.get(structChainKey).whenComplete { [weak self] result in
            guard let self = self else { return }
            if case .success(let value) = result,
               case .bulkString(let maybeBuffer) = value,
               var buffer = maybeBuffer,
               let str = buffer.readString(length: buffer.readableBytes),
               let data = str.data(using: .utf8),
               let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
                print("[RedisService] fetchChain: parsed \(json.keys.count) instruments")
                DispatchQueue.main.async { self.onChainUpdate?(json) }
            }
        }
    }

    private func fetchSpot() {
        guard let conn = connection else { return }
        conn.get(spotKey).whenComplete { [weak self] result in
            guard let self = self else { return }
            if case .success(let value) = result,
               case .bulkString(let maybeBuffer) = value,
               var buffer = maybeBuffer,
               let str = buffer.readString(length: buffer.readableBytes),
               let spot = Double(str) {
                DispatchQueue.main.async { self.onSpotUpdate?(spot) }
            }
        }
    }

    private func fetchCandidates() {
        guard let conn = connection else { return }
        conn.get(candidatesKey).whenComplete { [weak self] result in
            guard let self = self else { return }
            if case .success(let value) = result,
               case .bulkString(let maybeBuffer) = value,
               var buffer = maybeBuffer,
               let str = buffer.readString(length: buffer.readableBytes),
               let data = str.data(using: .utf8),
               let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
                DispatchQueue.main.async { self.onCandidatesUpdate?(json) }
            }
        }
    }
    private func pingTest() {
        guard let conn = connection else { return }
        conn.ping().whenComplete { result in
            switch result {
            case .success(let value):
                print("[RedisService] PING response: \(value)")
            case .failure(let error):
                print("[RedisService] PING failed: \(error)")
            }
        }
    }
}
