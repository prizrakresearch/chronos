//
//  AlertBar.swift
//  chronos
//
//  Created by Adyot Huria on 28/02/26.
//

import SwiftUI

struct AlertBarView: View {

    @State private var blink = false

    var body: some View {
        HStack {

            // 🔴 Blinking content
            HStack(spacing: 6) {
                Image(systemName: "exclamationmark.shield.fill")
                    .font(.system(size: 14))
                    .frame(width: 14)

                Text("Risk Parameters Breached ! Trades cannot be closed, please close the trades manually.")
                    .font(.system(size: 14, weight: .regular))
            }
            .foregroundColor(.red)
            .opacity(blink ? 0.6 : 1.0)
            .animation(
                .easeInOut(duration: 0.6).repeatForever(autoreverses: true),
                value: blink
            )

            Spacer()
        }
        .padding(.leading, 16)
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.black)
        .overlay(
            Rectangle()
                .fill(Color.white.opacity(0.1))
                .frame(height: 1.5),
            alignment: .bottom
        )
        .onAppear {
            blink = true
        }
    }
}

#Preview {
    AlertBarView()
}
