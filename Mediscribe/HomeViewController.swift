import CoreData
import UIKit

final class HomeViewController: UIViewController {
    @IBOutlet private weak var welcomeLabel: UILabel?
    private let statsStack = UIStackView()
    private let branchLabel = makeLabel(style: .subheadline, color: .secondaryLabel)

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "MediScribe"
        view.backgroundColor = Theme.background
        buildInterface()
        NotificationCenter.default.addObserver(self, selector: #selector(refresh), name: .NSManagedObjectContextObjectsDidChange, object: PersistenceController.shared.context)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        refresh()
    }

    private func buildInterface() {
        tabBarItem.title = "Home"
        navigationController?.tabBarItem.title = "Home"
        let heading = welcomeLabel ?? makeLabel()
        heading.text = "Welcome, \(AppSettings.shared.physicianName)"
        heading.textColor = Theme.navy
        heading.font = .preferredFont(forTextStyle: .title2).bold()
        branchLabel.text = "Selected branch: \(AppSettings.shared.branch)"
        statsStack.axis = .vertical
        statsStack.spacing = 10

        let quickTitle = makeLabel("Quick Actions", style: .headline)
        let addPatient = makeButton("Add Patient", image: "person.badge.plus")
        addPatient.addTarget(self, action: #selector(addPatientTapped), for: .touchUpInside)
        let newConsultation = makeButton("New Consultation", image: "note.text.badge.plus")
        newConsultation.addTarget(self, action: #selector(newConsultationTapped), for: .touchUpInside)
        let patients = makeButton("View Patients", image: "person.2")
        patients.addTarget(self, action: #selector(showPatients), for: .touchUpInside)
        let consultations = makeButton("View Consultations", image: "doc.text")
        consultations.addTarget(self, action: #selector(showConsultations), for: .touchUpInside)

        let stack = UIStackView(arrangedSubviews: [heading, branchLabel, statsStack, quickTitle, addPatient, newConsultation, patients, consultations])
        stack.axis = .vertical
        stack.spacing = 14
        embedInScrollView(stack)
    }

    @objc private func refresh() {
        branchLabel.text = "Selected branch: \(AppSettings.shared.branch)"
        statsStack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        let store = PersistenceController.shared
        let values = [
            ("Total Patients", store.count("Patient"), "person.2.fill"),
            ("Consultations", store.count("Consultation"), "cross.case.fill"),
            ("Draft Notes", store.count("SOAPNote", predicate: NSPredicate(format: "status == %@", "Draft")), "square.and.pencil"),
            ("Approved Notes", store.count("SOAPNote", predicate: NSPredicate(format: "status == %@", "Approved")), "checkmark.seal.fill"),
            ("Pending Referrals", store.count("Referral", predicate: NSPredicate(format: "status == %@", "Pending")), "arrowshape.turn.up.right.fill"),
            ("Main Clinic Visits", store.count("Consultation", predicate: NSPredicate(format: "branch == %@", "Main Clinic")), "building.2.fill"),
            ("North Branch Visits", store.count("Consultation", predicate: NSPredicate(format: "branch == %@", "North Branch")), "building.fill")
        ]
        values.forEach { title, count, icon in
            let card = cardStack()
            let iconView = UIImageView(image: UIImage(systemName: icon))
            iconView.tintColor = Theme.teal
            iconView.contentMode = .scaleAspectFit
            iconView.setContentHuggingPriority(.required, for: .horizontal)
            iconView.setContentCompressionResistancePriority(.required, for: .horizontal)
            NSLayoutConstraint.activate([
                iconView.widthAnchor.constraint(equalToConstant: 30),
                iconView.heightAnchor.constraint(equalToConstant: 30)
            ])

            let titleLabel = makeLabel(title, style: .headline)
            titleLabel.numberOfLines = 1
            titleLabel.adjustsFontSizeToFitWidth = true
            titleLabel.minimumScaleFactor = 0.8
            let countLabel = makeLabel("\(count)", style: .title2, color: Theme.teal)
            countLabel.setContentHuggingPriority(.required, for: .horizontal)
            countLabel.setContentCompressionResistancePriority(.required, for: .horizontal)

            let row = UIStackView(arrangedSubviews: [iconView, titleLabel, countLabel])
            row.spacing = 12
            row.alignment = .center
            card.addArrangedSubview(row)
            card.heightAnchor.constraint(greaterThanOrEqualToConstant: 64).isActive = true
            statsStack.addArrangedSubview(card)
        }
    }

    @objc @IBAction private func addPatientTapped() {
        guard let controller = storyboard?.instantiateViewController(withIdentifier: "AddPatientViewController") else { return }
        navigationController?.pushViewController(controller, animated: true)
    }

    @objc private func newConsultationTapped() {
        guard let controller = storyboard?.instantiateViewController(withIdentifier: "NewConsultationViewController") else { return }
        navigationController?.pushViewController(controller, animated: true)
    }

    @objc private func showPatients() { tabBarController?.selectedIndex = 1 }
    @objc private func showConsultations() { tabBarController?.selectedIndex = 2 }
}

extension UIFont {
    func bold() -> UIFont { UIFont(descriptor: fontDescriptor.withSymbolicTraits(.traitBold) ?? fontDescriptor, size: pointSize) }
}
