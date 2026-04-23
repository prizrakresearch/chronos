//
//  ScenarioAnalysisCard.swift
//  chronos
//

import SwiftUI
import AppKit

// MARK: - Scenario Analysis Card

struct ScenarioAnalysisCard: View {
    @State private var lastInteraction: Date?  = nil
    @State private var shouldCenter            = false
    @State private var isAutoScrolling         = false

    var body: some View {
        CardContainer(title: "Scenario Analysis") {
            ScrollView(.horizontal, showsIndicators: false) {
                ScrollViewReader { proxy in
                    ScenarioRuler()
                        .padding(.horizontal, 32)
                        .padding(.top, 12)
                        .padding(.bottom, 18)
                        .id("spot")          // center of padded ruler = pip 0
                        .onAppear {
                            // Small delay ensures layout is complete before scrolling
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
                                proxy.scrollTo("spot", anchor: .center)
                            }
                        }
                        .onChange(of: shouldCenter) { _, snap in
                            guard snap else { return }
                            isAutoScrolling = true
                            withAnimation(.easeInOut(duration: 1.2)) {
                                proxy.scrollTo("spot", anchor: .center)
                            }
                            shouldCenter = false
                            DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) {
                                isAutoScrolling = false
                            }
                        }
                }
            }
            // NSEvent monitor — detects scroll wheel events within the card bounds
            .overlay {
                ScrollWheelDetector {
                    guard !isAutoScrolling else { return }
                    lastInteraction = .now
                }
            }
        }
        // 1-second tick — triggers auto-center after 10s of inactivity
        .task {
            do {
                while true {
                    try await Task.sleep(for: .seconds(1))
                    if let last = lastInteraction,
                       Date.now.timeIntervalSince(last) >= 10 {
                        lastInteraction = nil
                        shouldCenter = true
                    }
                }
            } catch {}
        }
    }
}

// MARK: - Scroll Wheel Detector (NSViewRepresentable)

private struct ScrollWheelDetector: NSViewRepresentable {
    var onScroll: () -> Void

    func makeNSView(context: Context) -> ScrollWheelNSView {
        ScrollWheelNSView(onScroll: onScroll)
    }

    func updateNSView(_ nsView: ScrollWheelNSView, context: Context) {
        nsView.onScroll = onScroll
    }
}

private class ScrollWheelNSView: NSView {
    var onScroll: () -> Void
    private var monitor: Any?

    init(onScroll: @escaping () -> Void) {
        self.onScroll = onScroll
        super.init(frame: .zero)
        monitor = NSEvent.addLocalMonitorForEvents(matching: .scrollWheel) { [weak self] event in
            guard let self else { return event }
            let locationInView = self.convert(event.locationInWindow, from: nil)
            if self.bounds.contains(locationInView) {
                self.onScroll()
            }
            return event
        }
    }

    required init?(coder: NSCoder) { fatalError() }

    // Transparent to all hit testing — monitor fires independently of responder chain
    override func hitTest(_ point: NSPoint) -> NSView? { nil }

    deinit { if let m = monitor { NSEvent.removeMonitor(m) } }
}

// MARK: - Scenario Ruler

private struct ScenarioRuler: View {
    private let currentPrice: Double  = 85_200
    private let pipRange:     Int     = 10_000
    private let majorStep:    Int     = 1_000
    private let minorStep:    Int     =   200
    private let ptsPerMajor:  CGFloat = 100

    private var scale:       CGFloat { ptsPerMajor / CGFloat(majorStep) }
    private var canvasWidth: CGFloat { CGFloat(pipRange * 2) * scale }

    @State private var hoverX: CGFloat? = nil

