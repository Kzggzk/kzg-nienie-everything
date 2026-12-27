import Foundation
import UIKit

/// Pure UIKit multi-phase tactile feedback engine for NieNie Everything (`com.kzg.nienie`).
/// Uses exclusively `UIImpactFeedbackGenerator`, `UISelectionFeedbackGenerator`, and
/// `UINotificationFeedbackGenerator` so haptics remain resilient across backgrounding,
/// Simulator runs, Low Power Mode, and concurrent 44.1 kHz stereo binaural playback.
@MainActor
public final class NieNieHapticsEngine {
    public static let shared = NieNieHapticsEngine()

    private static let enabledDefaultsKey = "nienie.haptics.enabled"

    /// Persisted user preference toggling all tactile haptics immediately.
    public var isEnabled: Bool {
        didSet {
            UserDefaults.standard.set(isEnabled, forKey: Self.enabledDefaultsKey)
            if !isEnabled {
                pauseForBackground()
            }
        }
    }

    private var isPrepared: Bool = false
    private var lastStressTickTime: TimeInterval = 0
    private var lastCrackSnapTime: TimeInterval = 0
    private var lastShatterBurstTime: TimeInterval = 0
    private var lastKnifeSliceTime: TimeInterval = 0
    private var lastCarveCurlTime: TimeInterval = 0
    private var lastBrassTapTime: TimeInterval = 0
    private var lastRollerRumbleTime: TimeInterval = 0
    private var lastBubblePopTime: TimeInterval = 0
    private var lastUnlockChimeTime: TimeInterval = 0
    private var lastSelectionTime: TimeInterval = 0
    private var carveTogglePhase: Bool = false

    private lazy var softImpact = UIImpactFeedbackGenerator(style: .soft)
    private lazy var lightImpact = UIImpactFeedbackGenerator(style: .light)
    private lazy var mediumImpact = UIImpactFeedbackGenerator(style: .medium)
    private lazy var heavyImpact = UIImpactFeedbackGenerator(style: .heavy)
    private lazy var rigidImpact = UIImpactFeedbackGenerator(style: .rigid)
    private lazy var selectionGenerator = UISelectionFeedbackGenerator()
    private lazy var notificationGenerator = UINotificationFeedbackGenerator()

    private init() {
        if UserDefaults.standard.object(forKey: Self.enabledDefaultsKey) == nil {
            self.isEnabled = true
        } else {
            self.isEnabled = UserDefaults.standard.bool(forKey: Self.enabledDefaultsKey)
        }
    }

    /// Active-foreground and Low Power Mode safety gate.
    private var canFireHaptics: Bool {
        isEnabled
            && UIApplication.shared.applicationState == .active
            && !ProcessInfo.processInfo.isLowPowerModeEnabled
    }

    private func clampedUnit(_ value: Double, fallback: Double) -> Double {
        guard value.isFinite else { return fallback }
        return Swift.min(Swift.max(value, 0.0), 1.0)
    }

    private func clampedIntensity(_ value: Double, min lower: Double, max upper: Double, fallback: Double) -> CGFloat {
        let finiteValue = value.isFinite ? value : fallback
        return CGFloat(Swift.min(Swift.max(finiteValue, lower), upper))
    }

    /// Lazily prepares UIKit tactile generators strictly while the app is active in the foreground.
    public func warmUpIfSupported() {
        guard canFireHaptics, !isPrepared else { return }
        softImpact.prepare()
        lightImpact.prepare()
        mediumImpact.prepare()
        heavyImpact.prepare()
        rigidImpact.prepare()
        selectionGenerator.prepare()
        notificationGenerator.prepare()
        isPrepared = true
    }

    /// Clears prepared tactile state whenever the app transitions to inactive or background.
    public func pauseForBackground() {
        isPrepared = false
    }

