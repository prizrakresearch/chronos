import SwiftUI

struct DashboardView: View {
    @State private var isConnected: Bool = false
    @State private var activeTab: DashboardTab = .monitor

    var body: some View {
        HStack(spacing: 0) {
            DashboardSidebar(activeTab: $activeTab)
            VStack(spacing: 0) {
                TopBar(isConnected: isConnected)
                GeometryReader { proxy in
                    let q = proxy.size.width / 4
                    VStack(spacing: 0) {
                        ScrollView {
                            VStack(spacing: 0) {
                                HStack(alignment: .top, spacing: 0) {
                                    PnLCard()
                                        .frame(width: q)
                                    PerformanceCard()
                                        .frame(width: q)
                                    GreeksCard()
                                        .frame(width: q)
                                    ActionsCard()
                                        .frame(width: q)
                                }
                                HStack(alignment: .top, spacing: 0) {
                                    RiskCard()
                                        .frame(width: q * 3)
                                    AccountCard()
                                        .frame(width: q)
                                }
                                HStack(alignment: .top, spacing: 0) {
                                    ScenarioAnalysisCard()
                                        .frame(width: q * 4)
                                }
                                HStack(alignment: .top, spacing: 0) {
                                    PositionsCard()
                                        .frame(width: q * 4)
                                }
                                HStack(alignment: .top, spacing: 0) {
                                    TradeHistoryCard()
                                        .frame(width: q * 3)
                                    TradeActivityCard()
                                        .frame(width: q)
                                    Color.clear
                                        
                                }
                            }
                            .frame(maxWidth: .infinity)
                        }
                        .frame(height: proxy.size.height)
                        .scrollIndicators(.hidden)
                    }
                }
                StatusBarView(isConnected: isConnected)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            RightPanel()
        }
        .background(Color.black)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
