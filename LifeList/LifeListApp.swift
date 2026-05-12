import SwiftData
import SwiftUI

@main
struct LifeListApp: App {
    var body: some Scene {
        WindowGroup {
            RootView()
        }
        .modelContainer(for: [
            UserProfile.self,
            Dream.self,
            DreamStep.self,
            HighlightMoment.self
        ])
    }
}
