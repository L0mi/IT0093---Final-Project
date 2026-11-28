import CoreData
import UIKit

final class ConsultationTableViewCell: UITableViewCell {
    static let reuseIdentifier = "ConsultationCell"
    func configure(with item: Consultation) {
        var content = defaultContentConfiguration()
        content.image = UIImage(systemName: item.status == "Approved" ? "checkmark.seal.fill" : "doc.text.fill")
        content.imageProperties.tintColor = item.status == "Approved" ? Theme.teal : .systemOrange
        content.text = item.patient.fullName
        content.secondaryText = "\(item.consultationDate.formatted(date: .abbreviated, time: .shortened)) • \(item.branch) • \(item.status)"
        contentConfiguration = content
        accessoryType = .disclosureIndicator
    }
}

final class ConsultationsViewController: UITableViewController {
    private var consultations: [Consultation] = []

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Consultations"
        tableView.register(ConsultationTableViewCell.self, forCellReuseIdentifier: ConsultationTableViewCell.reuseIdentifier)
        tableView.backgroundColor = Theme.background
        navigationItem.rightBarButtonItem = UIBarButtonItem(barButtonSystemItem: .add, target: self, action: #selector(addConsultation))
    }

    override func viewWillAppear(_ animated: Bool) { super.viewWillAppear(animated); fetch() }

    private func fetch() {
        let request = Consultation.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(key: "consultationDate", ascending: false)]
        consultations = (try? PersistenceController.shared.context.fetch(request)) ?? []
        tableView.reloadData()
    }

    @objc private func addConsultation() {
        guard let controller = storyboard?.instantiateViewController(withIdentifier: "NewConsultationViewController") else { return }
        navigationController?.pushViewController(controller, animated: true)
    }

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { consultations.count }
    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: ConsultationTableViewCell.reuseIdentifier, for: indexPath) as! ConsultationTableViewCell
        cell.configure(with: consultations[indexPath.row])
        return cell
    }

    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        navigationController?.pushViewController(ConsultationDetailViewController(consultation: consultations[indexPath.row]), animated: true)
    }
}

final class NewConsultationViewController: UIViewController, UIPickerViewDataSource, UIPickerViewDelegate {
    private let patientPicker = UIPickerView()
    private let branchControl = UISegmentedControl(items: ["Main", "North"])
    private let physicianField = makeTextField("Responsible physician")
    private let consentSwitch = UISwitch()
    private let transcriptView = UITextView()
    private var patients: [Patient] = []

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "New Consultation"
        view.backgroundColor = Theme.background
        let request = Patient.fetchRequest()
        request.predicate = NSPredicate(format: "isActive == YES")
        request.sortDescriptors = [NSSortDescriptor(key: "fullName", ascending: true)]
        patients = (try? PersistenceController.shared.context.fetch(request)) ?? []
        patientPicker.dataSource = self
        patientPicker.delegate = self
        patientPicker.heightAnchor.constraint(equalToConstant: 110).isActive = true
        branchControl.selectedSegmentIndex = AppSettings.shared.branch == "North Branch" ? 1 : 0
        physicianField.text = AppSettings.shared.physicianName
        transcriptView.font = .preferredFont(forTextStyle: .body)
        transcriptView.layer.borderColor = UIColor.separator.cgColor
        transcriptView.layer.borderWidth = 1
        transcriptView.layer.cornerRadius = 8
        transcriptView.heightAnchor.constraint(equalToConstant: 170).isActive = true
        transcriptView.text = "Enter the manually prepared consultation transcript here."
        transcriptView.textColor = .secondaryLabel
        let consentRow = UIStackView(arrangedSubviews: [makeLabel("Documentation consent recorded"), consentSwitch])
        consentRow.distribution = .equalSpacing
        let warning = makeLabel("Audio recording is intentionally optional. MediScribe never claims that a recording automatically becomes a transcript.", style: .footnote, color: .secondaryLabel)
        let saveButton = makeButton("Save Consultation", image: "tray.and.arrow.down.fill")
        saveButton.addTarget(self, action: #selector(save), for: .touchUpInside)
        let stack = UIStackView(arrangedSubviews: [
            makeLabel("Patient", style: .headline), patientPicker,
            makeLabel("Clinic Branch", style: .headline), branchControl,
            physicianField, consentRow, makeLabel("Manual Transcript", style: .headline), transcriptView, warning, saveButton
        ])
        stack.axis = .vertical
        stack.spacing = 12
        embedInScrollView(stack)
    }

