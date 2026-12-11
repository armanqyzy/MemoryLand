//
//  FilterSortViewController.swift
//  MemoryLand
//
//  A configurable sheet for filtering and sorting saved places.
//

import UIKit

final class FilterSortViewController: UIViewController {

    // The parent receives the complete selection only when the user taps Apply.
    var onApply: ((PlaceFilterOptions) -> Void)?

    private var options: PlaceFilterOptions
    private let availablePlaceCount: Int
    private var categoryButtons: [Category: UIButton] = [:]

    private let sortControl = UISegmentedControl(items: SortOrder.allCases.map(\.rawValue))
    private let stateField = UITextField()
    private let favoritesSwitch = UISwitch()
    private let countStepper = UIStepper()
    private let countLabel = UILabel()

    init(options: PlaceFilterOptions, availablePlaceCount: Int) {
        self.options = options
        self.availablePlaceCount = max(1, availablePlaceCount)
        super.init(nibName: nil, bundle: nil)
        modalPresentationStyle = .pageSheet
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        configureSheet()
        buildInterface()
        updateCountLabel()
        updateCategoryButtons()
    }

    private func configureSheet() {
        view.backgroundColor = UIColor.systemBackground
        if let sheet = sheetPresentationController {
            sheet.detents = [.medium(), .large()]
            sheet.prefersGrabberVisible = true
            sheet.preferredCornerRadius = 24
        }
    }

