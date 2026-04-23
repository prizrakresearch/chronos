//
//  LeftNavView.swift
//  chronos
//
//  Created by Adyot Huria on 28/02/26.
//

import SwiftUI

struct LeftNavView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            
            // App Branding
            HStack(alignment: .top, spacing: 8) {
                Image("Chronos(Dark)")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 22, height: 22)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("Project Chronos")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(.bottom, 4)
                    
                    Text("BY PRIZRAK RESEARCH")
                        .font(.custom("PlayfairDisplay-Bold", size: 9))
                        .foregroundColor(.gray)
                        .tracking(0.5)
                }
            }
            .padding(.bottom, 24)
            
            // Navigation Tab Items
            VStack(spacing: 4) {
                NavItem(title: "Monitor", systemImage: "waveform.path.ecg", isActive: true)
                NavItem(title: "Payoffs", systemImage: "chart.line.uptrend.xyaxis")
                NavItem(title: "Orders", systemImage: "list.bullet.rectangle")
                NavItem(title: "Risk Matrix", systemImage: "exclamationmark.triangle")
                NavItem(title: "Config", systemImage: "gearshape")
            }
            
            Spacer()
            
            Divider()
                .background(Color.white.opacity(0.08))
                .padding(.vertical, 15)
            EngineStatusView()
        }
        .padding(16)
        .frame(width: 220)
        .background(ChronosColor.background1)
        .overlay(
            Rectangle()
                .frame(width: 1)
                .foregroundColor(Color.white.opacity(0.08)),
            alignment: .trailing
        )
    }
}
