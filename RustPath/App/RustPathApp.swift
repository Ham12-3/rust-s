import SwiftUI

@main
struct RustPathApp: App {
    @State private var store = ProgressStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(store)
                .tint(Theme.rust)
        }
    }
}

enum Theme {
    /// A rusty orange used for accents.
    static let rust = Color(red: 0.81, green: 0.26, blue: 0.17)
    static let codeBackground = Color(red: 0.11, green: 0.12, blue: 0.15)
    static let codeHeader = Color(red: 0.16, green: 0.17, blue: 0.21)
}
