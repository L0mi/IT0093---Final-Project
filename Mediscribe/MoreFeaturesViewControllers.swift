import CoreData
import MapKit
import PhotosUI
import UIKit

final class MoreViewController: UITableViewController {
    private let items: [(String, String)] = [
        ("Referrals", "arrowshape.turn.up.right.fill"),
        ("Attachments", "paperclip"),
        ("Clinic Map", "map.fill"),
        ("Remote Resources", "arrow.triangle.2.circlepath"),
        ("Settings", "gearshape.fill"),
        ("Log Out", "rectangle.portrait.and.arrow.right")
    ]

    override func viewDidLoad() {
        super.viewDidLoad(); title = "More"; tableView.backgroundColor = Theme.background
    }
    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { items.count }
    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = UITableViewCell(style: .default, reuseIdentifier: nil)
        cell.textLabel?.text = items[indexPath.row].0
        cell.imageView?.image = UIImage(systemName: items[indexPath.row].1)
        let isLogout = indexPath.row == items.count - 1
        cell.textLabel?.textColor = isLogout ? .systemRed : .label
        cell.imageView?.tintColor = isLogout ? .systemRed : Theme.teal
        cell.accessoryType = isLogout ? .none : .disclosureIndicator
        return cell
    }
    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        if indexPath.row == items.count - 1 {
            confirmLogout()
            return
        }
        let controller: UIViewController
        switch indexPath.row {
        case 0: controller = ReferralsViewController()
        case 1: controller = AttachmentGalleryViewController()
        case 2: controller = ClinicMapViewController()
        case 3: controller = RemoteResourcesViewController()
        case 4: controller = SettingsViewController()
        default: return
        }
        navigationController?.pushViewController(controller, animated: true)
    }

    private func confirmLogout() {
        let alert = UIAlertController(
            title: "Log Out?",
            message: "The local patient database will remain on this device.",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Log Out", style: .destructive) { [weak self] _ in
            LocalAuthService.shared.signOut()
            guard let window = self?.view.window else { return }
            AppRouter.showLogin(on: window)
        })
        present(alert, animated: true)
    }
}

final class ReferralsViewController: UITableViewController {
    private var referrals: [Referral] = []
    override func viewDidLoad() {
        super.viewDidLoad(); title = "Referrals"; tableView.backgroundColor = Theme.background
        navigationItem.rightBarButtonItem = UIBarButtonItem(barButtonSystemItem: .add, target: self, action: #selector(addReferral))
    }
    override func viewWillAppear(_ animated: Bool) { super.viewWillAppear(animated); fetch() }
    private func fetch() {
        let request = Referral.fetchRequest(); request.sortDescriptors = [NSSortDescriptor(key: "createdAt", ascending: false)]
        referrals = (try? PersistenceController.shared.context.fetch(request)) ?? []; tableView.reloadData()
    }
    @objc private func addReferral() { navigationController?.pushViewController(ReferralFormViewController(), animated: true) }
    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { referrals.count }
    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = UITableViewCell(style: .subtitle, reuseIdentifier: nil); let item = referrals[indexPath.row]
        cell.textLabel?.text = "\(item.patient.fullName) → \(item.receivingBranch)"
        cell.detailTextLabel?.text = "\(item.receivingPhysician) • \(item.status) • \(item.reason)"
        cell.detailTextLabel?.numberOfLines = 2; return cell
    }
    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let item = referrals[indexPath.row]
        let sheet = UIAlertController(title: "Update Referral Status", message: item.patient.fullName, preferredStyle: .actionSheet)
        ["Pending", "Accepted", "Completed", "Cancelled"].forEach { status in
            sheet.addAction(UIAlertAction(title: status, style: .default) { [weak self] _ in
                item.status = status; PersistenceController.shared.saveContext(); self?.fetch()
            })
        }
        sheet.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        if let popover = sheet.popoverPresentationController { popover.sourceView = tableView; popover.sourceRect = tableView.rectForRow(at: indexPath) }
        present(sheet, animated: true)
    }
}