    func numberOfComponents(in pickerView: UIPickerView) -> Int { 1 }
    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int { patients.count }
    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? { patients[row].fullName }

    @objc private func save() {
        guard !patients.isEmpty else { showAlert(title: "No Patients", message: "Add an active patient first."); return }
        guard consentSwitch.isOn else { showAlert(title: "Consent Required", message: "Document consent before creating the consultation or starting any recording."); return }
        guard let physician = physicianField.text?.trimmingCharacters(in: .whitespacesAndNewlines), !physician.isEmpty else {
            showAlert(title: "Missing Physician", message: "Enter the responsible physician's name."); return
        }
        let transcript = transcriptView.text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !transcript.isEmpty, transcript != "Enter the manually prepared consultation transcript here." else {
            showAlert(title: "Missing Transcript", message: "Enter the consultation text before saving."); return
        }
        let context = PersistenceController.shared.context
        let item = Consultation(context: context)
        item.id = UUID()
        item.patient = patients[patientPicker.selectedRow(inComponent: 0)]
        item.physicianName = physician
        item.branch = branchControl.selectedSegmentIndex == 0 ? "Main Clinic" : "North Branch"
        item.consultationDate = Date()
        item.transcript = transcript
        item.status = "Draft"
        item.consentGiven = true
        item.createdAt = Date()
        let note = SOAPNote(context: context)
        note.id = UUID()
        note.consultation = item
        note.subjective = ""
        note.objective = ""
        note.assessment = ""
        note.plan = ""
        note.status = "Draft"
        note.updatedAt = Date()
        PersistenceController.shared.saveContext()
        navigationController?.pushViewController(SOAPNoteViewController(note: note), animated: true)
    }
}

final class ConsultationDetailViewController: UIViewController {
    private let consultation: Consultation
    init(consultation: Consultation) { self.consultation = consultation; super.init(nibName: nil, bundle: nil) }
    required init?(coder: NSCoder) { fatalError("Use init(consultation:)") }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Consultation"
        view.backgroundColor = Theme.background
        let summary = makeLabel("Patient: \(consultation.patient.fullName)\nDate: \(consultation.consultationDate.formatted(date: .long, time: .shortened))\nPhysician: \(consultation.physicianName)\nBranch: \(consultation.branch)\nStatus: \(consultation.status)\nConsent: \(consultation.consentGiven ? "Recorded" : "Not recorded")")
        let transcript = makeLabel(consultation.transcript)
        let soap = makeButton("Open SOAP Note", image: "doc.text.magnifyingglass")
        soap.addTarget(self, action: #selector(openSOAP), for: .touchUpInside)
        let stack = UIStackView(arrangedSubviews: [summary, makeLabel("Transcript", style: .headline), transcript, soap])
        stack.axis = .vertical
        stack.spacing = 16
        embedInScrollView(stack)
    }

    @objc private func openSOAP() {
        let note: SOAPNote
        if let existing = consultation.soapNote { note = existing }
        else {
            note = SOAPNote(context: PersistenceController.shared.context)
            note.id = UUID(); note.consultation = consultation; note.subjective = ""; note.objective = ""; note.assessment = ""; note.plan = ""; note.status = "Draft"; note.updatedAt = Date()
            PersistenceController.shared.saveContext()
        }
        navigationController?.pushViewController(SOAPNoteViewController(note: note), animated: true)
    }
}
