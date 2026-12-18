//
//  SwipeBackNavigationController.swift
//  MemoryLand
//
//  Created by Anara Arman on 18.12.2026.
//

import UIKit

/// Navigation controller that keeps the "swipe from the left edge to go back" gesture.
///
/// iOS turns this gesture off when a screen hides the navigation bar or uses its own back button,
/// and almost all our screens do. So the controller decides itself when the swipe may start:
/// only when there is a screen to go back to.
class SwipeBackNavigationController: UINavigationController, UIGestureRecognizerDelegate {

    override func viewDidLoad() {
        super.viewDidLoad()
        interactivePopGestureRecognizer?.isEnabled = true
        interactivePopGestureRecognizer?.delegate = self
    }

    func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        // on the first screen there is nothing to go back to (the swipe would freeze the app)
        viewControllers.count > 1
    }

    /// Lets the back swipe work together with scroll views and photo pages on the screen.
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer,
                           shouldBeRequiredToFailBy otherGestureRecognizer: UIGestureRecognizer) -> Bool {
        gestureRecognizer == interactivePopGestureRecognizer
    }
}