final class ReferralFormViewController: UIViewController, UIPickerViewDataSource, UIPickerViewDelegate {
    private let patientPicker = UIPickerView()
    private let branchControl = UISegmentedControl(items: ["Main", "North"])
    private let physician = makeTextField("Receiving physician")
    private let reason = makeTextField("Reason for referral")
    private var patients: [Patient] = []
    override func viewDidLoad() {
        super.viewDidLoad(); title = "New Referral"; view.backgroundColor = Theme.background
        let request = Patient.fetchRequest(); request.sortDescriptors = [NSSortDescriptor(key: "fullName", ascending: true)]
        patients = (try? PersistenceController.shared.context.fetch(request)) ?? []
        patientPicker.dataSource = self; patientPicker.delegate = self; patientPicker.heightAnchor.constraint(equalToConstant: 110).isActive = true
        branchControl.selectedSegmentIndex = 1
        let saveButton = makeButton("Save Referral", image: "arrowshape.turn.up.right.fill"); saveButton.addTarget(self, action: #selector(save), for: .touchUpInside)
        let stack = UIStackView(arrangedSubviews: [makeLabel("Patient", style: .headline), patientPicker, makeLabel("Receiving Branch", style: .headline), branchControl, physician, reason, saveButton])
        stack.axis = .vertical; stack.spacing = 12; embedInScrollView(stack)
    }
    func numberOfComponents(in pickerView: UIPickerView) -> Int { 1 }
    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int { patients.count }
    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? { patients[row].fullName }
    @objc private func save() {
        guard !patients.isEmpty, let doctor = physician.text, !doctor.isEmpty, let reasonText = reason.text, !reasonText.isEmpty else {
            showAlert(title: "Missing Information", message: "Choose a patient and enter the receiving physician and reason."); return
        }
        let item = Referral(context: PersistenceController.shared.context); item.id = UUID(); item.patient = patients[patientPicker.selectedRow(inComponent: 0)]
        item.originatingBranch = AppSettings.shared.branch; item.receivingBranch = branchControl.selectedSegmentIndex == 0 ? "Main Clinic" : "North Branch"
        item.receivingPhysician = doctor; item.reason = reasonText; item.status = "Pending"; item.createdAt = Date()
        PersistenceController.shared.saveContext(); navigationController?.popViewController(animated: true)
    }
}

final class AttachmentGalleryViewController: UICollectionViewController, PHPickerViewControllerDelegate {
    private var attachments: [Attachment] = []
    private var selectedPatient: Patient?
    init() {
        let layout = UICollectionViewFlowLayout(); layout.itemSize = CGSize(width: 150, height: 175); layout.sectionInset = UIEdgeInsets(top: 16, left: 16, bottom: 16, right: 16)
        super.init(collectionViewLayout: layout)
    }
    required init?(coder: NSCoder) { fatalError("Use init()") }
    override func viewDidLoad() {
        super.viewDidLoad(); title = "Attachments"; collectionView.backgroundColor = Theme.background
        collectionView.register(UICollectionViewCell.self, forCellWithReuseIdentifier: "AttachmentCell")
        navigationItem.rightBarButtonItem = UIBarButtonItem(barButtonSystemItem: .add, target: self, action: #selector(pickPhoto)); fetch()
    }
    private func fetch() {
        let request = Attachment.fetchRequest(); request.sortDescriptors = [NSSortDescriptor(key: "createdAt", ascending: false)]
        attachments = (try? PersistenceController.shared.context.fetch(request)) ?? []; collectionView.reloadData()
    }
    @objc private func pickPhoto() {
        let request = Patient.fetchRequest(); request.sortDescriptors = [NSSortDescriptor(key: "fullName", ascending: true)]
        let patients = (try? PersistenceController.shared.context.fetch(request)) ?? []
        guard !patients.isEmpty else { showAlert(title: "No Patient", message: "Add a patient before saving an attachment."); return }
        let sheet = UIAlertController(title: "Attach Images To", message: "Choose the correct patient.", preferredStyle: .actionSheet)
        patients.forEach { patient in
            sheet.addAction(UIAlertAction(title: "\(patient.fullName) (\(patient.patientIdentifier))", style: .default) { [weak self] _ in
                self?.selectedPatient = patient
                self?.showPhotoPicker()
            })
        }
        sheet.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        if let popover = sheet.popoverPresentationController { popover.barButtonItem = navigationItem.rightBarButtonItem }
        present(sheet, animated: true)
    }
    private func showPhotoPicker() {
        var configuration = PHPickerConfiguration(photoLibrary: .shared()); configuration.selectionLimit = 0; configuration.filter = .images
        let picker = PHPickerViewController(configuration: configuration); picker.delegate = self; present(picker, animated: true)
    }
    func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
        picker.dismiss(animated: true)
        guard let patient = selectedPatient else { return }
        results.forEach { result in
            result.itemProvider.loadDataRepresentation(forTypeIdentifier: "public.image") { [weak self] data, error in
                guard let self, let data, let image = UIImage(data: data), error == nil else { return }
                Task { @MainActor in self.saveImage(image, for: patient) }
            }
        }
    }
    private func saveImage(_ image: UIImage, for patient: Patient) {
        do {
            let fileName = try FileStorageManager.shared.saveImage(image)
            let attachment = Attachment(context: PersistenceController.shared.context); attachment.id = UUID(); attachment.patient = patient
            attachment.fileName = fileName; attachment.filePath = fileName; attachment.createdAt = Date(); PersistenceController.shared.saveContext(); fetch()
        } catch { showAlert(title: "Attachment Error", message: error.localizedDescription) }
    }
    override func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int { attachments.count }
    override func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "AttachmentCell", for: indexPath)
        cell.contentView.subviews.forEach { $0.removeFromSuperview() }; let item = attachments[indexPath.item]
        let image = UIImageView(image: FileStorageManager.shared.loadImage(named: item.filePath) ?? UIImage(systemName: "photo")); image.contentMode = .scaleAspectFill; image.clipsToBounds = true; image.layer.cornerRadius = 10
        let label = makeLabel(item.patient.fullName, style: .caption1); label.textAlignment = .center
        let stack = UIStackView(arrangedSubviews: [image, label]); stack.axis = .vertical; stack.spacing = 6; cell.contentView.addSubview(stack); stack.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([stack.topAnchor.constraint(equalTo: cell.contentView.topAnchor), stack.leadingAnchor.constraint(equalTo: cell.contentView.leadingAnchor), stack.trailingAnchor.constraint(equalTo: cell.contentView.trailingAnchor), stack.bottomAnchor.constraint(equalTo: cell.contentView.bottomAnchor), image.heightAnchor.constraint(equalToConstant: 145)])
        return cell
    }
    override func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let item = attachments[indexPath.item]
        let controller = UIViewController(); controller.title = item.fileName; controller.view.backgroundColor = .black
        let imageView = UIImageView(image: FileStorageManager.shared.loadImage(named: item.filePath)); imageView.contentMode = .scaleAspectFit
        controller.view.addSubview(imageView); imageView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([imageView.topAnchor.constraint(equalTo: controller.view.safeAreaLayoutGuide.topAnchor), imageView.leadingAnchor.constraint(equalTo: controller.view.leadingAnchor), imageView.trailingAnchor.constraint(equalTo: controller.view.trailingAnchor), imageView.bottomAnchor.constraint(equalTo: controller.view.bottomAnchor)])
        navigationController?.pushViewController(controller, animated: true)
    }
    override func collectionView(_ collectionView: UICollectionView, contextMenuConfigurationForItemAt indexPath: IndexPath, point: CGPoint) -> UIContextMenuConfiguration? {
        UIContextMenuConfiguration(identifier: nil, previewProvider: nil) { [weak self] _ in
            guard let self else { return UIMenu() }
            return UIMenu(children: [UIAction(title: "Delete Image", image: UIImage(systemName: "trash"), attributes: .destructive) { [weak self] _ in
                guard let self else { return }; let item = self.attachments[indexPath.item]
                try? FileStorageManager.shared.deleteImage(named: item.filePath)
                PersistenceController.shared.context.delete(item); PersistenceController.shared.saveContext(); self.fetch()
            }])
        }
    }
}

