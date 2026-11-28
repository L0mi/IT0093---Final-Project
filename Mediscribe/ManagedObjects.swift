import CoreData
import Foundation

@objc(Patient)
final class Patient: NSManagedObject {
    @NSManaged var id: UUID
    @NSManaged var patientIdentifier: String
    @NSManaged var fullName: String
    @NSManaged var dateOfBirth: Date
    @NSManaged var contactNumber: String
    @NSManaged var sex: String
    @NSManaged var branch: String
    @NSManaged var isActive: Bool
    @NSManaged var photoPath: String?
    @NSManaged var createdAt: Date
    @NSManaged var consultations: Set<Consultation>
    @NSManaged var referrals: Set<Referral>
    @NSManaged var attachments: Set<Attachment>
}

@objc(Consultation)
final class Consultation: NSManagedObject {
    @NSManaged var id: UUID
    @NSManaged var physicianName: String
    @NSManaged var branch: String
    @NSManaged var consultationDate: Date
    @NSManaged var transcript: String
    @NSManaged var status: String
    @NSManaged var consentGiven: Bool
    @NSManaged var audioFilePath: String?
    @NSManaged var createdAt: Date
    @NSManaged var patient: Patient
    @NSManaged var soapNote: SOAPNote?
    @NSManaged var referrals: Set<Referral>
}

@objc(SOAPNote)
final class SOAPNote: NSManagedObject {
    @NSManaged var id: UUID
    @NSManaged var subjective: String
    @NSManaged var objective: String
    @NSManaged var assessment: String
    @NSManaged var plan: String
    @NSManaged var status: String
    @NSManaged var approvedAt: Date?
    @NSManaged var updatedAt: Date
    @NSManaged var consultation: Consultation
    @NSManaged var revisions: Set<NoteRevision>
}

@objc(NoteRevision)
final class NoteRevision: NSManagedObject {
    @NSManaged var id: UUID
    @NSManaged var revisionNumber: Int32
    @NSManaged var previousContent: String
    @NSManaged var revisedContent: String
    @NSManaged var revisionReason: String
    @NSManaged var revisedAt: Date
    @NSManaged var note: SOAPNote
}

@objc(Referral)
final class Referral: NSManagedObject {
    @NSManaged var id: UUID
    @NSManaged var originatingBranch: String
    @NSManaged var receivingBranch: String
    @NSManaged var receivingPhysician: String
    @NSManaged var reason: String
    @NSManaged var status: String
    @NSManaged var createdAt: Date
    @NSManaged var patient: Patient
    @NSManaged var consultation: Consultation?
}

@objc(Attachment)
final class Attachment: NSManagedObject {
    @NSManaged var id: UUID
    @NSManaged var fileName: String
    @NSManaged var filePath: String
    @NSManaged var createdAt: Date
    @NSManaged var patient: Patient
}

@objc(SyncRecord)
final class SyncRecord: NSManagedObject {
    @NSManaged var id: UUID
    @NSManaged var remoteID: String
    @NSManaged var title: String
    @NSManaged var category: String
    @NSManaged var descriptionText: String
    @NSManaged var updatedAt: Date
}

extension Patient {
    static func fetchRequest() -> NSFetchRequest<Patient> { NSFetchRequest(entityName: "Patient") }
    var ageText: String {
        let years = Calendar.current.dateComponents([.year], from: dateOfBirth, to: Date()).year ?? 0
        return "\(max(0, years)) years old"
    }
}

extension Consultation {
    static func fetchRequest() -> NSFetchRequest<Consultation> { NSFetchRequest(entityName: "Consultation") }
}

extension SOAPNote {
    static func fetchRequest() -> NSFetchRequest<SOAPNote> { NSFetchRequest(entityName: "SOAPNote") }
}

extension NoteRevision {
    static func fetchRequest() -> NSFetchRequest<NoteRevision> { NSFetchRequest(entityName: "NoteRevision") }
}

extension Referral {
    static func fetchRequest() -> NSFetchRequest<Referral> { NSFetchRequest(entityName: "Referral") }
}

extension Attachment {
    static func fetchRequest() -> NSFetchRequest<Attachment> { NSFetchRequest(entityName: "Attachment") }
}

extension SyncRecord {
    static func fetchRequest() -> NSFetchRequest<SyncRecord> { NSFetchRequest(entityName: "SyncRecord") }
}
