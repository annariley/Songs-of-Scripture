import SwiftUI
import SwiftData

@main
struct SongsOfScriptureApp: App {
    private let container: DependencyContainer

    init() {
        container = DependencyContainer.shared
        container.registerAll()
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(container.authViewModel)
                .modelContainer(CacheManager.shared.container)
        }
    }
}
