//
//  HoverDetector.swift
//  chronos
//
//  Created by Adyot Huria on 07/03/26.
//

//
//  HoverDetector.swift
//  chronos
//

import SwiftUI

struct HoverDetector: NSViewRepresentable {
    let onHover: (Bool) -> Void

    func makeNSView(context: Context) -> NSView {
        let view = HoverView()
        view.onHover = onHover
        return view
    }

    func updateNSView(_ nsView: NSView, context: Context) {}

    class HoverView: NSView {
        var onHover: ((Bool) -> Void)?

        override func updateTrackingAreas() {
            super.updateTrackingAreas()
            trackingAreas.forEach { removeTrackingArea($0) }
            addTrackingArea(NSTrackingArea(
                rect: bounds,
                options: [.mouseEnteredAndExited, .activeAlways],
                owner: self,
                userInfo: nil
            ))
        }

        override func mouseEntered(with event: NSEvent) {
            var t = Transaction()
            t.disablesAnimations = true
            withTransaction(t) { onHover?(true) }
        }

        override func mouseExited(with event: NSEvent) {
            var t = Transaction()
            t.disablesAnimations = true
            withTransaction(t) { onHover?(false) }
        }
    }
}
