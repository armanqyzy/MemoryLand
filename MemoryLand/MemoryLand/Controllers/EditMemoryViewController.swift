//
//  EditMemoryViewController.swift
//  MemoryLand
//
//  Created by Anara Arman on 09.12.2026.
//

import UIKit

class EditMemoryViewController: UIViewController {

// Outlets
    @IBOutlet private weak var photosStackView: UIStackView!
    @IBOutlet private weak var titleTextField: UITextField!
    @IBOutlet private weak var datePicker: UIDatePicker!
    @IBOutlet private var categoryButtons: [UIButton]!
    @IBOutlet private weak var noteTextView: UITextView!
    @IBOutlet private weak var counterLabel: UILabel!
    @IBOutlet private weak var saveButton: UIButton!

// Data
    /// The memory we are editing. Set by the screen that opens this form.
    var memory: Memory?
    /// Called with the edited memory when the user taps Save.
    var onSave: ((Memory) -> Void)?

    private let maxNoteLength = 500
    private var selectedCategories: [Category] = []

// Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setUpStyle()
        showMemory()
    }

// Showing data
    private func showMemory() {
        guard let memory = memory else { return }

        titleTextField.text = memory.title
        datePicker.date = memory.date
        noteTextView.text = memory.note
        selectedCategories = memory.categories
        showPhotos(memory.photoNames)
        updateCategoryButtons()
    }

    /// Adds a small rounded picture after the "+" button for every photo of the memory.
    private func showPhotos(_ photoNames: [String]) {
        for name in photoNames {
            let imageView = UIImageView(image: UIImage(named: name))
            imageView.contentMode = .scaleAspectFill
            imageView.clipsToBounds = true
            imageView.layer.cornerRadius = 12
            imageView.widthAnchor.constraint(equalToConstant: 72).isActive = true
            photosStackView.addArrangedSubview(imageView)
        }
    }

    /// Selected categories are filled with navy, the rest stay white with a navy border.
    private func updateCategoryButtons() {
        for button in categoryButtons {
            guard button.tag < Category.allCases.count else { continue }
            let category = Category.allCases[button.tag]

            if selectedCategories.contains(category) {
                button.backgroundColor = Theme.navy
                button.setTitleColor(.white, for: .normal)
            } else {
                button.backgroundColor = .white
                button.setTitleColor(Theme.navy, for: .normal)
            }
        }
    }

// Styling
    private func setUpStyle() {
        titleTextField.layer.cornerRadius = 12
        titleTextField.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 14, height: 48))
        titleTextField.leftViewMode = .always

        noteTextView.layer.cornerRadius = 12
        noteTextView.textContainerInset = UIEdgeInsets(top: 12, left: 10, bottom: 12, right: 10)

        photosStackView.arrangedSubviews.first?.layer.cornerRadius = 12

        for button in categoryButtons {
            button.layer.cornerRadius = 18
            button.layer.borderWidth = 1
            button.layer.borderColor = Theme.navy.cgColor
            guard button.tag < Category.allCases.count else { continue }
            button.setTitle(Category.allCases[button.tag].rawValue, for: .normal)
        }
    }

// Actions
    @IBAction private func cancelTapped(_ sender: UIButton) {
    }

    @IBAction private func saveTapped(_ sender: UIButton) {
    }

    @IBAction private func addPhotoTapped(_ sender: UIButton) {
        // picking photos from the gallery is a separate task
    }

    @IBAction private func categoryTapped(_ sender: UIButton) {
        guard sender.tag < Category.allCases.count else { return }
        let category = Category.allCases[sender.tag]

        if let index = selectedCategories.firstIndex(of: category) {
            selectedCategories.remove(at: index)
        } else {
            selectedCategories.append(category)
        }
        updateCategoryButtons()
    }

    @IBAction private func titleChanged(_ sender: UITextField) {
    }
}
