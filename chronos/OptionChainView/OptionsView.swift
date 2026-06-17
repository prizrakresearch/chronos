import SwiftUI

// MARK: - Options Content View
//
// This is the scrollable content area for the Options tab.
// The outer shell (LeftSideBar, TopBar, BottomBar, RightSideBar)
// is owned by MonitorView so tab switching works correctly.
// Add new cards here as they are built out.

struct OptionsView: View {
    var body: some View {
        GeometryReader { proxy in
            let q = proxy.size.width / 4
            ScrollView {
                VStack(spacing: 0) {

                    // ── Row 1: Underlying · IV Stats · OI Stats · Controls ──
                    HStack(alignment: .top, spacing: 0) {
                        UnderlyingCard()
                            .frame(width: q)
                        IVCard()
                            .frame(width: q)
                        OpenInterestCard()
                            .frame(width: q)
                        MarketDepthCard()
                            .frame(width: q)
                    }

                    // ── Row 2: IV Skew ──────────────────────────────────
                    HStack(alignment: .top, spacing: 0) {
                        IVSkewCard()
                            .frame(width: q * 2)
                        Spacer(minLength: 0)
                    }

                }
                .frame(maxWidth: .infinity)
            }
            .frame(height: proxy.size.height)
            .scrollIndicators(.hidden)
        }
    }
}
