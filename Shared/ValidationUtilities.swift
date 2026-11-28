import Foundation

enum SOAPNoteValidator {
    static func isComplete(subjective: String, objective: String, assessment: String, plan: String) -> Bool {
        [subjective, objective, assessment, plan].allSatisfy {
            !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        }
    }
}

enum ConsultationStatusValidator {
    static let allowedStatuses = ["Draft", "Approved", "Amended"]
    static func isValid(_ status: String) -> Bool { allowedStatuses.contains(status) }
}

enum FileNameGenerator {
    static func uniqueJPEGName(id: UUID = UUID()) -> String { "image-\(id.uuidString).jpg" }
}

enum AccountValidator {
    static func normalizedEmail(_ email: String) -> String {
        email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    }

    static func isValidEmail(_ email: String) -> Bool {
        let parts = normalizedEmail(email).split(separator: "@")
        return parts.count == 2 && !parts[0].isEmpty && parts[1].contains(".")
    }

    static func isValidPassword(_ password: String) -> Bool {
        password.count >= 6
    }
}