    private func buildInterface() {
        let scrollView = UIScrollView()
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])

        let content = UIStackView()
        content.axis = .vertical
        content.spacing = 18
        content.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(content)
        NSLayoutConstraint.activate([
            content.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor, constant: 22),
            content.leadingAnchor.constraint(equalTo: scrollView.frameLayoutGuide.leadingAnchor, constant: 22),
            content.trailingAnchor.constraint(equalTo: scrollView.frameLayoutGuide.trailingAnchor, constant: -22),
            content.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor, constant: -24)
        ])

        let heading = UILabel()
        heading.text = "Filter & sort"
        heading.font = Theme.title(23)
        heading.textColor = Theme.titleDark
        content.addArrangedSubview(heading)

        content.addArrangedSubview(sectionTitle("Sort by"))
        sortControl.selectedSegmentIndex = SortOrder.allCases.firstIndex(of: options.sortOrder) ?? 0
        sortControl.selectedSegmentTintColor = Theme.rust
        sortControl.setTitleTextAttributes([.font: Theme.text(11), .foregroundColor: Theme.titleDark], for: .normal)
        sortControl.setTitleTextAttributes([.font: Theme.text(11), .foregroundColor: UIColor.white], for: .selected)
        content.addArrangedSubview(sortControl)

        content.addArrangedSubview(sectionTitle("Category"))
        let categoryRows = UIStackView()
        categoryRows.axis = .vertical
        categoryRows.spacing = 9
        let categories = Category.allCases
        for start in stride(from: 0, to: categories.count, by: 3) {
            let row = UIStackView()
            row.axis = .horizontal
            row.spacing = 8
            row.distribution = .fillEqually
            for category in categories[start..<min(start + 3, categories.count)] {
                let button = UIButton(type: .system)
                button.setTitle(category.rawValue, for: .normal)
                button.titleLabel?.font = Theme.text(11, weight: "Medium")
                button.layer.cornerRadius = 15
                button.layer.borderWidth = 1
                button.layer.borderColor = Theme.fieldBorder.cgColor
                button.contentEdgeInsets = UIEdgeInsets(top: 9, left: 8, bottom: 9, right: 8)
                button.addAction(UIAction { [weak self] _ in
                    self?.toggleCategory(category)
                }, for: .touchUpInside)
                categoryButtons[category] = button
                row.addArrangedSubview(button)
            }
            while row.arrangedSubviews.count < 3 {
                let spacer = UIView()
                row.addArrangedSubview(spacer)
            }
            categoryRows.addArrangedSubview(row)
        }
        content.addArrangedSubview(categoryRows)

        content.addArrangedSubview(sectionTitle("State"))
        stateField.placeholder = "Enter a state (e.g. Arizona)"
        stateField.text = options.state
        stateField.font = Theme.text(13)
        stateField.borderStyle = .roundedRect
        stateField.autocorrectionType = .no
        stateField.returnKeyType = .done
        stateField.clearButtonMode = .whileEditing
        stateField.heightAnchor.constraint(equalToConstant: 42).isActive = true
        content.addArrangedSubview(stateField)

        let favoritesRow = UIStackView()
        favoritesRow.axis = .horizontal
        favoritesRow.alignment = .center
        let favoritesLabel = UILabel()
        favoritesLabel.text = "Favorites only"
        favoritesLabel.font = Theme.text(14, weight: "Medium")
        favoritesLabel.textColor = Theme.titleDark
        favoritesRow.addArrangedSubview(favoritesLabel)
        favoritesRow.addArrangedSubview(UIView())
        favoritesSwitch.isOn = options.favoritesOnly
        favoritesSwitch.onTintColor = Theme.rust
        favoritesRow.addArrangedSubview(favoritesSwitch)
        content.addArrangedSubview(favoritesRow)

        let countHeader = UIStackView()
        countHeader.axis = .horizontal
        let countTitle = sectionTitle("Show N places")
        countHeader.addArrangedSubview(countTitle)
        countHeader.addArrangedSubview(UIView())
        countLabel.font = Theme.text(13, weight: "SemiBold")
        countLabel.textColor = Theme.rust
        countHeader.addArrangedSubview(countLabel)
        content.addArrangedSubview(countHeader)

        countStepper.minimumValue = 1
        countStepper.maximumValue = Double(availablePlaceCount)
        countStepper.stepValue = 1
        countStepper.value = Double(min(max(1, options.maximumPlaces), availablePlaceCount))
        countStepper.addTarget(self, action: #selector(countChanged), for: .valueChanged)
        content.addArrangedSubview(countStepper)

        let buttons = UIStackView()
        buttons.axis = .horizontal
        buttons.spacing = 12
        buttons.distribution = .fillEqually
        let resetButton = makeButton(title: "Reset", filled: false)
        resetButton.addTarget(self, action: #selector(resetTapped), for: .touchUpInside)
        let applyButton = makeButton(title: "Apply", filled: true)
        applyButton.addTarget(self, action: #selector(applyTapped), for: .touchUpInside)
        buttons.addArrangedSubview(resetButton)
        buttons.addArrangedSubview(applyButton)
        content.addArrangedSubview(buttons)
    }

    private func sectionTitle(_ title: String) -> UILabel {
        let label = UILabel()
        label.text = title
        label.font = Theme.text(14, weight: "SemiBold")
        label.textColor = Theme.titleDark
        return label
    }

    private func makeButton(title: String, filled: Bool) -> UIButton {
        var configuration = UIButton.Configuration.filled()
        configuration.title = title
        configuration.cornerStyle = .capsule
        configuration.baseBackgroundColor = filled ? Theme.rust : Theme.lavender
        configuration.baseForegroundColor = filled ? .white : Theme.titleDark
        configuration.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { incoming in
            var outgoing = incoming
            outgoing.font = Theme.text(13, weight: "SemiBold")
            return outgoing
        }
        return UIButton(configuration: configuration)
    }

    private func toggleCategory(_ category: Category) {
        if options.selectedCategories.contains(category) {
            options.selectedCategories.remove(category)
        } else {
            options.selectedCategories.insert(category)
        }
        updateCategoryButtons()
    }

    private func updateCategoryButtons() {
        for (category, button) in categoryButtons {
            let selected = options.selectedCategories.contains(category)
            button.backgroundColor = selected ? Theme.rust : .clear
            button.setTitleColor(selected ? .white : Theme.titleDark, for: .normal)
            button.layer.borderColor = (selected ? Theme.rust : Theme.fieldBorder).cgColor
            button.accessibilityValue = selected ? "Selected" : "Not selected"
        }
    }

    @objc private func countChanged() {
        updateCountLabel()
    }

    private func updateCountLabel() {
        let count = Int(countStepper.value)
        countLabel.text = "\(count) / \(availablePlaceCount)"
    }

    @objc private func resetTapped() {
        options = PlaceFilterOptions()
        sortControl.selectedSegmentIndex = 0
        stateField.text = ""
        favoritesSwitch.setOn(false, animated: true)
        countStepper.value = Double(availablePlaceCount)
        options.maximumPlaces = Int.max
        updateCountLabel()
        updateCategoryButtons()
    }

    @objc private func applyTapped() {
        view.endEditing(true)
        options.sortOrder = SortOrder.allCases[ max(0, sortControl.selectedSegmentIndex) ]
        options.state = (stateField.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        options.favoritesOnly = favoritesSwitch.isOn
        options.maximumPlaces = Int(countStepper.value)
        onApply?(options)
        dismiss(animated: true)
    }
}
