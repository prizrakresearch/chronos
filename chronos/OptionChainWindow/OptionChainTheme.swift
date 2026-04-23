//
//  OptionChainTheme.swift
//  chronos
//

import SwiftUI

enum OptionChainTheme {
    // Defines the central font for the Option Chain Window
    static var fontName = "Inter" // Can be easily swapped with "Onest" or "Aptos"
    
    // Adaptive colors supporting both Dark and Light modes
    static let background = Color(NSColor(name: nil) { appearance in
        return appearance.name == .darkAqua ? NSColor(red: 4/255, green: 4/255, blue: 4/255, alpha: 1) : NSColor.white
    })
    
    static let secondaryBackground = Color(NSColor(name: nil) { appearance in
        return appearance.name == .darkAqua ? NSColor(red: 10/255, green: 10/255, blue: 10/255, alpha: 1) : NSColor(white: 0.95, alpha: 1)
    })
    
    static let textPrimary = Color(NSColor(name: nil) { appearance in
        return appearance.name == .darkAqua ? NSColor.white : NSColor.black
    })
    
    static let textSecondary = Color(NSColor(name: nil) { appearance in
        return appearance.name == .darkAqua ? NSColor(white: 0.6, alpha: 1) : NSColor.darkGray
    })
    
    static let border = Color(NSColor(name: nil) { appearance in
        return appearance.name == .darkAqua ? NSColor(white: 0.2, alpha: 1) : NSColor(white: 0.8, alpha: 1)
    })
    
    // Semantic colors tailored for clear visibility in both modes
    static let callColor = Color(NSColor(name: nil) { appearance in
        return appearance.name == .darkAqua ? NSColor(red: 34/255, green: 197/255, blue: 94/255, alpha: 1) : NSColor(red: 21/255, green: 128/255, blue: 61/255, alpha: 1) // Green
    })
    
    static let putColor = Color(NSColor(name: nil) { appearance in
        return appearance.name == .darkAqua ? NSColor(red: 239/255, green: 68/255, blue: 68/255, alpha: 1) : NSColor(red: 185/255, green: 28/255, blue: 28/255, alpha: 1) // Red
    })
    
    static let highlightGreen = callColor
    static let highlightRed = putColor
    
    // Subtle tinted text colors for data rows
    static let callTextTint = Color(NSColor(name: nil) { appearance in
        return appearance.name == .darkAqua
            ? NSColor(red: 245/255, green: 252/255, blue: 248/255, alpha: 1) // 15% mix with white
            : NSColor(red: 8/255, green: 51/255, blue: 24/255, alpha: 1) // 40% mix with black
    })
    
    static let putTextTint = Color(NSColor(name: nil) { appearance in
        return appearance.name == .darkAqua 
            ? NSColor(red: 253/255, green: 227/255, blue: 227/255, alpha: 1)
            : NSColor(red: 74/255, green: 11/255, blue: 11/255, alpha: 1)
    })
    
    // Status Colors (Connection/Error)
    static let errorStatusBackground = Color(NSColor(name: nil) { appearance in
        return appearance.name == .darkAqua ? NSColor(red: 45/255, green: 15/255, blue: 20/255, alpha: 1) : NSColor(red: 253/255, green: 232/255, blue: 232/255, alpha: 1)
    })
    
    static let errorStatusText = Color(NSColor(name: nil) { appearance in
        return appearance.name == .darkAqua ? NSColor(red: 225/255, green: 65/255, blue: 85/255, alpha: 1) : NSColor(red: 200/255, green: 30/255, blue: 40/255, alpha: 1)
    })
    
    static let connectedStatusBackground = Color(NSColor(name: nil) { appearance in
        return appearance.name == .darkAqua ? NSColor(red: 15/255, green: 45/255, blue: 20/255, alpha: 1) : NSColor(red: 232/255, green: 253/255, blue: 232/255, alpha: 1)
    })
    
    static let connectedStatusText = Color(NSColor(name: nil) { appearance in
        return appearance.name == .darkAqua ? NSColor(red: 65/255, green: 225/255, blue: 100/255, alpha: 1) : NSColor(red: 20/255, green: 160/255, blue: 50/255, alpha: 1)
    })
    
    // Returns a custom font with the selected font name
    static func font(size: CGFloat, weight: Font.Weight = .regular) -> Font {
        return .custom(fontName, size: size).weight(weight)
    }
}

#Preview {
    OptionChainView()
}
