//
//  ActionsCard.swift
//  chronos
//

import SwiftUI

// MARK: - Actions Card

struct ActionsCard: View {
    @State private var isPaused: Bool = false

    // Driven by backend state — true when at least one position is open
    @State private var hasActivePosition: Bool = true

    // Liquidate hold-to-confirm
    @State private var holdProgress: CGFloat = 0
    @State private var isHolding: Bool = false
    @State private var holdTimer: Timer? = nil
    @State private var showLiquidateInput: Bool = false
    @State private var liquidateText: String = ""
    @State private var lastTapped: String? = nil

    var body: some View {
        CardContainer(title: "Controls") {
            VStack(alignment: .leading, spacing: 0) {

                // EMERGENCY
                sectionLabel("EMERGENCY")
                    .padding(.top, 4)
                    .padding(.bottom, 4)
                liquidateButton.padding(.bottom, 18)

                // ALGO CONTROL
                sectionLabel("ALGO").padding(.bottom, 4)
                HStack(spacing: 0) {
                    actionButton(
                        label: isPaused ? "RESUME" : "PAUSE",
                        color: Color.white.opacity(0.8)
                    ) {
                        isPaused.toggle()
                        lastTapped = isPaused ? "PAUSE" : "RESUME"
                    }
                    dividerV
                    actionButton(
                        label: "FORCE SYNC",
                        color: Color.white.opacity(0.8)
                    ) {
                        lastTapped = "FORCE SYNC"
                    }
                }
                .frame(height: 36)
                .clipShape(RoundedRectangle(cornerRadius: 4))
                .overlay(RoundedRectangle(cornerRadius: 4).stroke(Color.white.opacity(0.1), lineWidth: 1))
                .padding(.bottom, 18)

                // POSITION MANAGEMENT
                sectionLabel("POSITION").padding(.bottom, 4)
                VStack(spacing: 0) {
                    HStack(spacing: 0) {
                        actionButton(label: "SCALE UP  +10%", color: Color.white.opacity(0.8)) { lastTapped = "SCALE UP +10%" }
                        dividerV
                        actionButton(label: "SCALE UP  +50%", color: Color.white.opacity(0.8)) { lastTapped = "SCALE UP +50%" }
                    }
                    .frame(height: 36)
                    Rectangle().fill(Color.white.opacity(0.07)).frame(height: 1)
                    HStack(spacing: 0) {
                        actionButton(label: "SCALE DOWN  -10%", color: Color.white.opacity(0.8)) { lastTapped = "SCALE DOWN -10%" }
                        dividerV
                        actionButton(label: "SCALE DOWN  -50%", color: Color.white.opacity(0.8)) { lastTapped = "SCALE DOWN -50%" }
                    }
                    .frame(height: 36)
                }
                .clipShape(RoundedRectangle(cornerRadius: 4))
                .overlay(RoundedRectangle(cornerRadius: 4).stroke(Color.white.opacity(0.1), lineWidth: 1))

            }
            .padding(16)
        }
        .alert(lastTapped.map { "\($0) clicked" } ?? "", isPresented: Binding(
            get: { lastTapped != nil },
            set: { if !$0 { lastTapped = nil } }
        )) {
            Button("OK") { lastTapped = nil }
        }
    }

    // MARK: - Liquidate Button

    private var liquidateButton: some View {
        ZStack(alignment: .leading) {
            // Base gradient
            LinearGradient(
                colors: [
                    OptionChainTheme.highlightRed.opacity(0.18),
                    OptionChainTheme.highlightRed.opacity(0.06)
                ],
                startPoint: .leading,
                endPoint: .trailing
            )

            // Progress fill
            GeometryReader { geo in
                Rectangle()
                    .fill(OptionChainTheme.highlightRed.opacity(0.35))
                    .frame(width: geo.size.width * holdProgress)
            }

            // Label
            HStack(spacing: 6) {
                Image(systemName: isHolding ? "timer" : "exclamationmark.triangle.fill")
                    .font(.system(size: 10, weight: .semibold))
                Text(isHolding ? "Hold to Confirm" : "Liquidate All")
                    .font(.system(size: 11, weight: .bold))
            }
            .foregroundColor(OptionChainTheme.highlightRed.opacity(0.8))
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 36)
        .clipShape(RoundedRectangle(cornerRadius: 4))
        .overlay(RoundedRectangle(cornerRadius: 4).stroke(OptionChainTheme.highlightRed.opacity(0.35), lineWidth: 1))
        .contentShape(RoundedRectangle(cornerRadius: 4))
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in
                    if !isHolding { startHold() }
                }
                .onEnded { _ in
                    cancelHold()
                }
        )
        .alert("Type 'Liquidate' to confirm", isPresented: $showLiquidateInput) {
            TextField("Liquidate", text: $liquidateText)
            Button("Cancel", role: .cancel) { liquidateText = "" }
            Button("Confirm", role: .destructive) {
                liquidateText = ""
                // publish liquidate command to Redis
            }
            .disabled(liquidateText != "Liquidate")
        } message: {
            Text("Performing this action will market close all open positions.")
        }
    }

    // MARK: - Hold Logic

    private func startHold() {
        isHolding = true
        holdProgress = 0
        let timer = Timer(timeInterval: 0.016, repeats: true) { _ in
            DispatchQueue.main.async {
                withAnimation(.linear(duration: 0.016)) {
                    holdProgress = min(holdProgress + 0.016 / 3.0, 1.0)
                }
                if holdProgress >= 1.0 {
                    holdTimer?.invalidate()
                    holdTimer = nil
                    isHolding = false
                    showLiquidateInput = true
                }
            }
        }
        RunLoop.main.add(timer, forMode: .common)
        holdTimer = timer
    }

    private func cancelHold() {
        holdTimer?.invalidate()
        holdTimer = nil
        isHolding = false
        withAnimation(.easeOut(duration: 0.2)) { holdProgress = 0 }
    }

    // MARK: - Helpers

    private func sectionLabel(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 9, weight: .semibold))
            .foregroundColor(OptionChainTheme.textSecondary)
            .tracking(0.8)
            .padding(.bottom, 6)
    }

    private var sectionDivider: some View {
        Rectangle()
            .fill(Color.white.opacity(0.07))
            .frame(height: 1)
            .padding(.vertical, 12)
    }

    private var dividerV: some View {
        Rectangle()
            .fill(Color.white.opacity(0.07))
            .frame(width: 1)
    }

    private func actionButton(label: String, color: Color, action: @escaping () -> Void) -> some View {
        ActionButton(label: label, color: color, action: action)
    }
}

// MARK: - Action Button

private struct ActionButton: View {
    let label: String
    let color: Color
    let action: () -> Void
    @State private var isHovered = false

    var body: some View {
        Text(label)
            .font(.system(size: 10, weight: .semibold))
            .foregroundColor(color)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .contentShape(Rectangle())
            .background {
                ZStack {
                    OptionChainTheme.secondaryBackground
                    LinearGradient(
                        colors: [Color.clear, Color.black.opacity(0.18)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    if isHovered {
                        Color.white.opacity(0.08)
                    }
                }
            }
            .onTapGesture { action() }
            .onHover { hovering in
                withAnimation(.easeInOut(duration: 0.15)) { isHovered = hovering }
                if hovering { NSCursor.pointingHand.push() } else { NSCursor.pop() }
            }
    }
}
