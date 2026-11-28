import CoreData
import Foundation

final class PersistenceController {
    static let shared = PersistenceController()
    let container: NSPersistentContainer
    var context: NSManagedObjectContext { container.viewContext }

    private init(inMemory: Bool = false) {
        container = NSPersistentContainer(name: "MediScribeModel")
        if inMemory {
            container.persistentStoreDescriptions.first?.url = URL(fileURLWithPath: "/dev/null")
        }
        container.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
        container.viewContext.automaticallyMergesChangesFromParent = true
    }

    func loadAndSeed() {
        container.loadPersistentStores { _, error in
            if let error {
                assertionFailure("Core Data failed to load: \(error.localizedDescription)")
                return
            }
            self.seedDemoDataIfNeeded()
        }
    }

    func saveContext() {
        guard context.hasChanges else { return }
        do { try context.save() }
        catch { assertionFailure("Core Data save failed: \(error.localizedDescription)") }
    }

    func count(_ entityName: String, predicate: NSPredicate? = nil) -> Int {
        let request = NSFetchRequest<NSFetchRequestResult>(entityName: entityName)
        request.predicate = predicate
        return (try? context.count(for: request)) ?? 0
    }

    func nextPatientIdentifier() -> String {
        String(format: "MS-%04d", count("Patient") + 1)
    }

    func possibleDuplicate(name: String, dateOfBirth: Date) -> Patient? {
        let request = Patient.fetchRequest()
        let start = Calendar.current.startOfDay(for: dateOfBirth)
        let end = Calendar.current.date(byAdding: .day, value: 1, to: start) ?? dateOfBirth
        request.fetchLimit = 1
        request.predicate = NSPredicate(
            format: "fullName =[c] %@ AND dateOfBirth >= %@ AND dateOfBirth < %@",
            name.trimmingCharacters(in: .whitespacesAndNewlines), start as NSDate, end as NSDate
        )
        return try? context.fetch(request).first
    }

    private func seedDemoDataIfNeeded() {
        guard count("Patient") == 0 else { return }
        let calendar = Calendar.current
        let patient = Patient(context: context)
        patient.id = UUID()
        patient.patientIdentifier = "MS-0001"
        patient.fullName = "Ana Reyes"
        patient.dateOfBirth = calendar.date(from: DateComponents(year: 1992, month: 5, day: 14)) ?? Date()
        patient.contactNumber = "0917 555 0101"
        patient.sex = "Female"
        patient.branch = "Main Clinic"
        patient.isActive = true
        patient.createdAt = Date()

        let consultation = Consultation(context: context)
        consultation.id = UUID()
        consultation.patient = patient
        consultation.physicianName = "Dr. Maria Santos"
        consultation.branch = "Main Clinic"
        consultation.consultationDate = Date()
        consultation.transcript = "Fictional demo: Patient reports a mild headache since yesterday."
        consultation.status = "Draft"
        consultation.consentGiven = true
        consultation.createdAt = Date()

        let note = SOAPNote(context: context)
        note.id = UUID()
        note.consultation = consultation
        note.subjective = "Fictional demo: mild headache since yesterday."
        note.objective = "Fictional demo: patient appears comfortable."
        note.assessment = "For physician entry."
        note.plan = "For physician entry."
        note.status = "Draft"
        note.updatedAt = Date()
        saveContext()
    }
}
