import XCTest
@testable import MediScribeUtilities

final class MediScribeUtilitiesTests: XCTestCase {
    func testSOAPCompletenessRequiresEverySection() {
        XCTAssertTrue(SOAPNoteValidator.isComplete(subjective: "Headache", objective: "Alert", assessment: "Physician entry", plan: "Follow-up"))
        XCTAssertFalse(SOAPNoteValidator.isComplete(subjective: "Headache", objective: "", assessment: "Physician entry", plan: "Follow-up"))
    }

    func testFileNamesAreUniqueJPEGs() {
        let first = FileNameGenerator.uniqueJPEGName()
        let second = FileNameGenerator.uniqueJPEGName()
        XCTAssertNotEqual(first, second)
        XCTAssertTrue(first.hasSuffix(".jpg"))
    }

    func testConsultationStatusesMatchCoreDataWorkflow() {
        XCTAssertTrue(ConsultationStatusValidator.isValid("Approved"))
        XCTAssertFalse(ConsultationStatusValidator.isValid("Deleted"))
    }

    func testLocalAccountEmailValidation() {
        XCTAssertEqual(AccountValidator.normalizedEmail(" Student@Example.com "), "student@example.com")
        XCTAssertTrue(AccountValidator.isValidEmail("student@example.com"))
        XCTAssertFalse(AccountValidator.isValidEmail("student.example.com"))
    }

    func testLocalAccountPasswordMinimum() {
        XCTAssertTrue(AccountValidator.isValidPassword("sample1"))
        XCTAssertFalse(AccountValidator.isValidPassword("12345"))
    }
}
