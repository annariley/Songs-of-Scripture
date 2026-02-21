import Foundation
import SwiftData

/// Manages the SwiftData model container used for local caching.
@MainActor
final class CacheManager {
    static let shared = CacheManager()

    let container: ModelContainer

    private init() {
        let schema = Schema([
            CachedPassage.self,
            CachedSong.self,
            CachedBibleBook.self
        ])

        let configuration = ModelConfiguration(
            "SongsOfScriptureCache",
            schema: schema,
            isStoredInMemoryOnly: false
        )

        do {
            container = try ModelContainer(for: schema, configurations: [configuration])
        } catch {
            fatalError("Failed to create SwiftData container: \(error)")
        }
    }

    var context: ModelContext {
        container.mainContext
    }

    /// Clear all cached data.
    func clearAll() throws {
        try context.delete(model: CachedPassage.self)
        try context.delete(model: CachedSong.self)
        try context.delete(model: CachedBibleBook.self)
        try context.save()
    }
}
