//
//  EditMemoryViewController.swift
//  MemoryLand
//
//  Created by Anara Arman on 09.12.2026.
//

import UIKit

protocol EditMemoryViewControllerDelegate: AnyObject {
    func didSaveMemory(_ memory: Memory)
    func didDeleteMemory()
}
class EditMemoryViewController: UIViewController {

// outlets
    @IBOutlet private weak var photosStackView: UIStackView!
    @IBOutlet private weak var addPhotoButton: UIButton!
    @IBOutlet private weak var titleTextField: UITextField!
    @IBOutlet private weak var dateTextField: UITextField!
    @IBOutlet private var categoryButtons: [UIButton]!
    @IBOutlet private weak var noteTextView: UITextView!
    @IBOutlet private weak var counterLabel: UILabel!
    @IBOutlet private weak var saveButton: UIButton!
    @IBOutlet private weak var headerLabel: UILabel!
    @IBOutlet private weak var deleteButton: UIButton!

// data
    // the memory we are editing, nil means a new memory
    var memory: Memory?
    // a place keeps at least one memory, so the detail screen turns Delete off for the last one
    var canDelete = false
    // screen that opened the form, and it gets the edited memory on save
    weak var delegate: EditMemoryViewControllerDelegate?
    
    private let maxNoteLength = 500
    // opens instead of the keyboard when the date field is tapped
    private let datePicker = UIDatePicker()
    private var selectedCategories: [Category] = []
    // photos of the memory, including the ones picked in this form
    private var photoNames: [String] = []

// lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        noteTextView.delegate = self
        titleTextField.delegate = self
        setUpStyle()
        setUpDatePicker()
        showMemory()
        setUpMode()
    }

    // the same form is used to add a new memory and to edit one
    private func setUpMode() {
        let isNew = memory == nil
        headerLabel.text = isNew ? "New memory" : "Edit memory"
        deleteButton.isHidden = isNew || !canDelete
    }

// showing data
    private func showMemory() {
        guard let memory = memory else {
            // new memory: today's date and empty fields
            datePicker.date = Date()
            showDate()
            updateCategoryButtons()
            updateCounter()
            updateSaveButton()
            return
        }

        titleTextField.text = memory.title
        datePicker.date = memory.date
        showDate()
        noteTextView.text = memory.note
        selectedCategories = memory.categories

        photoNames = memory.photoNames
        showPhotos(photoNames)

        updateCategoryButtons()
        updateCounter()
        updateSaveButton()
    }

    // "September 3, 2026", the same format as on the detail screen
    private func showDate() {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM d, yyyy"
        dateTextField.text = formatter.string(from: datePicker.date)
    }

    // adds a small rounded picture for every photo of the memory
    private func showPhotos(_ photoNames: [String]) {
        for name in photoNames {
            addPhotoView(named: name)
        }
    }

    // adds one picture to the photos row, the "+" always stays last
    private func addPhotoView(named name: String) {
        let imageView = UIImageView(image: PhotoStore.image(named: name))
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.layer.cornerRadius = 12
        imageView.widthAnchor.constraint(equalToConstant: 72).isActive = true
        let plusIndex = photosStackView.arrangedSubviews.count - 1
        photosStackView.insertArrangedSubview(imageView, at: plusIndex)
    }
    
    
    // selected categories are filled with navy, the rest are white like in Figma
    private func updateCategoryButtons() {
        for button in categoryButtons {
            guard button.tag < Category.allCases.count else { continue }
            let category = Category.allCases[button.tag]

            if selectedCategories.contains(category) {
                button.backgroundColor = Theme.navy
                button.setTitleColor(.white, for: .normal)
                button.layer.borderColor = Theme.navy.cgColor
            } else {
                button.backgroundColor = .white
                button.setTitleColor(Theme.titleDark, for: .normal)
                button.layer.borderColor = Theme.fieldBorder.cgColor
            }
        }
    }

    // shows "68 / 500" under the story and turns red when the limit is reached
    private func updateCounter() {
        let count = (noteTextView.text ?? "").count
        counterLabel.text = "\(count) / \(maxNoteLength)"
        counterLabel.textColor = count >= maxNoteLength ? Theme.rust : Theme.textGray
    }

    // a memory can't be saved without a title
    private func updateSaveButton() {
        let title = titleTextField.text ?? ""
        saveButton.isEnabled = !title.trimmingCharacters(in: .whitespaces).isEmpty
    }

