import SwiftUI

@main
struct My2027App: App {
    @StateObject private var store = YearStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
        }
    }
}
