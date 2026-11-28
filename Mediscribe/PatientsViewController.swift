import CoreData
import PhotosUI
import UIKit

final class PatientTableViewCell: UITableViewCell {
    static let reuseIdentifier = "PatientCell"
    func configure(with patient: Patient) {
        var content = defaultContentConfiguration()
        content.image = UIImage(systemName: "person.crop.circle.fill")
        content.imageProperties.tintColor = Theme.teal
        content.text = patient.fullName
        content.secondaryText = "\(patient.patientIdentifier) • \(patient.ageText) • \(patient.branch)"
        contentConfiguration = content
        accessoryType = .disclosureIndicator
    }
}

final class PatientsViewController: UITableViewController, UISearchResultsUpdating {
    private var patients: [Patient] = []
    private var filtered: [Patient] = []
    private let searchController = UISearchController(searchResultsController: nil)

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Patients"
        tableView.register(PatientTableViewCell.self, forCellReuseIdentifier: PatientTableViewCell.reuseIdentifier)
        tableView.backgroundColor = Theme.background
        searchController.searchResultsUpdater = self
        searchController.obscuresBackgroundDuringPresentation = false
        searchController.searchBar.placeholder = "Name or patient ID"
        navigationItem.searchController = searchController
        navigationItem.rightBarButtonItem = UIBarButtonItem(barButtonSystemItem: .add, target: self, action: #selector(addPatient))
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        fetchPatients()
    }

    private func fetchPatients() {
        let request = Patient.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(key: "fullName", ascending: true)]
        patients = (try? PersistenceController.shared.context.fetch(request)) ?? []
        updateSearchResults(for: searchController)
    }

    func updateSearchResults(for searchController: UISearchController) {
        let query = searchController.searchBar.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        filtered = query.isEmpty ? patients : patients.filter {
            $0.fullName.localizedCaseInsensitiveContains(query) || $0.patientIdentifier.localizedCaseInsensitiveContains(query)
        }
        tableView.reloadData()
    }

    @objc private func addPatient() {
        guard let controller = storyboard?.instantiateViewController(withIdentifier: "AddPatientViewController") else { return }
        navigationController?.pushViewController(controller, animated: true)
    }

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { filtered.count }

    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: PatientTableViewCell.reuseIdentifier, for: indexPath) as! PatientTableViewCell
        cell.configure(with: filtered[indexPath.row])
        return cell
    }

    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let controller = PatientDetailViewController(patient: filtered[indexPath.row])
        navigationController?.pushViewController(controller, animated: true)
    }

    override func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let patient = filtered[indexPath.row]
        let archive = UIContextualAction(style: .normal, title: patient.isActive ? "Archive" : "Activate") { _, _, done in
            patient.isActive.toggle()
            PersistenceController.shared.saveContext()
            self.fetchPatients()
            done(true)
        }
        archive.backgroundColor = patient.isActive ? .systemOrange : Theme.teal
        var actions = [archive]
        if patient.consultations.isEmpty {
            let delete = UIContextualAction(style: .destructive, title: "Delete") { _, _, done in
                patient.attachments.forEach { try? FileStorageManager.shared.deleteImage(named: $0.filePath) }
                if let photoName = patient.photoPath { try? FileStorageManager.shared.deleteImage(named: photoName) }
                PersistenceController.shared.context.delete(patient)
                PersistenceController.shared.saveContext()
                self.fetchPatients()
                done(true)
            }
            actions.append(delete)
        }
        return UISwipeActionsConfiguration(actions: actions)
    }
}

final class AddPatientViewController: UIViewController {
    @IBOutlet private weak var fullNameOutlet: UITextField?
    @IBOutlet private weak var saveButtonOutlet: UIButton?
    private let fullNameField = makeTextField("Full name")
    private let birthDatePicker = UIDatePicker()
    private let contactField = makeTextField("Contact number", keyboard: .phonePad)
    private let sexControl = UISegmentedControl(items: ["Female", "Male", "Other"])
    private let branchControl = UISegmentedControl(items: ["Main", "North"])
    private let activeSwitch = UISwitch()
    private var pendingPatient: PatientDraft?
    private var nameField: UITextField { fullNameOutlet ?? fullNameField }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Add Patient"
        view.backgroundColor = Theme.background
        birthDatePicker.datePickerMode = .date
        birthDatePicker.maximumDate = Date()
        birthDatePicker.preferredDatePickerStyle = .compact
        sexControl.selectedSegmentIndex = 0
        branchControl.selectedSegmentIndex = 0
        activeSwitch.isOn = true

