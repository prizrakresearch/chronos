//
//  RightSectionView.swift
//  chronos
//
//  Created by Adyot Huria on 28/02/26.
//

import SwiftUI

struct RightSectionView: View {
    var body: some View {
        HStack(spacing: 0) {
            // Divider
            Rectangle()
                .fill(Color.white.opacity(0.08))
                .frame(width: 1)
            
            VStack(){
                HStack(alignment: .top, spacing: 5) {
                    TimeSidebarRail(
                        events: Markets.delta + Markets.india + Markets.binance
                    ).padding(.top, 25).padding(.bottom, 15)
                }
                .padding(.leading, 0)
                .frame(width: 85)
                .padding(.horizontal, 5)
                
                //Option to turn on and off the options in the timeline.
                HStack(alignment: .center, spacing: 8) {
                    Image("india-flag")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 20, height: 20)
                    Image("DeltaExchangeLogo")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 15, height: 15)
                    Image("binance-logo")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 13, height: 13)
                }.padding(.leading, 5)
                    .padding(.bottom, 10)
            }
        }.background(ChronosColor.background2)
    }
}



#Preview {
    RootView()
}
