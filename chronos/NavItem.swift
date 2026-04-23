//
//  NavItem.swift
//  chronos
//
//  Created by Adyot Huria on 28/02/26.
//

import SwiftUI

import SwiftUI

struct NavItem: View {
    let title: String
    let systemImage: String
    var isActive: Bool = false

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: systemImage)
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(isActive ? .white : .gray)
                .frame(width: 16) // keeps icons aligned

            Text(title)
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(isActive ? .white : .gray)

            Spacer()
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 10)
        .background(
            RoundedRectangle(cornerRadius: 5)
                .fill(isActive ? Color.white.opacity(0.08) : Color.clear)
        )
    }
}
