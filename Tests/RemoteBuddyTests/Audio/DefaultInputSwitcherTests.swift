import Foundation
import Testing
@testable import RemoteBuddy

@MainActor
struct DefaultInputSwitcherTests {
    private final class Fake { var uid: String? = "usb-mic" }

    private func make(_ fake: Fake, defaults: UserDefaults = EphemeralUserDefaults()) -> DefaultInputSwitcher {
        return DefaultInputSwitcher(defaults: defaults, currentUID: { fake.uid },
                                    setUID: { fake.uid = $0; return true })
    }

    @Test func switchesAndRestoresWithoutLosingTheOriginal() {
        let fake = Fake()
        let switcher = make(fake)
        switcher.acquire { true }
        switcher.acquire { true }
        #expect(fake.uid == BuddyMicrophoneDevicePolicy.deviceUID)
        switcher.restore()
        #expect(fake.uid == "usb-mic")
    }

    @Test func retriesAfterAFailedRestore() {
        let fake = Fake()
        var fails = false
        let switcher = DefaultInputSwitcher(
            defaults: EphemeralUserDefaults(),
            currentUID: { fake.uid },
            setUID: { if fails { return false }; fake.uid = $0; return true })
        switcher.acquire { true }
        fails = true
        switcher.restore()
        #expect(fake.uid == BuddyMicrophoneDevicePolicy.deviceUID)
        fails = false
        switcher.restore()
        #expect(fake.uid == "usb-mic")
    }

    @Test func restoresAfterTwoConsecutiveIdleTicks() {
        let fake = Fake()
        let switcher = make(fake)
        switcher.acquire { true }
        switcher.tick(isBusy: false)
        switcher.tick(isBusy: true)
        switcher.tick(isBusy: false)
        #expect(fake.uid == BuddyMicrophoneDevicePolicy.deviceUID)
        switcher.tick(isBusy: false)
        #expect(fake.uid == "usb-mic")
    }

    @Test func timerRestoresOnceIdle() async throws {
        let fake = Fake()
        let switcher = make(fake)
        switcher.acquire { false }
        for _ in 0..<60 where fake.uid != "usb-mic" {
            try await Task.sleep(for: .milliseconds(50))
        }
        #expect(fake.uid == "usb-mic")
    }

    @Test func recoversTheOriginalDeviceAfterRelaunch() {
        let fake = Fake()
        let defaults = EphemeralUserDefaults()
        make(fake, defaults: defaults).acquire { true }
        make(fake, defaults: defaults).restore()
        #expect(fake.uid == "usb-mic")
    }

    @Test func doesNothingWhenDisabledOrAlreadyOnTheVirtualMic() {
        var writes = 0
        var reads = 0
        let disabled = DefaultInputSwitcher(
            enabled: false, defaults: EphemeralUserDefaults(),
            currentUID: { reads += 1; return "usb-mic" }, setUID: { _ in writes += 1; return true })
        disabled.acquire { true }
        disabled.restore()
        #expect(reads == 0)
        let onBuddy = DefaultInputSwitcher(
            defaults: EphemeralUserDefaults(),
            currentUID: { BuddyMicrophoneDevicePolicy.deviceUID }, setUID: { _ in writes += 1; return true })
        onBuddy.acquire { true }
        onBuddy.restore()
        #expect(writes == 0)
    }

    @Test func pendingAudioReleaseKeepsTheVirtualMicSelected() {
        let model = BridgeAppModel(settings: AppSettings(defaults: EphemeralUserDefaults()), initialAudioDevices: [])
        #expect(!model.needsBuddyDefaultInput)
        model.audio.pendingVirtualAudioRelease = (1, "test")
        #expect(model.needsBuddyDefaultInput)
    }

    @Test func keepsTheUsersManualChoice() {
        let fake = Fake()
        let switcher = make(fake)
        switcher.acquire { true }
        fake.uid = "airpods"
        switcher.restore()
        #expect(fake.uid == "airpods")
    }
}
