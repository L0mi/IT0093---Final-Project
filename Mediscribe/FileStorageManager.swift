import Foundation
import UIKit

final class FileStorageManager {
    static let shared = FileStorageManager()
    private let folderName = "PatientMedia"

    private var folderURL: URL? {
        guard let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first else { return nil }
        return base.appendingPathComponent(folderName, isDirectory: true)
    }

    func saveImage(_ image: UIImage) throws -> String {
        guard let data = image.jpegData(compressionQuality: 0.82) else { throw StorageError.encodingFailed }
        let fileName = FileNameGenerator.uniqueJPEGName()
        guard let folderURL else { throw StorageError.folderUnavailable }
        try FileManager.default.createDirectory(at: folderURL, withIntermediateDirectories: true)
        try data.write(to: folderURL.appendingPathComponent(fileName), options: .atomic)
        return fileName
    }

    func loadImage(named fileName: String?) -> UIImage? {
        guard let fileName, !fileName.isEmpty, let folderURL else { return nil }
        return UIImage(contentsOfFile: folderURL.appendingPathComponent(fileName).path)
    }

    func deleteImage(named fileName: String?) throws {
        guard let fileName, !fileName.isEmpty, let folderURL else { return }
        let url = folderURL.appendingPathComponent(fileName)
        if FileManager.default.fileExists(atPath: url.path) { try FileManager.default.removeItem(at: url) }
    }

    enum StorageError: LocalizedError {
        case encodingFailed, folderUnavailable
        var errorDescription: String? {
            switch self {
            case .encodingFailed: "The selected image could not be encoded."
            case .folderUnavailable: "Private application storage is unavailable."
            }
        }
    }
}
