//
//  FloatingTabBarController.swift
//  MemoryLand
//
//  Created by Anara Arman on 17.12.2026.
//

import UIKit

/// Tabs in a white floating capsule above the bottom edge, like in Figma.
///
/// The system tab bar moves itself back to the bottom edge whenever it wants,
/// so it is hidden and replaced with our own view: a capsule with three buttons.
/// The buttons only change `selectedIndex`, the tab bar controller does the rest.
class FloatingTabBarController: UITabBarController {

    private let barHeight: CGFloat = 64
    private let sideInset: CGFloat = 36

    private let capsuleView = UIView()
    private var tabButtons: [UIButton] = []

    /// Tabs can also be changed from code (the "‹ Map" button in Discover),
    /// so the buttons are updated every time the selected tab changes.
    override var selectedIndex: Int {
        didSet { updateTabButtons() }
    }

    override var selectedViewController: UIViewController? {
        didSet { updateTabButtons() }
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        hideSystemTabBar()
        setUpCapsule()
        addTabButtons()
        updateTabButtons()

        // every screen keeps its content above the capsule
        for controller in viewControllers ?? [] {
            controller.additionalSafeAreaInsets.bottom = barHeight + 8

            // Swipe from the left edge to go back. iOS turns it off when the navigation bar
            // is hidden or the back button is our own, so we decide ourselves when it may start.
            if let navigation = controller as? UINavigationController {
                navigation.interactivePopGestureRecognizer?.isEnabled = true
                navigation.interactivePopGestureRecognizer?.delegate = self
            }
        }
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        // iOS can show its own tab bar again (for example when tabs change), so hide it every time
        hideSystemTabBar()
        // screens are added under it when tabs change, so keep the capsule on top
        view.bringSubviewToFront(capsuleView)
    }

    /// Hides the system tab bar, we draw our own capsule instead.
    /// Since iOS 18 `isHidden` alone is not enough: the tab bar controller has its own method for it.
    private func hideSystemTabBar() {
        if #available(iOS 18.0, *) {
            if !isTabBarHidden {
                setTabBarHidden(true, animated: false)
            }
        }
        tabBar.isHidden = true
        tabBar.alpha = 0
        tabBar.isUserInteractionEnabled = false
    }

    // MARK: - Capsule

    /// White capsule with a thin dark border and a soft shadow.
    private func setUpCapsule() {
        capsuleView.backgroundColor = .white
        capsuleView.layer.cornerRadius = barHeight / 2
        capsuleView.layer.borderWidth = 1
        capsuleView.layer.borderColor = Theme.titleDark.withAlphaComponent(0.8).cgColor
        capsuleView.layer.shadowColor = UIColor.black.cgColor
        capsuleView.layer.shadowOpacity = 0.25
        capsuleView.layer.shadowRadius = 12
        capsuleView.layer.shadowOffset = CGSize(width: 0, height: 4)
        capsuleView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(capsuleView)

        NSLayoutConstraint.activate([
            capsuleView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: sideInset),
            capsuleView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -sideInset),
            capsuleView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            capsuleView.heightAnchor.constraint(equalToConstant: barHeight)
        ])
    }

    /// One button per tab, with the icon and title from the storyboard's tab bar items.
    private func addTabButtons() {
        let stackView = UIStackView()
        stackView.axis = .horizontal
        stackView.distribution = .fillEqually
        stackView.translatesAutoresizingMaskIntoConstraints = false
        capsuleView.addSubview(stackView)

        NSLayoutConstraint.activate([
            stackView.leadingAnchor.constraint(equalTo: capsuleView.leadingAnchor, constant: 8),
            stackView.trailingAnchor.constraint(equalTo: capsuleView.trailingAnchor, constant: -8),
            stackView.topAnchor.constraint(equalTo: capsuleView.topAnchor),
            stackView.bottomAnchor.constraint(equalTo: capsuleView.bottomAnchor)
        ])

        for (index, controller) in (viewControllers ?? []).enumerated() {
            let button = UIButton(configuration: .plain())
            button.tag = index
            button.addTarget(self, action: #selector(tabTapped(_:)), for: .touchUpInside)
            button.accessibilityLabel = controller.tabBarItem.title
            tabButtons.append(button)
            stackView.addArrangedSubview(button)
        }
    }

    /// The open tab is rust, the others are grey (Sour Gummy titles like in Figma).
    private func updateTabButtons() {
        let items = (viewControllers ?? []).map { $0.tabBarItem }

        for button in tabButtons {
            guard button.tag < items.count, let item = items[button.tag] else { continue }
            let isSelected = button.tag == selectedIndex
            let color = isSelected ? Theme.rust : Theme.textGray

            var config = UIButton.Configuration.plain()
            config.image = item.image
            config.imagePlacement = .top
            config.imagePadding = 4
            config.preferredSymbolConfigurationForImage = UIImage.SymbolConfiguration(pointSize: 18, weight: .regular)
            config.baseForegroundColor = color
            var titleAttributes = AttributeContainer()
            titleAttributes.font = Theme.card(12)
            config.attributedTitle = AttributedString(item.title ?? "", attributes: titleAttributes)
            button.configuration = config
            button.accessibilityTraits = isSelected ? [.button, .selected] : .button
        }
    }

    // MARK: - Actions

    /// Opens the tab, with a light vibration and a small jump of the button.
    @objc private func tabTapped(_ sender: UIButton) {
        selectedIndex = sender.tag
        Haptics.tap()

        UIView.animate(withDuration: 0.12, animations: {
            sender.transform = CGAffineTransform(scaleX: 1.18, y: 1.18)
        }, completion: { _ in
            UIView.animate(withDuration: 0.35, delay: 0, usingSpringWithDamping: 0.45, initialSpringVelocity: 0.6) {
                sender.transform = .identity
            }
        })
    }
}

// MARK: - UIGestureRecognizerDelegate

extension FloatingTabBarController: UIGestureRecognizerDelegate {

    /// The back swipe works only when there is a screen to go back to
    /// (on the first screen of a tab it would freeze the app).
    func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        guard let navigation = selectedViewController as? UINavigationController else { return false }
        return navigation.viewControllers.count > 1
    }
}