        let activeRow = UIStackView(arrangedSubviews: [makeLabel("Active Patient"), activeSwitch])
        activeRow.distribution = .equalSpacing
        let saveButton = saveButtonOutlet ?? makeButton("Review and Save", image: "checkmark.circle")
        if saveButtonOutlet == nil {
            saveButton.addTarget(self, action: #selector(saveTapped), for: .touchUpInside)
        } else {
            var configuration = UIButton.Configuration.filled()
            configuration.title = "Review and Save"
            configuration.image = UIImage(systemName: "checkmark.circle")
            configuration.imagePadding = 8
            configuration.baseBackgroundColor = Theme.teal
            saveButton.configuration = configuration
        }
        let stack = UIStackView(arrangedSubviews: [
            makeLabel("Patient Information", style: .title2), nameField,
            makeLabel("Date of Birth", style: .subheadline), birthDatePicker,
            contactField, makeLabel("Sex", style: .subheadline), sexControl,
            makeLabel("Clinic Branch", style: .subheadline), branchControl, activeRow, saveButton
        ])
        stack.axis = .vertical
        stack.spacing = 12
        embedInScrollView(stack)
    }

    @objc @IBAction private func saveTapped() {
        guard let name = nameField.text?.trimmingCharacters(in: .whitespacesAndNewlines), !name.isEmpty,
              let contact = contactField.text?.trimmingCharacters(in: .whitespacesAndNewlines), !contact.isEmpty else {
            showAlert(title: "Missing Information", message: "Full name and contact number are required.")
            return
        }
        let draft = PatientDraft(
            fullName: name,
            dateOfBirth: birthDatePicker.date,
            contactNumber: contact,
            sex: sexControl.titleForSegment(at: sexControl.selectedSegmentIndex) ?? "Other",
            branch: branchControl.selectedSegmentIndex == 0 ? "Main Clinic" : "North Branch",
            isActive: activeSwitch.isOn
        )
        pendingPatient = draft
        if let duplicate = PersistenceController.shared.possibleDuplicate(name: name, dateOfBirth: birthDatePicker.date) {
            showAlert(title: "Possible Duplicate", message: "\(duplicate.fullName) (\(duplicate.patientIdentifier)) has the same name and birth date. Review both records; MediScribe will not merge them automatically.") { [weak self] in
                self?.performSegue(withIdentifier: "showPatientPreview", sender: draft)
            }
        } else {
            performSegue(withIdentifier: "showPatientPreview", sender: draft)
        }
    }

    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        guard segue.identifier == "showPatientPreview",
              let preview = segue.destination as? PatientPreviewViewController,
              let draft = sender as? PatientDraft else { return }
        preview.fullName = draft.fullName
        preview.dateOfBirth = draft.dateOfBirth
        preview.contactNumber = draft.contactNumber
        preview.sex = draft.sex
        preview.branch = draft.branch
        preview.isActive = draft.isActive
    }
}

struct PatientDraft {
    let fullName: String
    let dateOfBirth: Date
    let contactNumber: String
    let sex: String
    let branch: String
    let isActive: Bool
}

final class PatientPreviewViewController: UIViewController {
    var fullName = ""
    var dateOfBirth = Date()
    var contactNumber = ""
    var sex = ""
    var branch = ""
    var isActive = true

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Confirm Patient"
        view.backgroundColor = Theme.background
        let formatter = DateFormatter()
        formatter.dateStyle = .long
        let summary = makeLabel("Name: \(fullName)\nBirth date: \(formatter.string(from: dateOfBirth))\nContact: \(contactNumber)\nSex: \(sex)\nBranch: \(branch)\nActive: \(isActive ? "Yes" : "No")")
        let notice = makeLabel("Use fictional demonstration patient information only.", style: .footnote, color: .secondaryLabel)
        let saveButton = makeButton("Save Patient", image: "externaldrive.fill.badge.checkmark")
        saveButton.addTarget(self, action: #selector(save), for: .touchUpInside)
        let stack = UIStackView(arrangedSubviews: [makeLabel("Review before saving", style: .title2), summary, notice, saveButton])
        stack.axis = .vertical
        stack.spacing = 16
        embedInScrollView(stack)
    }

