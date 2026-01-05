import SwiftUI
import SwiftData

@main
struct GunlukPlanlayiciApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: Gorev.self)
    }
}
