import SwiftUI
import SwiftData

@main
struct ScratchpadApp: App {
    /// Notes live in SwiftData. Out of the box the app has no iCloud capability, so it signs
    /// like any plain app and notes stay on this device. Once iCloud (CloudKit) is turned on in
    /// Signing & Capabilities, SwiftData mirrors notes to the person's private iCloud database
    /// with no code change, so iPhone and Mac stay in step.
    let container: ModelContainer = {
        let schema = Schema([Note.self])
        do {
            return try ModelContainer(for: schema, configurations: ModelConfiguration(schema: schema))
        } catch {
            // CloudKit could not be set up: fall back to storage on this device only.
            let local = ModelConfiguration(schema: schema, cloudKitDatabase: .none)
            return try! ModelContainer(for: schema, configurations: local)
        }
    }()

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(container)
        #if os(macOS)
        .defaultSize(width: 440, height: 780)
        .windowResizability(.contentMinSize)
        #endif
    }
}
