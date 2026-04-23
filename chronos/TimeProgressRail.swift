//
//  TImeProgressRail.swift
//  chronos
//
//  Created by Adyot Huria on 28/02/26.
//
import SwiftUI

// MARK: - Models

struct TimeEventMarker: Identifiable {
    let id = UUID()
    let hourFraction: CGFloat      // 9.25, 15.5, 17.5 etc
    let label: String
    let color: Color
    let iconName: String?          // asset name (optional)
}

// MARK: - Market Event Definitions

enum Markets {

    static let delta: [TimeEventMarker] = [
        TimeEventMarker(
            hourFraction: 17.5,        // 5:30 PM
            label: "Expiry",
            color: .orange,
            iconName: "DeltaExchangeLogo"
        )
    ]

    static let binance: [TimeEventMarker] = [
        TimeEventMarker(
            hourFraction: 13.5,        // 5:30 PM
            label: "Expiry",
            color: .yellow,
            iconName: "binance-logo"
        )
    ]
    
    static let india: [TimeEventMarker] = [
        TimeEventMarker(
            hourFraction: 9.25,        // 9:15 AM
            label: " Open",
            color: .orange,
            iconName: "india-flag"
        ),
        TimeEventMarker(
            hourFraction: 15.5,        // 3:30 PM
            label: " Close",
            color: .orange,
            iconName: "india-flag"
        )
    ]
}

struct TimeSidebarRail: View {

    let events: [TimeEventMarker]   // 👈 injected

    @State private var blink = false

    private let railWidth: CGFloat = 2
    private let markerSize: CGFloat = 8

    // MARK: - Time
    @State private var now = Date()

    private var progress: CGFloat {
        let cal = Calendar.current
        let h = cal.component(.hour, from: now)
        let m = cal.component(.minute, from: now)
        return CGFloat(h * 60 + m) / (24 * 60)
    }

    private let markers: [(Int, String)] = [
        (0, "12 AM"),
        (6, "6 AM"),
        (12, "12 PM"),
        (18, "6 PM"),
        (24, "12 AM")
    ]

    // MARK: - Body
    var body: some View {
        GeometryReader { geo in
            HStack(alignment: .top) {

                ZStack(alignment: .topLeading) {

                    // Base rail
                    Rectangle()
                        .fill(Color.white.opacity(0.15))
                        .frame(width: railWidth)
                        .frame(maxHeight: .infinity)
                        .padding(.horizontal, 4)

                    // Progress rail
                    Rectangle()
                        .fill(Color.white.opacity(0.6))
                        .frame(
                            width: railWidth,
                            height: geo.size.height * progress
                        )
                        .frame(maxHeight: .infinity, alignment: .top)
                        .padding(.horizontal, 4)

                    // Time markers
                    ForEach(markers, id: \.0) { hour, label in
                        marker(hour: hour, label: label, height: geo.size.height)
                    }
                    
                    // Event markers (e.g. Delta expiry)
                    ForEach(events) { event in
                        eventMarker(
                            event: event,
                            height: geo.size.height
                        )
                    }

                    // Current time indicator
                    HStack(spacing: 4) {

                        Circle()
                            .fill(Color.green)
                            .frame(width: markerSize, height: markerSize)
                            .scaleEffect(blink ? 1.05 : 1.0)
                            .opacity(blink ? 0.6 : 1.0)
                            .shadow(color: .green.opacity(0.6), radius: 4)
                            .animation(
                                .easeInOut(duration: 1).repeatForever(autoreverses: true),
                                value: blink
                            )

                        Text(currentTimeLabel)
                            .font(.system(size: 11, weight: .medium))
                            .foregroundColor(.green)
                            .tracking(0.3)
                            .opacity(blink ? 0.8 : 1.0)
                            .shadow(color: .green.opacity(0.6), radius: 4)
                            .animation(
                                .easeInOut(duration: 1).repeatForever(autoreverses: true),
                                value: blink
                            )
                    }
                    .offset(
                        x: railWidth / 2,
                        y: (geo.size.height * progress) - (markerSize / 2)
                    )
                    .onAppear {
                        blink = true
                    }
                }
                .frame(width: 90)
                .frame(maxHeight: .infinity)

                Spacer()
            }
        }
    }

    // MARK: - Marker Builder
    private func marker(hour: Int, label: String, height: CGFloat) -> some View {
        let progress = CGFloat(hour) / 24
        let y = (height * progress) - (markerSize / 2)

        return HStack(spacing: 8) {
            Circle()
                .fill(Color.white)
                .frame(width: markerSize, height: markerSize)

            Text(label)
                .font(.system(size: 11))
                .foregroundColor(.gray)
                .opacity(0.5)
        }
        .offset(x: railWidth / 2, y: y)
    }
    
    private var currentTimeLabel: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "h:mm a"
        return formatter.string(from: now)
    }
    
    private func eventMarker(
        event: TimeEventMarker,
        height: CGFloat
    ) -> some View {

        let y = (height * (event.hourFraction / 24)) - (markerSize / 2)

        return HStack(spacing: 8) {
            Circle()
                .fill(event.color)
                .frame(width: markerSize, height: markerSize)

            HStack(spacing: 4) {
                if let icon = event.iconName {
                    Image(icon)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 14, height: 14)
                }

                Text(event.label)
                    .font(.system(size: 10))
            }
            .foregroundColor(event.color)
        }
        .offset(x: railWidth / 2, y: y)
    }
}