final class ClinicMapViewController: UIViewController {
    private struct Branch {
        let name: String
        let coordinate: CLLocationCoordinate2D
    }
    private let branches = [
        Branch(name: "MBB Medical Clinic — Bulacan (Temporary Demo Location)", coordinate: CLLocationCoordinate2D(latitude: 14.8527, longitude: 120.8160)),
        Branch(name: "MBB Medical Clinic — Caloocan (Temporary Demo Location)", coordinate: CLLocationCoordinate2D(latitude: 14.6507, longitude: 120.9676))
    ]
    private let map = MKMapView()
    private let selection = UISegmentedControl(items: ["Bulacan", "Caloocan"])
    private let distanceLabel = makeLabel("Distance unavailable until location permission is granted.", style: .footnote, color: .secondaryLabel)
    private var userLocation: CLLocation?

    override func viewDidLoad() {
        super.viewDidLoad(); title = "Clinic Map"; view.backgroundColor = Theme.background
        selection.selectedSegmentIndex = 0; selection.addTarget(self, action: #selector(branchChanged), for: .valueChanged)
        map.showsUserLocation = true
        let notice = makeLabel("Exact owner-verified coordinates were not supplied. Both markers are clearly labeled temporary demonstration locations and must be replaced before real use.", style: .footnote, color: .systemOrange)
        let stack = UIStackView(arrangedSubviews: [selection, distanceLabel, notice, map]); stack.axis = .vertical; stack.spacing = 10
        view.addSubview(stack); stack.translatesAutoresizingMaskIntoConstraints = false; map.heightAnchor.constraint(greaterThanOrEqualToConstant: 400).isActive = true
        NSLayoutConstraint.activate([stack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 12), stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16), stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16), stack.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -12)])
        branches.forEach { branch in let marker = MKPointAnnotation(); marker.coordinate = branch.coordinate; marker.title = branch.name; marker.subtitle = "Educational prototype only"; map.addAnnotation(marker) }
        LocationManager.shared.onLocationUpdate = { [weak self] location in self?.userLocation = location; self?.refreshDistance() }
        LocationManager.shared.requestCurrentLocation(); showSelectedBranch(animated: false)
    }
    @objc private func branchChanged() { showSelectedBranch(animated: true); refreshDistance() }
    private func showSelectedBranch(animated: Bool) {
        let branch = branches[selection.selectedSegmentIndex]
        map.setRegion(MKCoordinateRegion(center: branch.coordinate, latitudinalMeters: 15000, longitudinalMeters: 15000), animated: animated)
    }
    private func refreshDistance() {
        guard let userLocation else { distanceLabel.text = "Location denied or unavailable. Clinic markers remain visible."; return }
        let branch = branches[selection.selectedSegmentIndex]
        let distance = userLocation.distance(from: CLLocation(latitude: branch.coordinate.latitude, longitude: branch.coordinate.longitude)) / 1000
        distanceLabel.text = String(format: "Approximate straight-line distance: %.1f km", distance)
    }
}

