import SwiftUI

struct RootView: View {
    @EnvironmentObject private var store: EstimatorStore
    @EnvironmentObject private var lock: PrivacyLock
    @Environment(\.horizontalSizeClass) private var sizeClass

    var body: some View {
        Group {
            if store.privacyLockEnabled && !lock.isUnlocked {
                LockScreen()
            } else if sizeClass == .regular {
                NavigationSplitView {
                    StepSidebar()
                } detail: {
                    EstimatorFlow()
                }
            } else {
                NavigationStack {
                    EstimatorFlow()
                }
            }
        }
        .onAppear { lock.lockIfNeeded(enabled: store.privacyLockEnabled) }
        .alert("Resume saved estimate?", isPresented: $store.showResumePrompt) {
            Button("Resume") { store.resume() }
            Button("Start Fresh", role: .destructive) { store.startFresh() }
        } message: {
            Text("A previous TaxRight estimate is stored on this device.")
        }
    }
}

struct LockScreen: View {
    @EnvironmentObject private var lock: PrivacyLock
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "lock.fill").font(.largeTitle)
            Text("TaxRight is locked").font(.title2.bold())
            Text("Use Face ID or your device passcode to view this estimate.")
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
            if let error = lock.errorMessage {
                Text(error).font(.footnote).foregroundStyle(.red)
            }
            Button("Unlock") { lock.authenticate() }
                .buttonStyle(.borderedProminent)
        }
        .padding()
    }
}

struct StepSidebar: View {
    @EnvironmentObject private var store: EstimatorStore
    private let titles = ["Welcome", "Filing Info", "Income", "Dependents", "Deductions & Credits", "Results"]

    var body: some View {
        List(titles.indices, id: \.self) { index in
            Button(titles[index]) { store.step = index }
                .foregroundStyle(store.step == index ? Color.accentColor : Color.primary)
        }
        .navigationTitle("TaxRight 2026")
    }
}
