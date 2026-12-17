//
//  Haptics.swift
//  MemoryLand
//
//  Created by Anara Arman on 17.12.2026.
//

import UIKit

/// Small vibrations that make taps feel real (only on a real iPhone, the simulator can't vibrate).
enum Haptics {

    /// Light tap: hearts, switching friends, choosing a pin.
    static func tap() {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }

    /// "Done!" feeling: a memory was saved or deleted.
    static func success() {
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }
}
