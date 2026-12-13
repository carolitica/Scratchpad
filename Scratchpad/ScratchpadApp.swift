import SwiftUI
import SwiftData

@main
struct ScratchpadApp: App {
    /// Notes live in SwiftData. With the iCloud capability (CloudKit) enabled, SwiftData mirrors
    /// them to the person's private iCloud database, so iPhone and Mac stay in step.
    /// Without it (for example, signing with a free Apple account), notes stay on this device.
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
