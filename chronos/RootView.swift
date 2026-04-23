//
//  RootView.swift
//  chronos
//
//  Created by Adyot Huria on 28/02/26.
//
import SwiftUI

struct RootView: View {
    @Environment(\.openWindow) private var openWindow
    @State private var didOpen = false

    var body: some View {
        HStack(spacing: 0) {
            LeftNavView()
            MiddleContentView()
            RightSectionView()
        }
        .background(Color.black)
        .ignoresSafeArea()
        .onAppear {
            guard !didOpen else { return }
            didOpen = true
            openWindow(id: "option-chain")
        }
    }
}

#Preview {
    RootView()
}
