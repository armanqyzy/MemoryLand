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

// Actions
    @IBAction private func cancelTapped(_ sender: UIButton) {
    }

    @IBAction private func saveTapped(_ sender: UIButton) {
    }

    @IBAction private func addPhotoTapped(_ sender: UIButton) {
        // picking photos from the gallery is a separate task
    }

    @IBAction private func categoryTapped(_ sender: UIButton) {
    }

    @IBAction private func titleChanged(_ sender: UITextField) {
    }
}