// styling
    private func setUpStyle() {
        styleField(titleTextField)
        addPadding(to: titleTextField)

        styleField(dateTextField)
        addPadding(to: dateTextField)

        styleField(noteTextView)
        noteTextView.textContainerInset = UIEdgeInsets(top: 12, left: 10, bottom: 12, right: 10)

        addDashedBorder(to: addPhotoButton)
        saveButton.setTitleColor(Theme.textGray, for: .disabled)

        for button in categoryButtons {
            button.layer.cornerRadius = 18
            button.layer.borderWidth = 1
            guard button.tag < Category.allCases.count else { continue }
            button.setTitle(Category.allCases[button.tag].rawValue, for: .normal)
        }
    }

    // the date looks like a normal field, but tapping it opens a wheel picker with Done
    private func setUpDatePicker() {
        datePicker.datePickerMode = .date
        datePicker.preferredDatePickerStyle = .wheels
        datePicker.maximumDate = Date()
        datePicker.addTarget(self, action: #selector(dateChanged), for: .valueChanged)

        let toolbar = UIToolbar()
        toolbar.sizeToFit()
        let space = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
        let done = UIBarButtonItem(barButtonSystemItem: .done, target: self, action: #selector(dateDoneTapped))
        toolbar.items = [space, done]

        dateTextField.inputView = datePicker
        dateTextField.inputAccessoryView = toolbar
        dateTextField.tintColor = .clear
    }

    // white rounded box with a thin border, like the fields in Figma
    private func styleField(_ field: UIView) {
        field.layer.cornerRadius = 12
        field.layer.borderWidth = 1
        field.layer.borderColor = Theme.fieldBorder.cgColor
    }

    // the "+" tile in Figma has a dashed border. layer.borderWidth can't be dashed, so we draw it
    private func addDashedBorder(to view: UIView) {
        let border = CAShapeLayer()
        let frame = CGRect(x: 0.5, y: 0.5, width: 71, height: 71)
        border.path = UIBezierPath(roundedRect: frame, cornerRadius: 12).cgPath
        border.strokeColor = Theme.textGray.withAlphaComponent(0.5).cgColor
        border.fillColor = UIColor.clear.cgColor
        border.lineWidth = 1
        border.lineDashPattern = [4, 4]
        view.layer.addSublayer(border)
    }

    // space on the left so the text doesn't stick to the border
    private func addPadding(to textField: UITextField) {
        textField.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 16, height: 48))
        textField.leftViewMode = .always
    }

// actions
    @IBAction private func cancelTapped(_ sender: UIButton) {
        dismiss(animated: true)
    }

    @IBAction private func saveTapped(_ sender: UIButton) {
        let newMemory = Memory(
            title: titleTextField.text ?? "",
            note: noteTextView.text ?? "",
            date: datePicker.date,
            categories: selectedCategories,
            photoNames: photoNames
        )
        delegate?.didSaveMemory(newMemory)
        Haptics.success()
        dismiss(animated: true)
    }

    // asks first, because a deleted memory can't be brought back
    @IBAction private func deleteTapped(_ sender: UIButton) {
        let alert = UIAlertController(
            title: "Delete this memory?",
            message: "Its story and photos will be removed from this place.",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Delete", style: .destructive) { [weak self] _ in
            self?.delegate?.didDeleteMemory()
            Haptics.success()
            self?.dismiss(animated: true)
        })
        present(alert, animated: true)
    }

    @objc private func dateChanged() {
        showDate()
    }

    @objc private func dateDoneTapped() {
        dateTextField.resignFirstResponder()
    }

    @IBAction private func addPhotoTapped(_ sender: UIButton) {
        let picker = UIImagePickerController()
        picker.sourceType = .photoLibrary
        picker.delegate = self
        present(picker, animated: true)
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
        updateSaveButton()
    }
}

// story text view
extension EditMemoryViewController: UITextViewDelegate {

    func textViewDidChange(_ textView: UITextView) {
        updateCounter()
    }

    // called before the text changes: we don't let the story grow past 500 characters
    func textView(_ textView: UITextView, shouldChangeTextIn range: NSRange, replacementText text: String) -> Bool {
        let currentText = textView.text ?? ""
        guard let stringRange = Range(range, in: currentText) else { return false }
        let newText = currentText.replacingCharacters(in: stringRange, with: text)
        return newText.count <= maxNoteLength
    }
}

// title text field
extension EditMemoryViewController: UITextFieldDelegate {

    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }
}

// photo picker
extension EditMemoryViewController: UIImagePickerControllerDelegate, UINavigationControllerDelegate {

    // the user picked a photo: save it as a file and show it in the row
    func imagePickerController(_ picker: UIImagePickerController,
                               didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
        picker.dismiss(animated: true)
        guard let image = info[.originalImage] as? UIImage,
              let name = PhotoStore.save(image) else { return }
        photoNames.append(name)
        addPhotoView(named: name)
    }

    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        picker.dismiss(animated: true)
    }
}
