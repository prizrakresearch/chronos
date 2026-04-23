import SwiftUI

enum DashboardTab {
    case monitor, charts, orders, signals, system
}

struct DashboardSidebar: View {
    @Binding var activeTab: DashboardTab
    @State private var isExpanded: Bool = false
    @State private var sidebarWidth: CGFloat = 200
    @State private var dragStartWidth: CGFloat = 200

    var body: some View {
        VStack(spacing: 0) {
            // Logo — tap to toggle
            HStack(spacing: 0) {
                Image("Chronos(Dark)")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 24, height: 24)
                    .frame(width: 44)

                if isExpanded {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(AppConstants.appName)
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(.white)
                        Text(AppConstants.orgName)
                            .font(.system(size: 9, weight: .medium))
                            .foregroundColor(.gray.opacity(0.5))
                            .tracking(0.3)
                    }
                    .transition(.opacity.combined(with: .move(edge: .leading)))
                    Spacer()
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .frame(height: 44)
            .onTapGesture {
                withAnimation(.easeInOut(duration: 0.2)) {
                    isExpanded.toggle()
                }
            }

            Rectangle()
                .fill(Color.white.opacity(0.08))
                .frame(height: 1)

            // Nav items
            VStack(spacing: 4) {
                SidebarIcon(icon: "chart.bar.fill",         label: "Monitor", tab: .monitor, activeTab: $activeTab, isExpanded: isExpanded)
                SidebarIcon(icon: "externaldrive",          label: "Options",  tab: .system,  activeTab: $activeTab, isExpanded: isExpanded)
                SidebarIcon(icon: "chart.xyaxis.line", label: "Charts", tab: .charts, activeTab: $activeTab, isExpanded: isExpanded)
                SidebarIcon(icon: "list.bullet.rectangle",  label: "Orders",  tab: .orders,  activeTab: $activeTab, isExpanded: isExpanded)
                SidebarIcon(icon: "waveform.path.ecg",      label: "Signals", tab: .signals, activeTab: $activeTab, isExpanded: isExpanded)
                SidebarIcon(icon: "externaldrive",          label: "System",  tab: .system,  activeTab: $activeTab, isExpanded: isExpanded)
            }
            .padding(.top, isExpanded ? 8 : 0)

            Spacer()

            Rectangle()
                .fill(Color.white.opacity(0.08))
                .frame(height: 1)

            // Bottom items
            VStack(spacing: 4) {
                Spacer().frame(height: 8)
                SidebarIconPlain(icon: "gearshape", label: "Settings", isExpanded: isExpanded)
                SidebarIconPlain(icon: "doc.text",  label: "Logs",     isExpanded: isExpanded)

                HStack(spacing: 0) {
                    Text(AppConstants.initials)
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(.white)
                        .frame(width: 28, height: 28)
                        .background(Color.white.opacity(0.12))
                        .clipShape(Circle())
                        .frame(width: 44)

                    if isExpanded {
                        Text(AppConstants.authorName)
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(.white)
                            .transition(.opacity.combined(with: .move(edge: .leading)))
                        Spacer()
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .frame(height: 44)
            }
            .padding(.bottom, 12)
        }
        .frame(width: isExpanded ? sidebarWidth : 44)
        .background(ChronosColor.background1)
        .overlay(alignment: .trailing) {
            Rectangle()
                .fill(Color.white.opacity(0.08))
                .frame(width: 1)
                .contentShape(Rectangle())                .onHover { hovering in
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
                            let newWidth = dragStartWidth + value.translation.width
                            sidebarWidth = min(max(newWidth, 200), 400)
                        }
                        .onEnded { value in
                            sidebarWidth = min(max(dragStartWidth + value.translation.width, 200), 400)
                            dragStartWidth = sidebarWidth
                        }
                )
        }
        .clipped()
    }
}

// MARK: - Nav Icon
struct SidebarIcon: View {
    let icon: String
    let label: String
    let tab: DashboardTab
    @Binding var activeTab: DashboardTab
    let isExpanded: Bool

    private var isActive: Bool { activeTab == tab }

    var body: some View {
        HStack(spacing: 0) {
            // Fixed 44px icon column — always centered, never moves
            Image(systemName: icon)
                .font(.system(size: 14, weight: isActive ? .semibold : .regular))
                .foregroundColor(isActive ? .white : .gray.opacity(0.4))
                .frame(width: 20, height: 20)
                .padding(8)
                .background(
                    Group {
                        if !isExpanded {
                            RoundedRectangle(cornerRadius: 4)
                                .fill(isActive ? Color.white.opacity(0.12) : Color.clear)
                        }
                    }
                )
                .frame(width: 44)

            if isExpanded {
                Text(label)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(isActive ? .white : .gray.opacity(0.4))
                    .transition(.opacity.combined(with: .move(edge: .leading)))
                Spacer()
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .frame(height: 44)
        .background(
            Group {
                if isExpanded {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(isActive ? Color.white.opacity(0.12) : Color.clear)
                        .padding(.horizontal, 8)
                }
            }
        )
        .contentShape(Rectangle())
        .onTapGesture { activeTab = tab }
    }
}

// MARK: - Plain Icon
struct SidebarIconPlain: View {
    let icon: String
    let label: String
    let isExpanded: Bool

    var body: some View {
        HStack(spacing: 0) {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .regular))
                .foregroundColor(.gray.opacity(0.4))
                .frame(width: 20, height: 20)
                .frame(width: 44)

            if isExpanded {
                Text(label)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(.gray.opacity(0.4))
                    .transition(.opacity.combined(with: .move(edge: .leading)))
                Spacer()
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .frame(height: 44)
    }
}


#Preview {
    Group {
        DashboardSidebar(activeTab: .constant(.monitor))
            .frame(height: 800)
            .background(Color.black)
    }
    .environment(\.colorScheme, .dark)
}
