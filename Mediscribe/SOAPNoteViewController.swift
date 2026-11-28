import CoreData
import UIKit

final class SOAPNoteViewController: UIViewController {
    private let note: SOAPNote
    private let statusLabel = makeLabel(style: .headline, color: Theme.teal)
    private let subjective = UITextView()
    private let objective = UITextView()
    private let assessment = UITextView()
    private let plan = UITextView()
    private var baseline = ""

    init(note: SOAPNote) { self.note = note; super.init(nibName: nil, bundle: nil) }
    required init?(coder: NSCoder) { fatalError("Use init(note:)") }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "SOAP Note"
        view.backgroundColor = Theme.background
        [subjective, objective, assessment, plan].forEach {
            $0.font = .preferredFont(forTextStyle: .body)
            $0.layer.borderColor = UIColor.separator.cgColor
            $0.layer.borderWidth = 1
            $0.layer.cornerRadius = 8
            $0.heightAnchor.constraint(equalToConstant: 120).isActive = true
        }
        loadNote()
        let draft = makeButton("Save Draft", image: "square.and.arrow.down")
        draft.addTarget(self, action: #selector(saveDraft), for: .touchUpInside)
        let review = makeButton("Review Note", image: "eye")
        review.addTarget(self, action: #selector(reviewNote), for: .touchUpInside)
        let approve = makeButton("Approve Note", image: "checkmark.seal")
        approve.addTarget(self, action: #selector(approveNote), for: .touchUpInside)
        let revisions = makeButton("View Revision History", image: "clock.arrow.circlepath")
        revisions.addTarget(self, action: #selector(showRevisions), for: .touchUpInside)
        let amend = makeButton("Create Amendment", image: "pencil.and.outline")
        amend.addTarget(self, action: #selector(amendNote), for: .touchUpInside)

        let stack = UIStackView(arrangedSubviews: [
            statusLabel,
            makeLabel("S — Subjective", style: .headline), subjective,
            makeLabel("O — Objective", style: .headline), objective,
            makeLabel("A — Assessment", style: .headline), assessment,
            makeLabel("P — Plan", style: .headline), plan,
            makeLabel("MediScribe does not generate diagnoses. The physician is responsible for all assessment and plan content.", style: .footnote, color: .secondaryLabel),
            draft, review, approve, amend, revisions
        ])
        stack.axis = .vertical
        stack.spacing = 12
        embedInScrollView(stack)
        updateEditingState()
    }

    private func loadNote() {
        subjective.text = note.subjective
        objective.text = note.objective
        assessment.text = note.assessment
        plan.text = note.plan
        baseline = serializedContent()
        statusLabel.text = "Status: \(note.status)"
    }

    private func serializedContent() -> String {
        "S: \(subjective.text ?? "")\nO: \(objective.text ?? "")\nA: \(assessment.text ?? "")\nP: \(plan.text ?? "")"
    }

    private func applyFields(status: String) {
        note.subjective = subjective.text
        note.objective = objective.text
        note.assessment = assessment.text
        note.plan = plan.text
        note.status = status
        note.updatedAt = Date()
        note.consultation.status = status == "Approved" ? "Approved" : "Draft"
        PersistenceController.shared.saveContext()
        baseline = serializedContent()
        statusLabel.text = "Status: \(status)"
        updateEditingState()
    }

    private func updateEditingState() {
        let editable = note.status != "Approved"
        [subjective, objective, assessment, plan].forEach { $0.isEditable = editable; $0.backgroundColor = editable ? .secondarySystemGroupedBackground : .tertiarySystemGroupedBackground }
    }

    @objc private func saveDraft() {
        guard note.status != "Approved" else { showAlert(title: "Read-only Note", message: "Create a traceable amendment instead of overwriting an approved note."); return }
        applyFields(status: "Draft")
        showAlert(title: "Draft Saved", message: "The SOAP note remains editable and requires explicit approval.")
    }

    @objc private func reviewNote() {
        let content = serializedContent()
        guard SOAPNoteValidator.isComplete(subjective: subjective.text, objective: objective.text, assessment: assessment.text, plan: plan.text) else {
            showAlert(title: "Incomplete SOAP Note", message: "Complete all four SOAP sections before approval."); return
        }
        showAlert(title: "Review SOAP Note", message: content)
    }

    @objc private func approveNote() {
        guard note.status != "Approved" else { showAlert(title: "Already Approved", message: "This version is read-only."); return }
        guard SOAPNoteValidator.isComplete(subjective: subjective.text, objective: objective.text, assessment: assessment.text, plan: plan.text) else {
            showAlert(title: "Incomplete SOAP Note", message: "Complete all four sections before approval."); return
        }
        let alert = UIAlertController(title: "Approve Note?", message: "Approval locks this version. Later changes require a traceable amendment.", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Approve", style: .default) { [weak self] _ in
            guard let self else { return }
            self.note.approvedAt = Date()
            self.applyFields(status: "Approved")
            self.showAlert(title: "Note Approved", message: "The approved note is now read-only.")
        })
        present(alert, animated: true)
    }

    @objc private func amendNote() {
        guard note.status == "Approved" else { showAlert(title: "No Amendment Needed", message: "Save changes as a draft until the note is approved."); return }
        let alert = UIAlertController(title: "Amend Approved Note", message: "Enter a reason. The approved version will be captured in revision history before editing is enabled.", preferredStyle: .alert)
        alert.addTextField { $0.placeholder = "Reason for amendment" }
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Create Amendment", style: .default) { [weak self] _ in
            guard let self, let reason = alert.textFields?.first?.text?.trimmingCharacters(in: .whitespacesAndNewlines), !reason.isEmpty else { return }
            let revision = NoteRevision(context: PersistenceController.shared.context)
            revision.id = UUID()
            revision.note = self.note
            revision.revisionNumber = Int32(self.note.revisions.count + 1)
            revision.previousContent = self.baseline
            revision.revisedContent = "Amendment opened; revised content pending."
            revision.revisionReason = reason
            revision.revisedAt = Date()
            self.note.status = "Amended"
            self.note.consultation.status = "Amended"
            self.note.approvedAt = nil
            PersistenceController.shared.saveContext()
            self.statusLabel.text = "Status: Amended"
            self.updateEditingState()
        })
        present(alert, animated: true)
    }

    @objc private func showRevisions() {
        navigationController?.pushViewController(RevisionHistoryViewController(note: note), animated: true)
    }
}

final class RevisionHistoryViewController: UITableViewController {
    private let note: SOAPNote
    private var revisions: [NoteRevision] = []
    init(note: SOAPNote) { self.note = note; super.init(style: .insetGrouped) }
    required init?(coder: NSCoder) { fatalError("Use init(note:)") }
    override func viewDidLoad() {
        super.viewDidLoad(); title = "Revision History"
        revisions = note.revisions.sorted { $0.revisionNumber > $1.revisionNumber }
    }
    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { revisions.count }
    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = UITableViewCell(style: .subtitle, reuseIdentifier: nil)
        let revision = revisions[indexPath.row]
        cell.textLabel?.text = "Revision \(revision.revisionNumber): \(revision.revisionReason)"
        cell.detailTextLabel?.text = revision.revisedAt.formatted(date: .abbreviated, time: .shortened)
        cell.detailTextLabel?.numberOfLines = 2
        return cell
    }
}
