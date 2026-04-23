//
//  TopBar.swift
//  chronos
//

import SwiftUI
import Combine

// MARK: - Radial Pulse Indicator

struct RadialPulseIndicator: View {
    @State private var ring1 = false
    @State private var ring2 = false

    private let dotSize: CGFloat = 7

    var body: some View {
        ZStack {
            Circle()
                .stroke(OptionChainTheme.highlightGreen.opacity(ring2 ? 0 : 0.25), lineWidth: 0.8)
                .frame(width: dotSize, height: dotSize)
                .scaleEffect(ring2 ? 3.0 : 1.0)
                .animation(.easeOut(duration: 2.8).repeatForever(autoreverses: false), value: ring2)

            Circle()
                .stroke(OptionChainTheme.highlightGreen.opacity(ring1 ? 0 : 0.25), lineWidth: 0.8)
                .frame(width: dotSize, height: dotSize)
                .scaleEffect(ring1 ? 3.0 : 1.0)
                .animation(.easeOut(duration: 2.8).repeatForever(autoreverses: false), value: ring1)

            Circle()
                .fill(OptionChainTheme.highlightGreen)
                .frame(width: dotSize, height: dotSize)
        }
        .frame(width: dotSize * 3.0, height: dotSize * 3.0)
        .onAppear {
            DispatchQueue.main.async {
                ring1 = true
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) {
                    ring2 = true
                }
            }
        }
    }
}

// MARK: - Top Bar

struct TopBar: View {
    let isConnected: Bool

    @State private var currentTime: String = "--:--:--"
    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        HStack(spacing: 12) {

            // Algo status + strategy name
            HStack(spacing: 8) {
                RadialPulseIndicator()
                Text(AppConstants.strategyName)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(OptionChainTheme.textSecondary)
            }
            .padding(.trailing, 8)

            topBarDivider
            Image(systemName: "bitcoinsign")
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(OptionChainTheme.textSecondary)
                .padding(.horizontal, 6)
            topBarDivider
            iconItem(icon: "arrow.clockwise",  value: "0.2s ago",  valueColor: OptionChainTheme.textSecondary)
            topBarDivider
            iconItem(icon: "personalhotspot",  value: isConnected ? "CONNECTED" : "DISCONNECTED",
                     valueColor: isConnected ? OptionChainTheme.highlightGreen : OptionChainTheme.highlightRed,
                     iconColor:  isConnected ? OptionChainTheme.textSecondary   : OptionChainTheme.highlightRed)

            Spacer()

            HStack(spacing: 6) {
                Image(systemName: "clock")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(OptionChainTheme.textSecondary)
                Text(TimeZone.current.abbreviation() ?? "UTC")
                    .font(.system(size: 9, weight: .semibold))
                    .foregroundColor(OptionChainTheme.textSecondary)
                    .padding(.horizontal, 5)
                    .padding(.vertical, 2)
                    .background(Color.white.opacity(0.08))
                    .clipShape(RoundedRectangle(cornerRadius: 3))
                Text(currentTime)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(OptionChainTheme.textPrimary)
            }
        }
        .padding(.horizontal, 16)
        .frame(maxWidth: .infinity)
        .frame(height: 32)
        .background(Color.black)
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(Color.white.opacity(0.07))
                .frame(height: 1)
        }
        .onAppear { updateTime() }
        .onReceive(timer) { _ in updateTime() }
    }

    // MARK: - Helpers

    private func updateTime() {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm:ss"
        currentTime = formatter.string(from: Date())
    }

    private var topBarDivider: some View {
        Rectangle()
            .fill(Color.white.opacity(0.07))
            .frame(width: 1)
    }

    private func iconItem(icon: String, value: String, valueColor: Color = OptionChainTheme.textSecondary, iconColor: Color = OptionChainTheme.textSecondary) -> some View {
        HStack(spacing: 4) {
            Image(systemName: icon)
                .font(.system(size: 11, weight: .medium))
                .foregroundColor(iconColor)
            Text(value)
                .font(.system(size: 11, weight: .medium))
                .foregroundColor(valueColor)
        }
    }

    private func topBarItem(label: String, value: String, valueColor: Color = OptionChainTheme.textSecondary) -> some View {
        HStack(spacing: 4) {
            Text("\(label):")
                .font(.system(size: 11))
                .foregroundColor(OptionChainTheme.textSecondary)
            Text(value)
                .font(.system(size: 11, weight: .medium))
                .foregroundColor(valueColor)
        }
    }
}

#Preview {
    VStack(spacing: 0) {
        TopBar(isConnected: true)
        TopBar(isConnected: false)
    }
    .frame(width: 900)
    .background(Color.black)
    .environment(\.colorScheme, .dark)
}
