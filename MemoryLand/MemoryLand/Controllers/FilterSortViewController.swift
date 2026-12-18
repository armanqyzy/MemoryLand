//
//  FilterSortViewController.swift
//  MemoryLand
//
//  Created by Louay Ziani on 11.12.2026.
//
//  Sheet for filtering and sorting saved places. The layout lives in FilterSort.storyboard,
//  this class only sets the styles and works with PlaceFilterOptions.
//

import UIKit

class FilterSortViewController: UIViewController {

    @IBOutlet private weak var headingLabel: UILabel!
    @IBOutlet private var sectionLabels: [UILabel]!
    @IBOutlet private weak var sortControl: UISegmentedControl!
    /// Six chips. Each button's tag is the index of its category in Category.allCases.
    @IBOutlet private var categoryButtons: [UIButton]!
    @IBOutlet private weak var stateField: UITextField!
    @IBOutlet private weak var favoritesLabel: UILabel!
    @IBOutlet private weak var favoritesSwitch: UISwitch!
    @IBOutlet private weak var countLabel: UILabel!
    @IBOutlet private weak var countStepper: UIStepper!
    @IBOutlet private weak var resetButton: UIButton!
    @IBOutlet private weak var applyButton: UIButton!

    /// The parent receives the complete selection only when the user taps Apply.
    var onApply: ((PlaceFilterOptions) -> Void)?

    /// Set by the places list before the sheet is shown.
    var options = PlaceFilterOptions()
    var availablePlaceCount = 1
    var places: [Place] = []
    /// Set by Discover instead of `places`: the sheet then filters Wikipedia attractions
    /// (no categories, two sort orders).
    var attractions: [PlaceInfo]?

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        configureSheet()
        setUpStyle()
        setUpHeader()
        setUpForAttractions()
        showOptions()
        favoritesSwitch.addTarget(self, action: #selector(updateApplyTitle), for: .valueChanged)
        stateField.addTarget(self, action: #selector(updateApplyTitle), for: .editingChanged)
    }

    /// Cancel, title and Reset in one row, like in Figma.
    private func setUpHeader() {
        // the max places stepper is not in the design
        countStepper.superview?.isHidden = true
        guard let mainStack = headingLabel.superview as? UIStackView else { return }
        let cancelButton = UIButton(type: .system, primaryAction: UIAction(title: "Cancel") { [weak self] _ in
            self?.dismiss(animated: true)
        })
        cancelButton.tintColor = Theme.textGray
        let header = UIStackView(arrangedSubviews: [cancelButton, headingLabel, resetButton])
        header.distribution = .equalSpacing
        mainStack.insertArrangedSubview(header, at: 0)
        resetButton.configuration?.baseBackgroundColor = .clear
        resetButton.configuration?.baseForegroundColor = UIColor(named: "LinkTeal") ?? Theme.navy
    }

    /// Discover has no categories and no "Most memories", so those parts are hidden.
    private func setUpForAttractions() {
        guard attractions != nil else { return }
        for label in sectionLabels where label.text?.uppercased() == "CATEGORY" {
            label.isHidden = true
        }
        categoryButtons.first?.superview?.superview?.isHidden = true
        sortControl.setTitle("Default", forSegmentAt: 0)
        if sortControl.numberOfSegments > 2 {
            sortControl.removeSegment(at: 2, animated: false)
        }
        stateField.placeholder = "e.g. California"
        // attractions have no hearts, so no "Favorites only"
        favoritesLabel.superview?.isHidden = true
    }

    @objc private func updateApplyTitle() {
        var preview = options
        preview.state = (stateField.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        preview.favoritesOnly = favoritesSwitch.isOn
        let count: Int
        if let attractions = attractions {
            count = AttractionFiltering.apply(options: preview, to: attractions).count
        } else {
            count = PlaceFiltering.apply(options: preview, to: places).count
        }
        applyButton.configuration?.title = count == 1 ? "Show 1 place" : "Show \(count) places"
    }

    private func configureSheet() {
        if let sheet = sheetPresentationController {
            sheet.detents = [.medium(), .large()]
            sheet.prefersGrabberVisible = true
            sheet.preferredCornerRadius = 24
        }
    }

    /// Puts the current options into the controls.
    private func showOptions() {
        let maxCount = max(1, availablePlaceCount)

        let sortIndex = SortOrder.allCases.firstIndex(of: options.sortOrder) ?? 0
        sortControl.selectedSegmentIndex = sortIndex < sortControl.numberOfSegments ? sortIndex : 0
        stateField.text = options.state
        favoritesSwitch.isOn = options.favoritesOnly

        countStepper.minimumValue = 1
        countStepper.maximumValue = Double(maxCount)
        countStepper.stepValue = 1
        countStepper.value = Double(min(max(1, options.maximumPlaces), maxCount))

        updateCountLabel()
        updateCategoryButtons()
        updateApplyTitle()
    }

    // MARK: - Styling

    private func setUpStyle() {
        view.backgroundColor = UIColor(named: "FormPink") ?? .systemBackground
        stateField.placeholder = "e.g. Arizona"
        headingLabel.font = Theme.text(16, weight: "Bold")
        headingLabel.textAlignment = .center
        headingLabel.textColor = Theme.titleDark

        // small grey capitals like "SORT BY" in Figma
        for label in sectionLabels {
            label.text = label.text?.uppercased()
            label.font = Theme.text(11, weight: "SemiBold")
            label.textColor = Theme.textGray
        }
        if let mainStack = sortControl.superview as? UIStackView {
            mainStack.spacing = 12
            for label in sectionLabels {
                mainStack.setCustomSpacing(6, after: label)
            }
        }

        sortControl.backgroundColor = Theme.favoritesRed
        sortControl.selectedSegmentTintColor = .white
        sortControl.setTitleTextAttributes([.font: Theme.text(12), .foregroundColor: UIColor.white], for: .normal)
        sortControl.setTitleTextAttributes([.font: Theme.text(12, weight: "SemiBold"), .foregroundColor: Theme.titleDark], for: .selected)

        setUpChipRows()
        styleStateField()

        favoritesLabel.font = Theme.text(14, weight: "Medium")
        favoritesLabel.textColor = Theme.titleDark
        favoritesSwitch.onTintColor = Theme.rust
        // white rounded box around "Favorites only", like in Figma
        if let favoritesRow = favoritesLabel.superview as? UIStackView {
            favoritesRow.backgroundColor = .white
            favoritesRow.layer.cornerRadius = 12
            favoritesRow.layer.borderWidth = 1
            favoritesRow.layer.borderColor = Theme.fieldBorder.cgColor
            favoritesRow.isLayoutMarginsRelativeArrangement = true
            favoritesRow.directionalLayoutMargins = NSDirectionalEdgeInsets(top: 10, leading: 14, bottom: 10, trailing: 14)
        }

        countLabel.font = Theme.text(13, weight: "SemiBold")
        countLabel.textColor = Theme.rust

        styleButton(resetButton, title: "Reset", filled: false)
        styleButton(applyButton, title: "Apply", filled: true)
    }

    /// Chips are as wide as their text and start from the left, instead of three equal columns.
    private func setUpChipRows() {
        var rows: [UIStackView] = []
        for button in categoryButtons {
            button.setContentHuggingPriority(.required, for: .horizontal)
            if let row = button.superview as? UIStackView, !rows.contains(row) {
                rows.append(row)
            }
        }
        for row in rows {
            row.distribution = .fill
            let spacer = UIView()
            spacer.setContentHuggingPriority(.defaultLow, for: .horizontal)
            row.addArrangedSubview(spacer)
        }
    }

    /// White rounded field with a thin border and some space on the left.
    private func styleStateField() {
        stateField.borderStyle = .none
        stateField.backgroundColor = .white
        stateField.font = Theme.text(14)
        stateField.layer.cornerRadius = 12
        stateField.layer.borderWidth = 1
        stateField.layer.borderColor = Theme.fieldBorder.cgColor
        stateField.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 14, height: 44))
        stateField.leftViewMode = .always
        stateField.heightAnchor.constraint(equalToConstant: 44).isActive = true
    }

