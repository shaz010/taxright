import SwiftUI

@main
struct TaxRightApp: App {
    @StateObject private var store = EstimatorStore()
    @StateObject private var lock = PrivacyLock()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(store)
                .environmentObject(lock)
        }
    }
}