final class SettingsViewController: UIViewController {
    private let nameField = makeTextField("Physician display name")
    private let branch = UISegmentedControl(items: ["Main", "North"])
    private let appearance = UISegmentedControl(items: ["System", "Light", "Dark"])
    private let notifications = UISwitch()
    override func viewDidLoad() {
        super.viewDidLoad(); title = "Settings"; view.backgroundColor = Theme.background
        nameField.text = AppSettings.shared.physicianName
        branch.selectedSegmentIndex = AppSettings.shared.branch == "North Branch" ? 1 : 0
        notifications.isOn = AppSettings.shared.notificationsEnabled
        appearance.selectedSegmentIndex = ["System", "Light", "Dark"].firstIndex(of: AppSettings.shared.appearance) ?? 0
        let notifyRow = UIStackView(arrangedSubviews: [makeLabel("Notifications"), notifications]); notifyRow.distribution = .equalSpacing
        let saveButton = makeButton("Save Settings", image: "gearshape.2.fill"); saveButton.addTarget(self, action: #selector(save), for: .touchUpInside)
        let accountEmail = LocalAuthService.shared.currentAccount?.email ?? "Local account unavailable"
        let accountLabel = makeLabel("Signed in as: \(accountEmail)", style: .footnote, color: .secondaryLabel)
        let stack = UIStackView(arrangedSubviews: [accountLabel, nameField, makeLabel("Preferred Clinic Branch", style: .headline), branch, makeLabel("Appearance", style: .headline), appearance, notifyRow, saveButton, makeLabel("Clinical records are never stored in UserDefaults. The local account password is stored in Keychain.", style: .footnote, color: .secondaryLabel)])
        stack.axis = .vertical; stack.spacing = 14; embedInScrollView(stack)
    }
    @objc private func save() {
        guard let name = nameField.text?.trimmingCharacters(in: .whitespacesAndNewlines), !name.isEmpty else { showAlert(title: "Missing Name", message: "Enter a physician display name."); return }
        AppSettings.shared.physicianName = name
        AppSettings.shared.branch = branch.selectedSegmentIndex == 0 ? "Main Clinic" : "North Branch"
        AppSettings.shared.appearance = ["System", "Light", "Dark"][appearance.selectedSegmentIndex]
        AppSettings.shared.notificationsEnabled = notifications.isOn
        AppSettings.shared.markOnboardingComplete()
        AppSettings.shared.applyAppearance(to: view.window)
        showAlert(title: "Settings Saved", message: "Preferences will remain after relaunch.")
    }
}

final class RemoteResourcesViewController: UITableViewController {
    private var records: [SyncRecord] = []
    override func viewDidLoad() {
        super.viewDidLoad(); title = "Remote Resources"; tableView.backgroundColor = Theme.background
        navigationItem.rightBarButtonItem = UIBarButtonItem(title: "Sync", style: .plain, target: self, action: #selector(sync)); fetch()
    }
    private func fetch() {
        let request = SyncRecord.fetchRequest(); request.sortDescriptors = [NSSortDescriptor(key: "updatedAt", ascending: false)]
        records = (try? PersistenceController.shared.context.fetch(request)) ?? []; tableView.reloadData()
    }
    @objc private func sync() {
        navigationItem.rightBarButtonItem?.isEnabled = false
        SyncService.shared.sync { [weak self] result in
            guard let self else { return }; self.navigationItem.rightBarButtonItem?.isEnabled = true
            switch result { case .success(let count): self.fetch(); self.showAlert(title: "Sync Complete", message: "Saved \(count) non-sensitive remote resource records to Core Data.")
            case .failure(let error): self.showAlert(title: "Sync Failed", message: error.localizedDescription) }
        }
    }
    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { records.count }
    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = UITableViewCell(style: .subtitle, reuseIdentifier: nil); let item = records[indexPath.row]
        cell.textLabel?.text = item.title; cell.detailTextLabel?.text = item.descriptionText; cell.detailTextLabel?.numberOfLines = 2; return cell
    }
}

