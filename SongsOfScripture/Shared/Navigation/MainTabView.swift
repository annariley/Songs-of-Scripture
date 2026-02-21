import SwiftUI

struct MainTabView: View {
    var body: some View {
        TabView {
            Tab("Read", systemImage: "book.fill") {
                BookListView()
            }

            Tab("Discover", systemImage: "music.note.list") {
                SongDiscoveryView()
            }

            Tab("Profile", systemImage: "person.fill") {
                ProfileView()
            }
        }
        .tint(AppTheme.accentColor)
    }
}

/// Placeholder for song discovery tab
struct SongDiscoveryView: View {
    var body: some View {
        NavigationStack {
            Text("Discover songs by passage")
                .navigationTitle("Discover")
        }
    }
}
