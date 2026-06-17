import SwiftUI

struct RightSideBar: View {
    @State private var isExpanded: Bool = false
    @State private var panelWidth: CGFloat = 200
    @State private var dragStartWidth: CGFloat = 260

    var body: some View {
        HStack(spacing: 0) {
            // Drag handle on left edge
            Rectangle()
                .fill(Color.white.opacity(0.08))
                .frame(width: 1)
                .contentShape(Rectangle())
                .onHover { hovering in
                    if hovering && isExpanded {
                        NSCursor.resizeLeftRight.push()
                    } else {
                        NSCursor.pop()
                    }
                }
                .gesture(
                    DragGesture(minimumDistance: 2)
                        .onChanged { value in
                            guard isExpanded else { return }
                            let newWidth = dragStartWidth - value.translation.width
                            panelWidth = min(max(newWidth, 200), 400)
                        }
                        .onEnded { value in
                            panelWidth = min(max(dragStartWidth - value.translation.width, 200), 400)
                            dragStartWidth = panelWidth
                        }
                )

            VStack(spacing: 0) {
                // Header — always visible
                HStack {
                    if isExpanded {
                        Text("System Status")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(.white)
                            .transition(.opacity.combined(with: .move(edge: .trailing)))
                        Spacer()
                    }

                    Button {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            isExpanded.toggle()
                        }
                    } label: {
                        Image(systemName: "sidebar.right")
                            .font(.system(size: 18, weight: .medium))
                            .foregroundColor(.gray.opacity(0.4))
                            .frame(width: 36, height: 36)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.borderless)
                    .focusable(false)
                }
                .frame(height: 44)
                .padding(.horizontal, isExpanded ? 16 : 0)
                .frame(maxWidth: .infinity)

                Rectangle()
                    .fill(Color.white.opacity(0.08))
                    .frame(height: 1)

                if isExpanded {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 0) {
                            EngineStatusView()
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                    }
                    .scrollIndicators(.hidden)
                    .transition(.opacity)
                } else {
                    ScrollView {
                        CollapsedStatusView()
                    }
                    .scrollIndicators(.hidden)
                }

                Spacer()
            }
            .frame(width: isExpanded ? panelWidth : 44)
        }
        .background(ChronosColor.background1)
        .clipped()
    }
}

// MARK: - Collapsed Status View
struct CollapsedStatusView: View {
    var body: some View {
        VStack(spacing: 0) {
            // Engines
            CollapsedTextItem(name: "CSE", color: .green, time: "14h")
            CollapsedTextItem(name: "CLE", color: .green, time: "14h")
            CollapsedTextItem(name: "CAE", color: .green, time: "14h")
            CollapsedTextItem(name: "COE", color: .green, time: "14h")
            CollapsedTextItem(name: "CGE", color: .green, time: "14h")
            CollapsedTextItem(name: "CRE", color: .green, time: "14h")
            CollapsedTextItem(name: "CIE", color: .green, time: "14h")
            CollapsedTextItem(name: "CTE", color: .green, time: "14h")
            CollapsedTextItem(name: "CPE", color: .green, time: "14h")

            collapsedDivider

            // Exchanges
            CollapsedLogoItem(logoName: "DeltaExchangeLogo", color: .green, time: "Now")
            CollapsedLogoItem(logoName: "binance-logo",       color: .green, time: "0m")
            CollapsedLogoItem(logoName: "Dhan",               color: .red,   time: "NA")
            CollapsedLogoItem(logoName: "Nse",                color: .green, time: "0m")
            CollapsedLogoItem(logoName: "Angelone",           color: .green, time: "0m")

            collapsedDivider

            // Network
            CollapsedNetworkItem(color: .purple, ping: "5m", upload: "90M", download: "120M")

            collapsedDivider

            // Mac Mini
            CollapsedTextItem(name: "MAC", color: .blue, time: "15h")
        }
        .frame(width: 44)
        .padding(.vertical, 8)
    }

    private var collapsedDivider: some View {
        Rectangle()
            .fill(Color.white.opacity(0.06))
            .frame(height: 1)
            .padding(.vertical, 6)
    }
}

// MARK: - Collapsed Text Item (engines, network, mac)
private struct CollapsedTextItem: View {
    let name: String
    let color: Color
    let time: String

    var body: some View {
        VStack(spacing: 3) {
            Text(name)
                .font(.system(size: 9, weight: .semibold))
                .foregroundColor(.white.opacity(0.4))
            HStack(spacing: 3) {
                Circle()
                    .fill(color.opacity(0.6))
                    .frame(width: 5, height: 5)
                Text(time)
                    .font(.system(size: 9))
                    .foregroundColor(.gray.opacity(0.6))
            }
        }
        .frame(width: 44)
        .padding(.vertical, 7)
    }
}

// MARK: - Collapsed Logo Item (exchanges)
private struct CollapsedLogoItem: View {
    let logoName: String
    let color: Color
    let time: String

    var body: some View {
        VStack(spacing: 3) {
            Image(logoName)
                .resizable()
                .scaledToFit()
                .frame(width: 16, height: 16)
                .grayscale(1.0)
                .opacity(0.6)
            HStack(spacing: 3) {
                Circle()
                    .fill(color.opacity(0.6))
                    .frame(width: 5, height: 5)
                Text(time)
                    .font(.system(size: 9))
                    .foregroundColor(.gray.opacity(0.6))
            }
        }
        .frame(width: 44)
        .padding(.vertical, 7)
    }
}

// MARK: - Collapsed Network Item
private struct CollapsedNetworkItem: View {
    let color: Color
    let ping: String
    let upload: String
    let download: String

    var body: some View {
        VStack(spacing: 3) {
            Image(systemName: "bolt.horizontal.fill")
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(.white.opacity(0.6))
            HStack(spacing: 3) {
                Circle()
                    .fill(color.opacity(0.6))
                    .frame(width: 5, height: 5)
                Text(ping)
                    .font(.system(size: 9))
                    .foregroundColor(.gray.opacity(0.6))
            }
            Text("↑ \(upload)")
                .font(.system(size: 9))
                .foregroundColor(.gray.opacity(0.6))
            Text("↓ \(download)")
                .font(.system(size: 9))
                .foregroundColor(.gray.opacity(0.6))
        }
        .frame(width: 44)
        .padding(.vertical, 7)
    }
}

// MARK: - Collapsed Icon Item (SF Symbol)
private struct CollapsedIconItem: View {
    let icon: String
    let color: Color
    let time: String

    var body: some View {
        VStack(spacing: 3) {
            Image(systemName: icon)
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(.white)
            HStack(spacing: 3) {
                Circle()
                    .fill(color)
                    .frame(width: 5, height: 5)
                Text(time)
                    .font(.system(size: 9))
                    .foregroundColor(.gray.opacity(0.6))
            }
        }
        .frame(width: 44)
        .padding(.vertical, 7)
    }
}

#Preview {
    RightSideBar()
        .frame(height: 800)
        .background(Color.black)
}