    @objc private func save() {
        let context = PersistenceController.shared.context
        let patient = Patient(context: context)
        patient.id = UUID()
        patient.patientIdentifier = PersistenceController.shared.nextPatientIdentifier()
        patient.fullName = fullName
        patient.dateOfBirth = dateOfBirth
        patient.contactNumber = contactNumber
        patient.sex = sex
        patient.branch = branch
        patient.isActive = isActive
        patient.createdAt = Date()
        PersistenceController.shared.saveContext()
        showAlert(title: "Patient Saved", message: "Created \(patient.patientIdentifier).") { [weak self] in
            self?.navigationController?.popToRootViewController(animated: true)
        }
    }
}

final class PatientDetailViewController: UIViewController, PHPickerViewControllerDelegate {
    private let patient: Patient
    private let photo = UIImageView()
    private let details = makeLabel()
    init(patient: Patient) { self.patient = patient; super.init(nibName: nil, bundle: nil) }
    required init?(coder: NSCoder) { fatalError("Use init(patient:)") }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = patient.fullName
        view.backgroundColor = Theme.background
        photo.image = FileStorageManager.shared.loadImage(named: patient.photoPath) ?? UIImage(systemName: "person.crop.circle.fill")
        photo.tintColor = Theme.teal
        photo.contentMode = .scaleAspectFit
        photo.heightAnchor.constraint(equalToConstant: 120).isActive = true
        updateDetails()
        let history = makeLabel("Consultations: \(patient.consultations.count)\nReferrals: \(patient.referrals.count)\nAttachments: \(patient.attachments.count)")
        let selectPhoto = makeButton("Select Profile Photo", image: "photo.badge.plus")
        selectPhoto.addTarget(self, action: #selector(selectProfilePhoto), for: .touchUpInside)
        let stack = UIStackView(arrangedSubviews: [photo, selectPhoto, details, makeLabel("History", style: .headline), history])
        stack.axis = .vertical
        stack.spacing = 16
        embedInScrollView(stack)
        navigationItem.rightBarButtonItem = UIBarButtonItem(title: "Edit", style: .plain, target: self, action: #selector(editPatient))
    }

    private func updateDetails() {
        details.text = "ID: \(patient.patientIdentifier)\nAge: \(patient.ageText)\nSex: \(patient.sex)\nContact: \(patient.contactNumber)\nBranch: \(patient.branch)\nStatus: \(patient.isActive ? "Active" : "Archived")"
    }

    @objc private func selectProfilePhoto() {
        var configuration = PHPickerConfiguration(photoLibrary: .shared())
        configuration.selectionLimit = 1
        configuration.filter = .images
        let picker = PHPickerViewController(configuration: configuration)
        picker.delegate = self
        present(picker, animated: true)
    }

    func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
        picker.dismiss(animated: true)
        guard let provider = results.first?.itemProvider else { return }
        provider.loadDataRepresentation(forTypeIdentifier: "public.image") { [weak self] data, _ in
            guard let self, let data, let selectedImage = UIImage(data: data) else { return }
            Task { @MainActor in
                do {
                    let oldName = self.patient.photoPath
                    let newName = try FileStorageManager.shared.saveImage(selectedImage)
                    self.patient.photoPath = newName
                    PersistenceController.shared.saveContext()
                    try? FileStorageManager.shared.deleteImage(named: oldName)
                    self.photo.image = selectedImage
                } catch { self.showAlert(title: "Photo Error", message: error.localizedDescription) }
            }
        }
    }

    @objc private func editPatient() {
        let alert = UIAlertController(title: "Edit Patient", message: "Update the contact number or branch.", preferredStyle: .alert)
        alert.addTextField { $0.placeholder = "Contact number"; $0.text = self.patient.contactNumber; $0.keyboardType = .phonePad }
        alert.addTextField { $0.placeholder = "Clinic branch"; $0.text = self.patient.branch }
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Save", style: .default) { [weak self] _ in
            guard let self,
                  let contact = alert.textFields?[0].text?.trimmingCharacters(in: .whitespacesAndNewlines), !contact.isEmpty,
                  let branch = alert.textFields?[1].text?.trimmingCharacters(in: .whitespacesAndNewlines), !branch.isEmpty else { return }
            self.patient.contactNumber = contact
            self.patient.branch = branch
            PersistenceController.shared.saveContext()
            self.updateDetails()
        })
        present(alert, animated: true)
    }
}
