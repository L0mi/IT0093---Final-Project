import CoreData
import Foundation

final class SyncService {
    static let shared = SyncService()

    // This public demo endpoint keeps synchronization testable immediately. Replace it
    // with the published clinic-reference.json URL by following Documentation/README.md.
    private let endpoint = URL(string: "https://jsonplaceholder.typicode.com/posts?_limit=10")!

    private struct RemotePost: Decodable {
        let id: Int
        let title: String
        let body: String
    }

    private struct ClinicReferenceItem: Decodable {
        let id: Int
        let title: String
        let category: String
        let descriptionText: String
        let updatedAt: String
    }

    private struct ValidatedItem {
        let id: String
        let title: String
        let category: String
        let details: String
    }

    enum SyncError: LocalizedError {
        case badResponse, emptyCollection
        var errorDescription: String? {
            switch self {
            case .badResponse: "The reference server returned an invalid response. Please retry."
            case .emptyCollection: "No valid reference records were returned. Existing local records were preserved."
            }
        }
    }

    func sync(completion: @escaping (Result<Int, Error>) -> Void) {
        URLSession.shared.dataTask(with: endpoint) { data, response, error in
            if let error { DispatchQueue.main.async { completion(.failure(error)) }; return }
            guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode), let data else {
                DispatchQueue.main.async { completion(.failure(SyncError.badResponse)) }
                return
            }
            do {
                let decoder = JSONDecoder()
                let items: [ValidatedItem]
                if let clinicItems = try? decoder.decode([ClinicReferenceItem].self, from: data) {
                    items = clinicItems.map {
                        ValidatedItem(id: String($0.id), title: $0.title, category: $0.category, details: $0.descriptionText)
                    }
                } else {
                    let demoPosts = try decoder.decode([RemotePost].self, from: data)
                    items = demoPosts.map {
                        ValidatedItem(id: String($0.id), title: $0.title, category: "Clinic Reference Information", details: $0.body)
                    }
                }
                let validated = items.filter {
                    !$0.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
                    !$0.details.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                }
                guard !validated.isEmpty else { throw SyncError.emptyCollection }
                PersistenceController.shared.container.performBackgroundTask { context in
                    context.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
                    do {
                        let oldRecords = try context.fetch(SyncRecord.fetchRequest())
                        oldRecords.forEach(context.delete)
                        validated.forEach { item in
                            let record = SyncRecord(context: context)
                            record.id = UUID()
                            record.remoteID = item.id
                            record.title = item.title.capitalized
                            record.category = item.category
                            record.descriptionText = item.details
                            record.updatedAt = Date()
                        }
                        try context.save()
                        DispatchQueue.main.async { completion(.success(validated.count)) }
                    } catch {
                        context.rollback()
                        DispatchQueue.main.async { completion(.failure(error)) }
                    }
                }
            } catch {
                DispatchQueue.main.async { completion(.failure(error)) }
            }
        }.resume()
    }
}
