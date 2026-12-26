// Fork-only: make Remote Buddy Mic the system default input while remote voice is in use.
import Foundation

@MainActor
final class DefaultInputSwitcher {
    // Disabled outside an .app bundle so `swift test` never touches the real system input.
    static let shared = DefaultInputSwitcher(enabled: Bundle.main.bundlePath.hasSuffix(".app"))

    static let previousUIDKey = "fork.previousDefaultInputUID"
    private let enabled: Bool
    private let defaults: UserDefaults
    private let currentUID: () -> String?
    private let setUID: (String) -> Bool
    private var watcher: Timer?
    private var idleTicks = 0

    // shortcut: CoreAudio calls run on the main thread so the switch lands before the
    // dictation shortcut fires; move to a serial audio queue if button presses ever stall.
    init(
        enabled: Bool = true,
        defaults: UserDefaults = .standard,
        currentUID: @escaping () -> String? = { CoreAudioDeviceCatalog.defaultInputDevice()?.uid },
        setUID: @escaping (String) -> Bool = { CoreAudioDeviceCatalog.setDefaultInputDevice(uid: $0) }
    ) {
        self.enabled = enabled
        self.defaults = defaults
        self.currentUID = currentUID
        self.setUID = setUID
    }

    /// Switches now, then restores once `isBusy` stays false for two ticks.
    func acquire(isBusy: @escaping @MainActor @Sendable () -> Bool) {
        guard enabled else { return }
        let buddy = BuddyMicrophoneDevicePolicy.deviceUID
        if let current = currentUID(), current != buddy, setUID(buddy) {
            defaults.set(current, forKey: Self.previousUIDKey)
            AppLogger.shared.write("FORK DEFAULT_INPUT switched")
        }
        guard defaults.string(forKey: Self.previousUIDKey) != nil else { return }
        watcher?.invalidate()
        idleTicks = 0
        let timer = Timer(timeInterval: 0.3, repeats: true) { [weak self] timer in
            guard self != nil else { return timer.invalidate() }
            MainActor.assumeIsolated { self?.tick(isBusy: isBusy()) }
        }
        RunLoop.main.add(timer, forMode: .common)
        watcher = timer
    }

    func tick(isBusy: Bool) {
        idleTicks = isBusy ? 0 : idleTicks + 1
        if idleTicks >= 2 { restore() }
    }

    /// Also used at launch to recover after a crash. A manual change by the user wins.
    func restore() {
        watcher?.invalidate()
        watcher = nil
        guard enabled, let previous = defaults.string(forKey: Self.previousUIDKey) else { return }
        guard currentUID() == BuddyMicrophoneDevicePolicy.deviceUID else {
            defaults.removeObject(forKey: Self.previousUIDKey)
            return
        }
        let restored = setUID(previous)
        // Keep the saved device on failure (e.g. unplugged) so the next idle or launch retries.
        if restored { defaults.removeObject(forKey: Self.previousUIDKey) }
        AppLogger.shared.write("FORK DEFAULT_INPUT restored=\(restored)")
    }
}

extension BridgeAppModel {
    /// The hardware-Fn path ends streaming while buffered audio is still draining into
    /// the virtual mic, so a pending output release counts as busy too.
    var needsBuddyDefaultInput: Bool {
        shouldKeepVirtualAudioActive || audio.pendingVirtualAudioRelease != nil
    }
}
