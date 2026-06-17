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
        /*
        WindowGroup(id: "option-chain") {
            OptionChainView()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .windowStyle(.hiddenTitleBar)
        
        WindowGroup(id: "ddd") {
            MonitorView()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .windowStyle(.hiddenTitleBar)*/
        
        WindowGroup(id: "dashboard") {
            MonitorView()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        
        
    }
}