    var body: some View {
        Canvas { ctx, size in
            let midY = size.height / 2
            let cx   = size.width / 2

            // ── Region background tint (drawn first, truly behind everything) ──
            // Compute exact x positions where payoff crosses zero
            let leftCrossPip  = -4000.0 + (500.0 / 850.0) * 2000.0   // ≈ -2824
            let rightCrossPip =  2000.0 + (350.0 / 850.0) * 2000.0   // ≈ +2824
            let leftCrossX    = cx + CGFloat(leftCrossPip)  * scale
            let rightCrossX   = cx + CGFloat(rightCrossPip) * scale
            let blueBase  = Color(red: 0.25, green: 0.55, blue: 1.0)
            let greenBase = OptionChainTheme.highlightGreen

            let blueGrad = GraphicsContext.Shading.linearGradient(
                Gradient(stops: [
                    .init(color: blueBase.opacity(0.01), location: 0.0),
                    .init(color: blueBase.opacity(0.04), location: 0.5),
                    .init(color: blueBase.opacity(0.01), location: 1.0),
                ]),
                startPoint: CGPoint(x: 0, y: 0),
                endPoint:   CGPoint(x: 0, y: size.height)
            )
            let greenGrad = GraphicsContext.Shading.linearGradient(
                Gradient(stops: [
                    .init(color: greenBase.opacity(0.01), location: 0.0),
                    .init(color: greenBase.opacity(0.04), location: 0.5),
                    .init(color: greenBase.opacity(0.01), location: 1.0),
                ]),
                startPoint: CGPoint(x: 0, y: 0),
                endPoint:   CGPoint(x: 0, y: size.height)
            )

            ctx.fill(Path(CGRect(x: 0,           y: 0, width: leftCrossX,               height: size.height)), with: blueGrad)
            ctx.fill(Path(CGRect(x: leftCrossX,  y: 0, width: rightCrossX - leftCrossX, height: size.height)), with: greenGrad)
            ctx.fill(Path(CGRect(x: rightCrossX, y: 0, width: size.width - rightCrossX, height: size.height)), with: blueGrad)

            // ── Payoff curve (drawn on top of bg, behind ticks) ──────────────
            // payoffAmp = minor tick halfH — both extremes pin exactly to minor tick bounds
            // Dual scale: positive side normalised to maxProfit, negative to maxLoss
            let payoffAmp: CGFloat = 21
            let maxProfit: Double  = 350
            let maxLoss:   Double  = 500

            var posPath = Path(), negPath = Path()
            var inPos = false, inNeg = false

            for pip in stride(from: -pipRange, through: pipRange, by: 50) {
                let x   = cx + CGFloat(pip) * scale
                let pnl = payoffPnl(pip: pip)
                let norm = pnl >= 0 ? pnl / maxProfit : pnl / maxLoss
                let y   = midY - CGFloat(norm) * payoffAmp

                if pnl >= 0 {
                    if inNeg {
                        negPath.addLine(to: CGPoint(x: x, y: midY)); negPath.closeSubpath()
                        inNeg = false; posPath.move(to: CGPoint(x: x, y: midY)); inPos = true
                    } else if !inPos {
                        posPath.move(to: CGPoint(x: x, y: midY)); inPos = true
                    }
                    posPath.addLine(to: CGPoint(x: x, y: y))
                } else {
                    if inPos {
                        posPath.addLine(to: CGPoint(x: x, y: midY)); posPath.closeSubpath()
                        inPos = false; negPath.move(to: CGPoint(x: x, y: midY)); inNeg = true
                    } else if !inNeg {
                        negPath.move(to: CGPoint(x: x, y: midY)); inNeg = true
                    }
                    negPath.addLine(to: CGPoint(x: x, y: y))
                }
            }
            let rightX = cx + CGFloat(pipRange) * scale
            if inPos { posPath.addLine(to: CGPoint(x: rightX, y: midY)); posPath.closeSubpath() }
            if inNeg { negPath.addLine(to: CGPoint(x: rightX, y: midY)); negPath.closeSubpath() }


            // Payoff curve
            var posLine = Path(), negLine = Path()
            var lineInPos = false, lineInNeg = false

            for pip in stride(from: -pipRange, through: pipRange, by: 50) {
                let x      = cx + CGFloat(pip) * scale
                let pnlVal = payoffPnl(pip: pip)
                let normVal = pnlVal >= 0 ? pnlVal / maxProfit : pnlVal / maxLoss
                let y      = midY - CGFloat(normVal) * payoffAmp
                let cross  = CGPoint(x: x, y: midY)

                if pnlVal >= 0 {
                    if lineInNeg {
                        negLine.addLine(to: cross)
                        lineInNeg = false
                        posLine.move(to: cross)
                        lineInPos = true
                    } else if !lineInPos {
                        posLine.move(to: CGPoint(x: x, y: y))
                        lineInPos = true
                    }
                    posLine.addLine(to: CGPoint(x: x, y: y))
                } else {
                    if lineInPos {
                        posLine.addLine(to: cross)
                        lineInPos = false
                        negLine.move(to: cross)
                        lineInNeg = true
                    } else if !lineInNeg {
                        negLine.move(to: CGPoint(x: x, y: y))
                        lineInNeg = true
                    }
                    negLine.addLine(to: CGPoint(x: x, y: y))
                }
            }

            ctx.stroke(posLine, with: .color(.white.opacity(0.20)), style: StrokeStyle(lineWidth: 0.5, dash: [2, 2]))
            ctx.stroke(negLine, with: .color(.white.opacity(0.20)), style: StrokeStyle(lineWidth: 0.5, dash: [2, 2]))

            // Baseline — white gradient from centre outward
            ctx.fill(
                Path(CGRect(x: 0, y: midY - 0.5, width: size.width, height: 1)),
                with: .linearGradient(
                    Gradient(stops: [
                        .init(color: .clear,                    location: 0.0),
                        .init(color: .white.opacity(0.6),       location: 0.5),
                        .init(color: .clear,                    location: 1.0),
                    ]),
                    startPoint: CGPoint(x: 0,          y: midY),
                    endPoint:   CGPoint(x: size.width, y: midY)
                )
            )

            // Ticks & labels
            for pip in stride(from: -pipRange, through: pipRange, by: minorStep) {
                let x        = cx + CGFloat(pip) * scale
                let isMajor    = pip % majorStep == 0
                let isCenter   = pip == 0
                let isHighlit  = [0, 1000, -1000, 3000, -3000, 6000, -6000].contains(pip)

                let halfH: CGFloat = isCenter ? 36 : (isMajor ? 28 : 21)
                let alpha:  Double = isHighlit ? 1.0 : (isMajor ? 0.50 : 0.18)
                let lw:    CGFloat = isCenter ? 1.5 : 1.0

                var tick = Path()
                tick.move(to:    CGPoint(x: x, y: midY - halfH))
                tick.addLine(to: CGPoint(x: x, y: midY + halfH))
                let tickColor: Color = isCenter ? OptionChainTheme.highlightGreen : .white
                ctx.stroke(tick, with: .color(tickColor.opacity(alpha)), lineWidth: lw)

                guard isMajor else { continue }

                let price = currentPrice + Double(pip)
                ctx.draw(
                    Text(formatK(price))
                        .font(.system(size: 11, weight: isCenter ? .semibold : .regular))
                        .foregroundColor(isCenter ? OptionChainTheme.highlightGreen : (isHighlit ? .white : Color(white: 0.55))),
                    at: CGPoint(x: x, y: midY - halfH - 11),
                    anchor: .center
                )

                let pipStr = isCenter ? "0" : (pip > 0 ? "+\(pip)" : "\(pip)")
                ctx.draw(
                    Text(pipStr)
                        .font(.system(size: 11, weight: isCenter ? .semibold : .regular))
                        .foregroundColor(isCenter ? OptionChainTheme.highlightGreen : (isHighlit ? .white : Color(white: 0.45))),
                    at: CGPoint(x: x, y: midY + halfH + 11),
                    anchor: .center
                )
            }

            // ── Breakeven & Liquidation marker tags ──────────────────────────
            let beColor  = Color(red: 0.25, green: 0.55, blue: 1.0)
            let liqColor = Color(red: 0.76, green: 0.50, blue: 0.88)

            let markers: [(x: CGFloat, label: String, color: Color)] = [
                (leftCrossX,                       "BE",  beColor),
                (rightCrossX,                      "BE",  beColor),
                (cx + CGFloat(-4000) * scale,      "LIQ", liqColor),
                (cx + CGFloat( 4000) * scale,      "LIQ", liqColor),
            ]

            for m in markers {
                // Dashed vertical line full height
                var markerLine = Path()
                markerLine.move(to:    CGPoint(x: m.x, y: 0))
                markerLine.addLine(to: CGPoint(x: m.x, y: size.height))
                ctx.stroke(markerLine, with: .color(m.color.opacity(1.0)),
                           style: StrokeStyle(lineWidth: 1, dash: [3, 3]))

                // Tag at top of marker line
                let mTagW: CGFloat = m.label == "BE" ? 24 : 28
                let mTagH: CGFloat = 14
                let mTagRect = CGRect(x: m.x - mTagW / 2, y: 4, width: mTagW, height: mTagH)
                ctx.fill(Path(roundedRect: mTagRect, cornerRadius: 3),
                         with: .color(m.color.opacity(0.18)))
                ctx.stroke(Path(roundedRect: mTagRect, cornerRadius: 3),
                           with: .color(m.color.opacity(0.70)), lineWidth: 1)
                ctx.draw(
                    Text(m.label)
                        .font(.system(size: 9, weight: .semibold))
                        .foregroundColor(m.color),
                    at: CGPoint(x: m.x, y: 4 + mTagH / 2), anchor: .center
                )
            }

            // CMP tag — below pip "0" label
            let tagW: CGFloat = 40
            let tagH: CGFloat = 14
            let tagRect = CGRect(x: cx - tagW / 2, y: midY + 54, width: tagW, height: tagH)
            ctx.fill(Path(roundedRect: tagRect, cornerRadius: 4),
                     with: .color(OptionChainTheme.highlightGreen.opacity(0.20)))
            ctx.stroke(Path(roundedRect: tagRect, cornerRadius: 4),
                       with: .color(OptionChainTheme.highlightGreen.opacity(0.7)), lineWidth: 0.5)
            ctx.draw(
                Text("CMP").font(.system(size: 11, weight: .semibold))
                    .foregroundColor(OptionChainTheme.highlightGreen),
                at: CGPoint(x: cx, y: midY + 54 + tagH / 2), anchor: .center
            )

            // ── Hover crosshair + tooltip ────────────────────────────────────
            if let hx = hoverX {
                let pip     = Int(round((hx - cx) / scale))
                let pnl     = payoffPnl(pip: pip)
                let prob    = probabilityAtPip(pip)
                let normVal = pnl >= 0 ? pnl / maxProfit : pnl / maxLoss
                let dotY    = midY - CGFloat(normVal) * payoffAmp
                let dotColor: Color = pnl >= 0 ? OptionChainTheme.highlightGreen
                                                : Color(red: 0.25, green: 0.55, blue: 1.0)

                // Crosshair line
                var crosshair = Path()
                crosshair.move(to:    CGPoint(x: hx, y: 0))
                crosshair.addLine(to: CGPoint(x: hx, y: size.height))
                ctx.stroke(crosshair, with: .color(.white.opacity(0.25)), lineWidth: 0.5)

                // Dot on payoff curve
                let r: CGFloat = 3
                ctx.fill(Path(ellipseIn: CGRect(x: hx - r, y: dotY - r, width: r * 2, height: r * 2)),
                         with: .color(dotColor))

                // Tooltip box
                let tipW: CGFloat = 160
                let tipH: CGFloat = 96
                let gap:  CGFloat = 10
                let tx = hx + gap + tipW > size.width ? hx - gap - tipW : hx + gap
                let ty = max(4, min(size.height - tipH - 4, midY - tipH / 2))
                let tipRect = CGRect(x: tx, y: ty, width: tipW, height: tipH)
                let midTipX = tx + tipW / 2

                ctx.fill(Path(roundedRect: tipRect, cornerRadius: 6),
                         with: .color(Color(white: 0.06).opacity(0.94)))
                ctx.stroke(Path(roundedRect: tipRect, cornerRadius: 6),
                           with: .color(.white.opacity(0.10)), lineWidth: 0.5)

                let pipLabel   = pip == 0 ? "@ CMP" : (pip > 0 ? "+\(pip) pips" : "\(pip) pips")
                let priceLabel = formatK(currentPrice + Double(pip))
                let pnlLabel   = pnl >= 0 ? String(format: "+$%.0f", pnl)
                                          : String(format: "-$%.0f", abs(pnl))
                let probLabel  = String(format: "%.1f%%", prob * 100)

                ctx.draw(Text(pipLabel)
                    .font(.system(size: 13, weight: .semibold)).foregroundColor(.white),
                         at: CGPoint(x: midTipX, y: ty + 14), anchor: .center)
                ctx.draw(Text(priceLabel)
                    .font(.system(size: 12)).foregroundColor(Color(white: 0.55)),
                         at: CGPoint(x: midTipX, y: ty + 32), anchor: .center)
                ctx.draw(Text("P&L  \(pnlLabel)")
                    .font(.system(size: 12, weight: .medium)).foregroundColor(dotColor),
                         at: CGPoint(x: midTipX, y: ty + 50), anchor: .center)
                ctx.draw(Text("Prob  \(probLabel)")
                    .font(.system(size: 12)).foregroundColor(Color(white: 0.50)),
                         at: CGPoint(x: midTipX, y: ty + 68), anchor: .center)
            }
        }
        .frame(width: canvasWidth, height: 140)
        .contentShape(Rectangle())
        .onContinuousHover { phase in
            switch phase {
            case .active(let location): hoverX = location.x
            case .ended:               hoverX = nil
            }
        }
    }