    /// Rising elastic stress micro-pulse felt as pressure builds inside a specimen (`intensity` in `0.0...1.0`).
    public func playStressTick(intensity: Double) {
        guard canFireHaptics else { return }
        let now = ProcessInfo.processInfo.systemUptime
        guard now - lastStressTickTime >= 0.042 else { return }
        lastStressTickTime = now

        let norm = clampedUnit(intensity, fallback: 0.45)
        if norm > 0.55 {
            let amp = clampedIntensity(0.36 + norm * 0.36, min: 0.34, max: 0.72, fallback: 0.54)
            lightImpact.impactOccurred(intensity: amp)
            lightImpact.prepare()
        } else {
            let amp = clampedIntensity(0.26 + norm * 0.36, min: 0.24, max: 0.52, fallback: 0.36)
            softImpact.impactOccurred(intensity: amp)
            softImpact.prepare()
        }
        isPrepared = true
    }

    /// Crisp brittle fissure snap when a frost shell, sugar crust, or crystal vein splits (`hardness` in `0.0...1.0`).
    public func playCrackSnap(hardness: Double) {
        guard canFireHaptics else { return }
        let now = ProcessInfo.processInfo.systemUptime
        guard now - lastCrackSnapTime >= 0.038 else { return }
        lastCrackSnapTime = now

        let norm = clampedUnit(hardness, fallback: 0.65)
        if norm > 0.58 {
            let amp = clampedIntensity(0.46 + norm * 0.46, min: 0.42, max: 0.92, fallback: 0.74)
            rigidImpact.impactOccurred(intensity: amp)
            rigidImpact.prepare()
        } else {
            let amp = clampedIntensity(0.38 + norm * 0.44, min: 0.34, max: 0.80, fallback: 0.58)
            mediumImpact.impactOccurred(intensity: amp)
            mediumImpact.prepare()
        }
        isPrepared = true
    }

    /// Dramatic multi-phase fracture burst when a specimen shatters into shards (`intensity` in `0.0...1.0`).
    public func playShatterBurst(intensity: Double) {
        guard canFireHaptics else { return }
        let now = ProcessInfo.processInfo.systemUptime
        guard now - lastShatterBurstTime >= 0.110 else { return }
        lastShatterBurstTime = now

        let norm = clampedUnit(intensity, fallback: 0.88)
        let primaryAmp = clampedIntensity(0.65 + norm * 0.35, min: 0.60, max: 1.0, fallback: 0.90)
        heavyImpact.impactOccurred(intensity: primaryAmp)
        heavyImpact.prepare()

        let crispEchoAmp = clampedIntensity(0.38 + norm * 0.32, min: 0.32, max: 0.72, fallback: 0.56)
        rigidImpact.impactOccurred(intensity: crispEchoAmp)
        rigidImpact.prepare()
        isPrepared = true
    }

    /// Damascus knife shear-grain texture felt while slicing cleanly through frost, fruit, or soap (`resistance` in `0.0...1.0`).
    public func playKnifeSliceGrain(resistance: Double) {
        guard canFireHaptics else { return }
        let now = ProcessInfo.processInfo.systemUptime
        guard now - lastKnifeSliceTime >= 0.045 else { return }
        lastKnifeSliceTime = now

        let norm = clampedUnit(resistance, fallback: 0.50)
        if norm > 0.60 {
            let amp = clampedIntensity(0.36 + norm * 0.44, min: 0.34, max: 0.80, fallback: 0.62)
            mediumImpact.impactOccurred(intensity: amp)
            mediumImpact.prepare()
        } else {
            let amp = clampedIntensity(0.28 + norm * 0.38, min: 0.26, max: 0.64, fallback: 0.44)
            lightImpact.impactOccurred(intensity: amp)
            lightImpact.prepare()
        }
        isPrepared = true
    }

