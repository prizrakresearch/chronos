//
//  chronosApp.swift
//  chronos
//
//  Created by Adyot Huria on 28/02/26.
//

import SwiftUI

@main
struct YourApp: App {
    var body: some Scene {
        /*WindowGroup {
            RootView()
                .frame(
                    maxWidth: .infinity,
                    maxHeight: .infinity
                )
        }
        .windowStyle(.hiddenTitleBar)
        
        WindowGroup(id: "option-chain") {
            OptionChainView()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .windowStyle(.hiddenTitleBar)*/
        
        WindowGroup(id: "dashboard") {
            DashboardView()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .windowStyle(.hiddenTitleBar)
    }
}