    private func formatK(_ value: Double) -> String {
        String(format: "%.1fk", value / 1_000)
    }

    /// One-tailed probability of price moving at least |pip| pips from CMP.
    /// Uses normal distribution with ~1.76% daily vol (σ ≈ 1 500 pips at 85 200).
    private func probabilityAtPip(_ pip: Int) -> Double {
        let sigma: Double = 1_500
        let z = abs(Double(pip)) / sigma
        return 0.5 * erfc(z / 2.0.squareRoot())
    }

    /// Mock iron condor payoff: short ±2k, long ±4k, max profit $350, max loss -$500
    private func payoffPnl(pip: Int) -> Double {
        let longPut   = -4_000, shortPut  = -2_000
        let shortCall =  2_000, longCall  =  4_000
        let maxProfit =  350.0, maxLoss   = -500.0
        switch pip {
        case ..<longPut:
            return maxLoss
        case longPut..<shortPut:
            let t = Double(pip - longPut) / Double(shortPut - longPut)
            return maxLoss + (maxProfit - maxLoss) * t
        case shortPut...shortCall:
            return maxProfit
        case shortCall..<longCall:
            let t = Double(pip - shortCall) / Double(longCall - shortCall)
            return maxProfit + (maxLoss - maxProfit) * t
        default:
            return maxLoss
        }
    }
}
