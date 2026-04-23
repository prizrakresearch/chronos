//
//  MainContentView.swift
//  chronos
//
//  Created by Adyot Huria on 28/02/26.
//

import SwiftUI

struct MiddleContentView: View {
    var body: some View {
        GeometryReader { geo in   // 👈 CORRECT PLACE

            VStack(spacing: 0) {
                AlertBarView()

                MonitorView2(
                    availableWidth: geo.size.width
                )
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
    }
}

#Preview {
    MiddleContentView()
}
