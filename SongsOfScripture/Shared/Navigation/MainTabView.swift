import SwiftUI

@MainActor
struct MainTabView: View {
    var body: some View {
        TabView {
            BookListView()
                .tabItem {
                    Label("Read", systemImage: "book.fill")
                }

            SongDiscoveryView()
                .tabItem {
                    Label("Discover", systemImage: "music.note.list")
                }

            ProfileView()
                .tabItem {
                    Label("Profile", systemImage: "person.fill")
                }
        }
        .tint(AppTheme.accentColor)
    }
}

/// Placeholder for song discovery tab
@MainActor
struct SongDiscoveryView: View {
    var body: some View {
        NavigationStack {
            Text("Discover songs by passage")
                .navigationTitle("Discover")
        }
    }
}
