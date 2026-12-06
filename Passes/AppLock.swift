//
//  AppLock.swift
//  Passes
//
//  The Face ID lock. When it's on in Settings, the app locks every time it goes
//  to the background. The iPhone passcode works as a backup.
//
//  The lock screen lives in its own window on top of everything,
//  so it also covers sheets (a pass being edited, the share sheet …).
//

import SwiftUI
import LocalAuthentication

@Observable
final class AppLock {
    enum CheckResult { case success, failed, unavailable }

    private(set) var isLocked = false
    private(set) var isAuthenticating = false
    private var shouldPrompt = false
    private var hasLaunched = false
    private var window: UIWindow?

    /// The switch in Settings
    private var isEnabled: Bool {
        UserDefaults.standard.bool(forKey: "faceIDLock")
    }

    /// Called whenever the app comes to the front, goes to the app switcher or to the background
    func sceneChanged(to phase: ScenePhase) {
        if !hasLaunched {
            hasLaunched = true
            if isEnabled { lock() }
        }

        switch phase {
        case .background:
            if isEnabled { lock() }
        case .inactive:
            // Control Center, system alerts, the app switcher: nothing to do.
            // The lock (and the cover) only comes when the app goes to the background.
            break
        case .active:
            if isLocked {
                if shouldPrompt {
                    shouldPrompt = false
                    unlock()
                }
            } else {
                hideWindow()
            }
        @unknown default:
            break
        }
    }

    /// Asks for Face ID (or the passcode) and opens the app on success
    func unlock() {
        guard !isAuthenticating else { return }
        isAuthenticating = true
        Task {
            let result = await AppLock.checkOwner(reason: String(localized: "Unlock your passes"))
            isAuthenticating = false
            // .unavailable: Face ID and passcode were removed from the iPhone, so don't lock anyone out
            if result != .failed {
                isLocked = false
                hideWindow()
            }
        }
    }

    /// Face ID with the passcode as a backup
    static func checkOwner(reason: String) async -> CheckResult {
        let context = LAContext()
        var error: NSError?
        guard context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &error) else {
            return .unavailable
        }
        let success = (try? await context.evaluatePolicy(.deviceOwnerAuthentication,
                                                          localizedReason: reason)) ?? false
        return success ? .success : .failed
    }

    // MARK: - The lock window

    private func lock() {
        isLocked = true
        shouldPrompt = true
        showWindow()
    }

    private func showWindow() {
        guard window == nil,
              let scene = UIApplication.shared.connectedScenes
                .first(where: { $0.activationState != .unattached }) as? UIWindowScene
        else { return }

        let window = UIWindow(windowScene: scene)
        window.windowLevel = .alert + 1
        window.rootViewController = UIHostingController(rootView: LockView(lock: self))

        // Same Light / Dark choice as the rest of the app
        switch UserDefaults.standard.string(forKey: "appearance") {
        case "light": window.overrideUserInterfaceStyle = .light
        case "dark": window.overrideUserInterfaceStyle = .dark
        default: break
        }

        window.isHidden = false
        self.window = window
    }

    private func hideWindow() {
        window?.isHidden = true
        window = nil
    }
}

/// What's shown while the app is locked or in the app switcher
struct LockView: View {
    let lock: AppLock

    var body: some View {
        VStack(spacing: 20) {
            Spacer()

            Image(.appIconSVG)
                .resizable()
                .scaledToFit()
                .frame(width: 96, height: 96)

            if lock.isLocked {
                Text("Passes is locked")
                    .font(.appTitle)

                Button {
                    lock.unlock()
                } label: {
                    Label("Unlock", systemImage: "faceid")
                        .font(.appHeadline)
                        .foregroundStyle(.white)
                        .padding(.horizontal, 32)
                        .frame(minHeight: 56)
                        .background(Color.appBlue, in: RoundedRectangle(cornerRadius: 10))
                }
                .opacity(lock.isAuthenticating ? 0 : 1)
            }

            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemBackground))
    }
}