    /// Delicate rhythmic curl detent as the artisan carving blade lifts translucent soap or wax ribbons.
    public func playCarveCurlTick() {
        guard canFireHaptics else { return }
        let now = ProcessInfo.processInfo.systemUptime
        guard now - lastCarveCurlTime >= 0.052 else { return }
        lastCarveCurlTime = now

        carveTogglePhase.toggle()
        if carveTogglePhase {
            selectionGenerator.selectionChanged()
            selectionGenerator.prepare()
        } else {
            lightImpact.impactOccurred(intensity: 0.28)
            lightImpact.prepare()
        }
        isPrepared = true
    }

    /// Sharp metallic brass-spoon impact felt when tapping hard sugar glass, ice, or porcelain (`hardness` in `0.0...1.0`).
    public func playBrassTap(hardness: Double) {
        guard canFireHaptics else { return }
        let now = ProcessInfo.processInfo.systemUptime
        guard now - lastBrassTapTime >= 0.055 else { return }
        lastBrassTapTime = now

        let norm = clampedUnit(hardness, fallback: 0.72)
        let amp = clampedIntensity(0.46 + norm * 0.48, min: 0.44, max: 0.94, fallback: 0.78)
        rigidImpact.impactOccurred(intensity: amp)
        rigidImpact.prepare()
        isPrepared = true
    }

    /// Continuous wave-front crunch pulse under the oiled walnut roller (`intensity` in `0.0...1.0`).
    public func playRollerRumbleTick(intensity: Double) {
        guard canFireHaptics else { return }
        let now = ProcessInfo.processInfo.systemUptime
        guard now - lastRollerRumbleTime >= 0.036 else { return }
        lastRollerRumbleTime = now

        let norm = clampedUnit(intensity, fallback: 0.55)
        if norm > 0.50 {
            let amp = clampedIntensity(0.36 + norm * 0.42, min: 0.34, max: 0.78, fallback: 0.58)
            mediumImpact.impactOccurred(intensity: amp)
            mediumImpact.prepare()
        } else {
            let amp = clampedIntensity(0.30 + norm * 0.34, min: 0.28, max: 0.56, fallback: 0.42)
            softImpact.impactOccurred(intensity: amp)
            softImpact.prepare()
        }
        isPrepared = true
    }

    /// Snappy membrane pop scaled by cell pitch (`pitchNorm` in `0.0...1.0`, higher pitch = crisper lighter pop).
    public func playBubblePop(pitchNorm: Double) {
        guard canFireHaptics else { return }
        let now = ProcessInfo.processInfo.systemUptime
        guard now - lastBubblePopTime >= 0.028 else { return }
        lastBubblePopTime = now

        let norm = clampedUnit(pitchNorm, fallback: 0.55)
        if norm >= 0.45 {
            let amp = clampedIntensity(0.42 + (1.0 - norm) * 0.30, min: 0.38, max: 0.72, fallback: 0.54)
            lightImpact.impactOccurred(intensity: amp)
            lightImpact.prepare()
        } else {
            let amp = clampedIntensity(0.48 + (0.45 - norm) * 0.55, min: 0.44, max: 0.76, fallback: 0.62)
            mediumImpact.impactOccurred(intensity: amp)
            mediumImpact.prepare()
        }
        isPrepared = true
    }

    /// Celebratory haptic chime when unlocking a Pro specimen, All-Access Vault, or Achievement milestone.
    public func playUnlockChime() {
        guard canFireHaptics else { return }
        let now = ProcessInfo.processInfo.systemUptime
        guard now - lastUnlockChimeTime >= 0.260 else { return }
        lastUnlockChimeTime = now

        notificationGenerator.notificationOccurred(.success)
        notificationGenerator.prepare()
        isPrepared = true
    }

    /// Crisp subtle selection detent for tool switches, studio surfaces, specimen picks, and theme toggles.
    public func playSelection() {
        guard canFireHaptics else { return }
        let now = ProcessInfo.processInfo.systemUptime
        guard now - lastSelectionTime >= 0.020 else { return }
        lastSelectionTime = now

        selectionGenerator.selectionChanged()
        selectionGenerator.prepare()
        isPrepared = true
    }
}
