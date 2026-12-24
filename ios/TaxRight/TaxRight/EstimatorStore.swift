import Foundation
import SwiftUI

@MainActor
final class EstimatorStore: ObservableObject {
    @Published var input = TaxInput()
    @Published var step = 0
    @Published var showResumePrompt = false
    @Published var privacyLockEnabled = false

    private let saveKey = "taxright_2026_ios_session"
    private let lockKey = "taxright_privacy_lock"

    var result: TaxResult { TaxEngine.calculate(input) }

    init() {
        privacyLockEnabled = UserDefaults.standard.bool(forKey: lockKey)
        if let data = UserDefaults.standard.data(forKey: saveKey),
           let saved = try? JSONDecoder().decode(TaxInput.self, from: data),
           TaxEngine.hasMeaningfulSession(saved) {
            showResumePrompt = true
        }
    }

    func resume() {
        if let data = UserDefaults.standard.data(forKey: saveKey),
           let saved = try? JSONDecoder().decode(TaxInput.self, from: data) {
            input = saved
            step = 1
        }
        showResumePrompt = false
    }

    func startFresh() {
        UserDefaults.standard.removeObject(forKey: saveKey)
        input = TaxInput()
        step = 0
        showResumePrompt = false
    }

    func persist() {
        guard TaxEngine.hasMeaningfulSession(input) else { return }
        if let data = try? JSONEncoder().encode(input) {
            UserDefaults.standard.set(data, forKey: saveKey)
        }
    }

    func exportJSON() -> Data? {
        try? JSONEncoder().encode(input)
    }

    func importJSON(_ data: Data) throws {
        input = try JSONDecoder().decode(TaxInput.self, from: data)
        persist()
        step = 1
    }

    func setPrivacyLock(_ enabled: Bool) {
        privacyLockEnabled = enabled
        UserDefaults.standard.set(enabled, forKey: lockKey)
    }
}
