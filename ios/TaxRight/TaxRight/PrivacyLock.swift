import Foundation
import LocalAuthentication
import SwiftUI

@MainActor
final class PrivacyLock: ObservableObject {
    @Published var isUnlocked = true
    @Published var errorMessage: String?

    func lockIfNeeded(enabled: Bool) {
        isUnlocked = !enabled
        if enabled { authenticate() }
    }

    func authenticate() {
        let context = LAContext()
        var error: NSError?
        guard context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &error) else {
            isUnlocked = true
            errorMessage = "Face ID or passcode is not available on this device."
            return
        }
        context.evaluatePolicy(.deviceOwnerAuthentication, localizedReason: "Unlock TaxRight to view your tax estimate.") { [weak self] success, evalError in
            Task { @MainActor in
                guard let self else { return }
                self.isUnlocked = success
                self.errorMessage = success ? nil : (evalError?.localizedDescription ?? "Authentication failed.")
            }
        }
    }
}
