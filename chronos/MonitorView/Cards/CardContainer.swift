//
//  CardContainer.swift
//  chronos
//
//  Reusable card shell: title header → content.
//  All dashboard cards should use this as their outer wrapper.
//

import SwiftUI

struct CardContainer<Content: View>: View {
    let title: String
    var trailing: AnyView? = nil
    var headerPadding: CGFloat = 16
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {

            // Header: full-width dim line at bottom, text-width white accent on top of it
            HStack(spacing: 0) {
                Text(title)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(OptionChainTheme.textPrimary)
                    .background(alignment: .bottom) {
                        Rectangle()
                            .fill(Color.white)
                             .frame(height: 1)
                            .offset(y: 12)
                            
                    }
                Spacer()
                if let trailing {
                    trailing
                }
            }
            .padding(.horizontal, headerPadding)
            .frame(height: 40)
            .background(OptionChainTheme.secondaryBackground)
            .overlay(alignment: .bottom) {
                Rectangle()
                    .fill(Color.white.opacity(0.07))
                    .frame(height: 1)
            }

            // Body
            content
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(ChronosColor.background1)
        .overlay {
            Canvas { ctx, size in
                let c = Color.white.opacity(0.07)
                // right edge
                ctx.fill(Path(CGRect(x: size.width - 1, y: 0, width: 1, height: size.height)), with: .color(c))
                // bottom edge
                ctx.fill(Path(CGRect(x: 0, y: size.height - 1, width: size.width, height: 1)), with: .color(c))
            }
            .allowsHitTesting(false)
        }
    }
}
