import Foundation

/// Song service backed by Supabase.
final class SongService: SongServiceProtocol {
    private let supabaseService: SupabaseServiceProtocol

    init(supabaseService: SupabaseServiceProtocol) {
        self.supabaseService = supabaseService
    }

    func fetchSongsForChapter(chapterId: Int) async throws -> [PassageSongLink] {
        try await supabaseService.fetchSongsForChapter(chapterId: chapterId)
    }

    func createLink(songId: String, startVerseId: Int, endVerseId: Int, note: String?) async throws -> PassageSongLink {
        let link = PassageSongLink(
            id: UUID().uuidString,
            userId: "", // RLS will enforce the correct user_id via auth.uid()
            songId: songId,
            passageStartVerseId: startVerseId,
            passageEndVerseId: endVerseId,
            note: note,
            upvoteCount: 0,
            createdAt: Date()
        )
        return try await supabaseService.createPassageSongLink(link)
    }

    func deleteLink(id: String) async throws {
        try await supabaseService.deletePassageSongLink(id: id)
    }

    func upsertSong(_ song: Song) async throws -> Song {
        try await supabaseService.upsertSong(song)
    }

    func fetchUserSavedSongs() async throws -> [Song] {
        try await supabaseService.fetchUserSavedSongs()
    }

    func saveUserSong(songId: String) async throws {
        try await supabaseService.saveUserSong(songId: songId)
    }

    func removeUserSong(songId: String) async throws {
        try await supabaseService.removeUserSong(songId: songId)
    }
}