    private func styleButton(_ button: UIButton, title: String, filled: Bool) {
        var config = UIButton.Configuration.filled()
        config.title = title
        config.cornerStyle = .capsule
        config.baseBackgroundColor = filled ? Theme.rust : Theme.lavender
        config.baseForegroundColor = filled ? .white : Theme.titleDark
        config.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { incoming in
            var outgoing = incoming
            outgoing.font = Theme.text(13, weight: "SemiBold")
            return outgoing
        }
        button.configuration = config
    }

    /// Selected chips are rust, the others only have a thin border.
    private func updateCategoryButtons() {
        let categories = Category.allCases

        for button in categoryButtons {
            guard button.tag >= 0, button.tag < categories.count else { continue }
            let category = categories[button.tag]
            let selected = options.selectedCategories.contains(category)

            var config = UIButton.Configuration.plain()
            config.title = selected ? "✓ \(category.rawValue)" : category.rawValue
            config.cornerStyle = .capsule
            config.contentInsets = NSDirectionalEdgeInsets(top: 8, leading: 14, bottom: 8, trailing: 14)
            config.baseForegroundColor = selected ? .white : Theme.titleDark
            config.background.backgroundColor = selected ? (UIColor(named: "CheckBlue") ?? Theme.navy) : .white
            config.background.strokeColor = selected ? .clear : Theme.fieldBorder
            config.background.strokeWidth = 1
            config.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { incoming in
                var outgoing = incoming
                outgoing.font = Theme.text(11, weight: "Medium")
                return outgoing
            }
            button.configuration = config
            button.accessibilityValue = selected ? "Selected" : "Not selected"
        }
    }

    private func updateCountLabel() {
        countLabel.text = "\(Int(countStepper.value)) / \(max(1, availablePlaceCount))"
    }

    // MARK: - Actions

    @IBAction private func categoryTapped(_ sender: UIButton) {
        let categories = Category.allCases
        guard sender.tag >= 0, sender.tag < categories.count else { return }
        let category = categories[sender.tag]

        if options.selectedCategories.contains(category) {
            options.selectedCategories.remove(category)
        } else {
            options.selectedCategories.insert(category)
        }
        updateCategoryButtons()
        updateApplyTitle()
    }

    /// Return key on the keyboard hides it.
    @IBAction private func stateFieldReturn(_ sender: UITextField) {
        sender.resignFirstResponder()
    }

    @IBAction private func countChanged(_ sender: UIStepper) {
        updateCountLabel()
    }

    @IBAction private func resetTapped(_ sender: UIButton) {
        options = PlaceFilterOptions()
        // Default maximumPlaces is Int.max, so the stepper goes back to "all places".
        showOptions()
    }

    @IBAction private func applyTapped(_ sender: UIButton) {
        view.endEditing(true)

        let orders = SortOrder.allCases
        let index = sortControl.selectedSegmentIndex
        options.sortOrder = (index >= 0 && index < orders.count) ? orders[index] : .newest
        options.state = (stateField.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        options.favoritesOnly = favoritesSwitch.isOn
        options.maximumPlaces = Int(countStepper.value)

        onApply?(options)
        dismiss(animated: true)
    }
}
