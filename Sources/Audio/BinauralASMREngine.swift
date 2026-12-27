import AVFoundation
import Foundation
import os

// MARK: - Live 24-Band Binaural ASMR Spectrogram Snapshot

/// Thread-safe snapshot of real-time 24-band binaural ASMR frequency energy (`80 Hz` to `14 kHz`),
/// independent left/right ear loudness meters, dominant peak frequency, active spatial pan, and mute state.
public struct ASMRSpectrumSnapshot: Equatable, Sendable {
    /// 24 logarithmically spaced normalized (`0...1`) frequency bands spanning `80 Hz` to `14,000 Hz`.
    public var bands: [Double]
    /// Instantaneous post-gain left-ear RMS meter level (`0...1`).
    public var leftLevel: Double
    /// Instantaneous post-gain right-ear RMS meter level (`0...1`).
    public var rightLevel: Double
    /// Dominant peak acoustic frequency in Hertz (`0.0` when silent or muted).
    public var peakFrequencyHz: Double
    /// Current active spatial pan (`-1.0` full left ear ... `+1.0` full right ear).
    public var activePan: Double
    /// Whether audio output is currently muted.
    public var isMuted: Bool

    public static let bandCount: Int = 24

    public init(
        bands: [Double] = Array(repeating: 0.0, count: 24),
        leftLevel: Double = 0.0,
        rightLevel: Double = 0.0,
        peakFrequencyHz: Double = 0.0,
        activePan: Double = 0.0,
        isMuted: Bool = false
    ) {
        var sanitized = [Double](repeating: 0.0, count: Self.bandCount)
        let copyCount = min(bands.count, Self.bandCount)
        for idx in 0..<copyCount {
            let val = bands[idx]
            sanitized[idx] = val.isFinite ? min(max(val, 0.0), 1.0) : 0.0
        }
        self.bands = sanitized
        self.leftLevel = leftLevel.isFinite ? min(max(leftLevel, 0.0), 1.0) : 0.0
        self.rightLevel = rightLevel.isFinite ? min(max(rightLevel, 0.0), 1.0) : 0.0
        self.peakFrequencyHz = peakFrequencyHz.isFinite ? max(peakFrequencyHz, 0.0) : 0.0
        self.activePan = activePan.isFinite ? min(max(activePan, -1.0), 1.0) : 0.0
        self.isMuted = isMuted
    }
}

// MARK: - Binaural Acoustic EQ Presets

/// Real-time stereo audio-thread EQ and spatial binaural shaping presets for **捏捏万物 · NieNie Everything**.
public enum BinauralEQPreset: String, CaseIterable, Codable, Hashable, Identifiable, Sendable {
    case standardMacro
    case ultraCloseWhisper
    case subZeroCrisp
    case deepRelaxBass

    public var id: String { rawValue }

    public var titleEN: String {
        switch self {
        case .standardMacro: return "Macro Studio"
        case .ultraCloseWhisper: return "Close Whisper"
        case .subZeroCrisp: return "Sub-Zero Crisp"
        case .deepRelaxBass: return "Deep Velvet"
        }
    }

    public var titleZH: String {
        switch self {
        case .standardMacro: return "微距棚拍"
        case .ultraCloseWhisper: return "贴耳耳语"
        case .subZeroCrisp: return "极寒清脆"
        case .deepRelaxBass: return "低频助眠"
        }
    }

    public var subtitleEN: String {
        switch self {
        case .standardMacro:
            return "Balanced reference binaural acoustics with natural ear-proximity sparkle"
        case .ultraCloseWhisper:
            return "Boosts 4–12 kHz ear-proximity air and widens stereo ITD for close-up tingles"
        case .subZeroCrisp:
            return "Sharpens crystal ice & sugar transients with high-Q resonant definition"
        case .deepRelaxBass:
            return "Warms 120–450 Hz bass thud and rolls off harsh highs above 9 kHz for sleep"
        }
    }

    public var subtitleZH: String {
        switch self {
        case .standardMacro:
            return "均衡影棚微距声场，忠实还原 12 种材质的原生脆裂质感"
        case .ultraCloseWhisper:
            return "增强 4–12 kHz 贴耳空气感并微拓双耳时间差，放大细微酥麻耳语"
        case .subZeroCrisp:
            return "锐化冰晶与玻璃糖壳高频瞬态与清冽泛音，脆裂层次更利落"
        case .deepRelaxBass:
            return "温暖增强 120–450 Hz 低频包裹感并柔化 9 kHz 以上高频，专为睡前助眠"
        }
    }

    public var systemImage: String {
        switch self {
        case .standardMacro: return "mic.fill"
        case .ultraCloseWhisper: return "ear.fill"
        case .subZeroCrisp: return "snowflake"
        case .deepRelaxBass: return "moon.zzz.fill"
        }
    }

    public func title(isChinese: Bool) -> String {
        isChinese ? titleZH : titleEN
    }

    public func subtitle(isChinese: Bool) -> String {
        isChinese ? subtitleZH : subtitleEN
    }
}

// MARK: - Real-Time Stereo Binaural ASMR Procedural DSP Engine

/// Hyper-real 44.1 kHz stereo binaural ASMR procedural acoustic synthesizer for **捏捏万物 · NieNie Everything**.
///
/// Architecture & Real-Time Guarantees:
/// - **Zero bundled audio files**: All 12 physical material acoustic models (`AcousticProfile`),
///   multi-tool continuous friction, and 4 studio room atmospheres (`StudioEnvironment`) are synthesized
///   mathematically in real time inside a stereo `AVAudioSourceNode` render callback.
/// - **True Binaural Stereo Imaging**: Combines constant-power + head-shadow Interaural Level Difference (`ILD`),
///   true sub-millisecond Interaural Time Delay (`ITD` up to 30 samples via an inline 64-sample
///   scatter-add stereo ring buffer), and a `3.5 kHz – 11 kHz` Ear-Proximity High-Shelf Presence Boost
///   paired with 4 real-time stereo `BinauralEQPreset` acoustic contours.
/// - **Real-time render-thread safety**: Uses `os_unfair_lock_trylock` against value-type shared control state,
///   an inline 16-slot event ring queue, fixed-capacity inline voice banks, and an inline 24-band filter bank —
///   zero Swift heap allocations, zero `@MainActor` crossings, and zero mutex blocking on the audio render thread.
/// - **Headless CI Simulator resilience**: Checks `outputNode.outputFormat(forBus: 0).sampleRate > 0` before
///   starting hardware output, catches all session/engine errors gracefully, and provides deterministic stereo
///   offline rendering via `renderOfflineFrames(_:)` for unit tests.
public final class BinauralASMREngine: @unchecked Sendable {

    // MARK: - Constants

    public static let defaultSampleRate: Double = 44_100.0
    public static let spectrumBandCount: Int = 24

    // MARK: - Properties

    private let lifecycleLock = NSLock()
    private let dspCore: NieNieDSPCore
    private let allowHardwareOutput: Bool

    private var audioEngine: AVAudioEngine?
    private var sourceNode: AVAudioSourceNode?
    private var isEngineRunning: Bool = false
    private var shouldResumeAfterBackground: Bool = false
    private var shouldResumeAfterInterruption: Bool = false
    private var notificationTokens: [NSObjectProtocol] = []

    private var studio: StudioEnvironment
    private var settings: NieNieAudioSettings
    private var eqPreset: BinauralEQPreset = .standardMacro

    // MARK: - Initialization & Lifecycle

    public init(
        initialStudio: StudioEnvironment = .midnightSlate,
        initialSettings: NieNieAudioSettings = .defaultSettings,
        autoStart: Bool = false,
        allowHardwareOutput: Bool = true
    ) {
        self.allowHardwareOutput = allowHardwareOutput
        self.studio = initialStudio
        self.settings = Self.sanitizeSettings(initialSettings)
        self.dspCore = NieNieDSPCore(
            sampleRate: Float(Self.defaultSampleRate),
            studio: initialStudio,
            settings: self.settings
        )
        if allowHardwareOutput {
            registerSessionObservers()
            if autoStart {
                start()
            }
        }
    }

    deinit {
        removeSessionObservers()
        stopInternal()
    }

    // MARK: - Read-Only Inspection Properties

    public var isRunning: Bool {
        lifecycleLock.lock()
        defer { lifecycleLock.unlock() }
        return isEngineRunning
    }

    public var currentStudio: StudioEnvironment {
        lifecycleLock.lock()
        defer { lifecycleLock.unlock() }
        return studio
    }

    public var currentEQPreset: BinauralEQPreset {
        lifecycleLock.lock()
        defer { lifecycleLock.unlock() }
        return eqPreset
    }

    public var currentSettings: NieNieAudioSettings {
        lifecycleLock.lock()
        defer { lifecycleLock.unlock() }
        return settings
    }

    public var asmrVolume: Double {
        currentSettings.asmrVolume
    }

    public var roomAmbienceVolume: Double {
        currentSettings.roomAmbienceVolume
    }

    public var binauralWidth: Double {
        currentSettings.binauralWidth
    }

    public var earProximityBoost: Double {
        currentSettings.earProximityBoost
    }

    public var isMuted: Bool {
        currentSettings.muted
    }

    public var mixWithOthers: Bool {
        currentSettings.mixWithOtherAudio
    }

    // MARK: - Engine Start / Pause / Resume / Stop

    /// Configures `AVAudioSession` and starts the real-time stereo binaural `AVAudioEngine` graph.
    /// Never throws; degrades safely to offline-ready state on headless simulators without audio hardware.
    public func start() {
        lifecycleLock.lock()
        defer { lifecycleLock.unlock() }
        startLocked()
    }

    /// Pauses hardware rendering when entering background to preserve battery and thermal headroom.
    public func pauseForBackground() {
        lifecycleLock.lock()
        defer { lifecycleLock.unlock() }

        shouldResumeAfterBackground = isEngineRunning
        dspCore.setOutputPaused(true)
        if let engine = audioEngine, engine.isRunning {
            engine.pause()
        }
        isEngineRunning = false
    }

    /// Resumes the audio graph on foreground return or first user interaction.
    public func resumeIfNeeded() {
        lifecycleLock.lock()
        defer { lifecycleLock.unlock() }

        if isEngineRunning {
            dspCore.setOutputPaused(false)
            return
        }
        if shouldResumeAfterBackground || audioEngine == nil {
            shouldResumeAfterBackground = false
            startLocked()
        } else if let engine = audioEngine {
            configureAudioSessionLocked()
            do {
                try engine.start()
                isEngineRunning = true
                dspCore.setOutputPaused(false)
            } catch {
                isEngineRunning = false
            }
        }
    }

    /// Tears down the hardware audio engine while preserving DSP configuration.
    public func stop() {
        lifecycleLock.lock()
        defer { lifecycleLock.unlock() }
        shouldResumeAfterBackground = false
        shouldResumeAfterInterruption = false
        stopInternal()
    }

    // MARK: - Real-Time Physical ASMR Event & Friction Triggers

    /// Triggers a spatialized binaural physical acoustic event across any of the 12 `AcousticProfile` models.
    public func triggerEvent(
        _ event: TactileImpulseEvent,
        profile: AcousticProfile,
        hardness: Double,
        wetness: Double
    ) {
        ensureStartedLazily()

        let safeIntensity = Float(Self.clampFinite(event.intensity, min: 0.05, max: 1.0, fallback: 0.65))
        let safePan = Float(Self.clampFinite(event.pan, min: -1.0, max: 1.0, fallback: 0.0))
        let safePitch = Float(Self.clampFinite(event.pitchOffset, min: -0.45, max: 0.45, fallback: 0.0))
        let safeHardness = Float(Self.clampFinite(hardness, min: 0.10, max: 1.0, fallback: 0.55))
        let safeWetness = Float(Self.clampFinite(wetness, min: 0.0, max: 1.0, fallback: 0.20))
        let safeShards = Int32(min(max(event.shardSpawnCount, 0), 32))
        let safeDust = Int32(min(max(event.dustBurstCount, 0), 32))

        let queued = QueuedASMREvent(
            kindIndex: Self.eventKindIndex(event.kind),
            profileIndex: Self.profileIndex(profile),
            intensity: safeIntensity,
            pan: safePan,
            pitchOffset: safePitch,
            hardness: safeHardness,
            wetness: safeWetness,
            shardCount: safeShards,
            dustCount: safeDust
        )
        dspCore.enqueueEvent(queued)
    }

    /// Updates continuous binaural friction for live blade slicing, soap shaving, roller sweeping,
    /// floral-foam compression, or kinetic sand shearing.
    public func updateContinuousFriction(
        active: Bool,
        velocity: Double,
        pan: Double,
        profile: AcousticProfile,
        tool: TactileTool
    ) {
        if active {
            ensureStartedLazily()
        }
        let safeVelocity = Float(Self.clampFinite(abs(velocity), min: 0.0, max: 1.5, fallback: 0.0))
        let safePan = Float(Self.clampFinite(pan, min: -1.0, max: 1.0, fallback: 0.0))
        dspCore.updateContinuousFriction(
            active: active,
            velocity: safeVelocity,
            pan: safePan,
            profileIndex: Self.profileIndex(profile),
            toolIndex: Self.toolIndex(tool)
        )
    }

    /// Convenience helper to smoothly fade continuous friction to rest.
    public func stopContinuousFriction() {
        dspCore.stopContinuousFriction()
    }

    /// Triggers a subtle binaural crystalline chime when unlocking a Pro specimen or milestone.
    public func triggerUnlockChime() {
        ensureStartedLazily()
        dspCore.enqueueUnlockChime()
    }

    // MARK: - Studio Environment & Settings Controls

    /// Crossfades smoothly into one of the 4 subtle ASMR studio room atmospheres.
    public func setStudio(_ studio: StudioEnvironment) {
        lifecycleLock.lock()
        self.studio = studio
        lifecycleLock.unlock()
        dspCore.setStudio(Self.studioIndex(studio))
    }

    /// Applies real-time stereo audio-thread EQ and binaural ITD shaping across all 4 `BinauralEQPreset` modes.
    public func setEQPreset(_ preset: BinauralEQPreset) {
        lifecycleLock.lock()
        self.eqPreset = preset
        lifecycleLock.unlock()
        dspCore.setEQPreset(Self.eqPresetIndex(preset))
    }

    /// Triggers a lively acoustic preview pulse for the given `AcousticProfile` and spatial `pan`
    /// while immediately populating the 24-band spectrogram and binaural L/R ear meters (both live and offline).
    public func triggerDemoSpectrogramPulse(profile: AcousticProfile, pan: Double) {
        ensureStartedLazily()
        let safePan = Float(Self.clampFinite(pan, min: -1.0, max: 1.0, fallback: 0.0))
        let event = QueuedASMREvent(
            kindIndex: Self.eventKindIndex(.majorCrack),
            profileIndex: Self.profileIndex(profile),
            intensity: 0.86,
            pan: safePan,
            pitchOffset: 0.04,
            hardness: 0.72,
            wetness: 0.38,
            shardCount: 5,
            dustCount: 6
        )
        dspCore.triggerDemoSpectrogramPulse(event: event)
    }

    /// Atomically applies a complete `NieNieAudioSettings` configuration snapshot.
    public func applySettings(_ settings: NieNieAudioSettings) {
        let sanitized = Self.sanitizeSettings(settings)

        lifecycleLock.lock()
        let mixChanged = self.settings.mixWithOtherAudio != sanitized.mixWithOtherAudio
        self.settings = sanitized
        if mixChanged && isEngineRunning {
            configureAudioSessionLocked()
        }
        lifecycleLock.unlock()

        dspCore.applySettings(sanitized)
    }

    public func setASMRVolume(_ volume: Double) {
        var updated = currentSettings
        updated.asmrVolume = Self.clampFinite(volume, min: 0.0, max: 1.0, fallback: 0.90)
        applySettings(updated)
    }

    public func setRoomAmbienceVolume(_ volume: Double) {
        var updated = currentSettings
        updated.roomAmbienceVolume = Self.clampFinite(volume, min: 0.0, max: 1.0, fallback: 0.35)
        applySettings(updated)
    }

    public func setBinauralWidth(_ width: Double) {
        var updated = currentSettings
        updated.binauralWidth = Self.clampFinite(width, min: 0.0, max: 1.0, fallback: 0.92)
        applySettings(updated)
    }

    public func setEarProximityBoost(_ boost: Double) {
        var updated = currentSettings
        updated.earProximityBoost = Self.clampFinite(boost, min: 0.0, max: 1.0, fallback: 0.72)
        applySettings(updated)
    }

    public func setMuted(_ muted: Bool) {
        var updated = currentSettings
        updated.muted = muted
        applySettings(updated)
    }

    public func setMixWithOthers(_ mixWithOthers: Bool) {
        var updated = currentSettings
        updated.mixWithOtherAudio = mixWithOthers
        applySettings(updated)
    }

    // MARK: - Live Spectrogram Telemetry & Deterministic Offline Synthesis

    /// Returns the latest thread-safe 24-band (`80 Hz – 14 kHz`) stereo binaural spectrogram snapshot.
    public func currentSpectrumSnapshot() -> ASMRSpectrumSnapshot {
        dspCore.currentSpectrumSnapshot()
    }

    /// Deterministically renders `frameCount` stereo PCM frames (`44.1 kHz`) directly from the DSP kernel
    /// without requiring audio hardware — ideal for headless CI tests verifying stereo ITD/ILD separation,
    /// distinct physical energy across all 12 `AcousticProfile` models, and mute silence.
    public func renderOfflineFrames(_ frameCount: Int) -> (left: [Float], right: [Float]) {
        let count = min(max(frameCount, 0), 262_144)
        guard count > 0 else { return ([], []) }
        return dspCore.renderOfflineStereo(frameCount: count)
    }

    // MARK: - Internal Engine & Audio Session Plumbing

    private func ensureStartedLazily() {
        guard allowHardwareOutput else { return }
        lifecycleLock.lock()
        let needsStart = !isEngineRunning && audioEngine == nil
        lifecycleLock.unlock()
        if needsStart {
            start()
        }
    }

    private func startLocked() {
        guard allowHardwareOutput else {
            isEngineRunning = false
            return
        }
        if isEngineRunning {
            dspCore.setOutputPaused(false)
            return
        }

        configureAudioSessionLocked()

        let engine: AVAudioEngine
        if let existing = audioEngine {
            engine = existing
        } else {
            let newEngine = AVAudioEngine()
            guard let format = AVAudioFormat(
                standardFormatWithSampleRate: Self.defaultSampleRate,
                channels: 2
            ) else {
                isEngineRunning = false
                return
            }

            let core = self.dspCore
            let node = AVAudioSourceNode(format: format) { _, _, frameCount, audioBufferList -> OSStatus in
                core.render(frameCount: Int(frameCount), audioBufferList: audioBufferList)
                return noErr
            }

            newEngine.attach(node)
            newEngine.connect(node, to: newEngine.mainMixerNode, format: format)
            newEngine.mainMixerNode.outputVolume = 1.0

            self.audioEngine = newEngine
            self.sourceNode = node
            engine = newEngine
        }

        // Headless CI Simulator guard: skip hardware start when no active output route exists.
        let outputFormat = engine.outputNode.outputFormat(forBus: 0)
        guard outputFormat.sampleRate > 0.0, outputFormat.channelCount > 0 else {
            isEngineRunning = false
            return
        }

        do {
            engine.prepare()
            try engine.start()
            isEngineRunning = true
            dspCore.setOutputPaused(false)
        } catch {
            isEngineRunning = false
        }
    }

    private func configureAudioSessionLocked() {
        let session = AVAudioSession.sharedInstance()
        do {
            if settings.mixWithOtherAudio {
                try session.setCategory(.ambient, mode: .default, options: [.mixWithOthers])
            } else {
                try session.setCategory(.soloAmbient, mode: .default, options: [])
            }
            try? session.setPreferredSampleRate(Self.defaultSampleRate)
            try? session.setPreferredIOBufferDuration(0.0116)
            try session.setActive(true, options: [])
        } catch {
            // Gracefully ignore session configuration failures in headless CI or restricted states.
        }
    }

    private func stopInternal() {
        dspCore.setOutputPaused(true)
        if let engine = audioEngine {
            engine.stop()
            if let node = sourceNode {
                engine.detach(node)
            }
        }
        sourceNode = nil
        audioEngine = nil
        isEngineRunning = false
    }

    // MARK: - AVAudioSession & Configuration Notifications

    private func registerSessionObservers() {
        let center = NotificationCenter.default
        let session = AVAudioSession.sharedInstance()

        let interruptionToken = center.addObserver(
            forName: AVAudioSession.interruptionNotification,
            object: session,
            queue: nil
        ) { [weak self] notification in
            guard let self else { return }
            let typeRaw = notification.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt
            let optionsRaw = (notification.userInfo?[AVAudioSessionInterruptionOptionKey] as? UInt) ?? 0
            self.handleInterruption(typeRaw: typeRaw, optionsRaw: optionsRaw)
        }

        let routeToken = center.addObserver(
            forName: AVAudioSession.routeChangeNotification,
            object: session,
            queue: nil
        ) { [weak self] notification in
            guard let self else { return }
            let reasonRaw = notification.userInfo?[AVAudioSessionRouteChangeReasonKey] as? UInt
            self.handleRouteChange(reasonRaw: reasonRaw)
        }

        let configToken = center.addObserver(
            forName: .AVAudioEngineConfigurationChange,
            object: nil,
            queue: nil
        ) { [weak self] _ in
            guard let self else { return }
            self.handleConfigurationChange()
        }

        lifecycleLock.lock()
        notificationTokens = [interruptionToken, routeToken, configToken]
        lifecycleLock.unlock()
    }

    private func removeSessionObservers() {
        lifecycleLock.lock()
        let tokens = notificationTokens
        notificationTokens.removeAll()
        lifecycleLock.unlock()

        let center = NotificationCenter.default
        for token in tokens {
            center.removeObserver(token)
        }
    }

    private func handleInterruption(typeRaw: UInt?, optionsRaw: UInt) {
        guard let typeRaw, let type = AVAudioSession.InterruptionType(rawValue: typeRaw) else {
            return
        }
        lifecycleLock.lock()
        defer { lifecycleLock.unlock() }

        switch type {
        case .began:
            shouldResumeAfterInterruption = isEngineRunning
            dspCore.setOutputPaused(true)
            audioEngine?.pause()
            isEngineRunning = false
        case .ended:
            let options = AVAudioSession.InterruptionOptions(rawValue: optionsRaw)
            if shouldResumeAfterInterruption || options.contains(.shouldResume) {
                shouldResumeAfterInterruption = false
                startLocked()
            }
        @unknown default:
            break
        }
    }

    private func handleRouteChange(reasonRaw: UInt?) {
        guard let reasonRaw, let reason = AVAudioSession.RouteChangeReason(rawValue: reasonRaw) else {
            return
        }
        if reason == .oldDeviceUnavailable || reason == .newDeviceAvailable {
            lifecycleLock.lock()
            let wasRunning = isEngineRunning
            lifecycleLock.unlock()
            if wasRunning {
                resumeIfNeeded()
            }
        }
    }

    private func handleConfigurationChange() {
        lifecycleLock.lock()
        let shouldRestart = isEngineRunning
        isEngineRunning = false
        lifecycleLock.unlock()

        if shouldRestart {
            start()
        }
    }

    // MARK: - Pure Index & Sanitization Helpers

    private static func sanitizeSettings(_ input: NieNieAudioSettings) -> NieNieAudioSettings {
        var s = input
        s.asmrVolume = clampFinite(input.asmrVolume, min: 0.0, max: 1.0, fallback: 0.90)
        s.roomAmbienceVolume = clampFinite(input.roomAmbienceVolume, min: 0.0, max: 1.0, fallback: 0.35)
        s.binauralWidth = clampFinite(input.binauralWidth, min: 0.0, max: 1.0, fallback: 0.92)
        s.earProximityBoost = clampFinite(input.earProximityBoost, min: 0.0, max: 1.0, fallback: 0.72)
        return s
    }

    @inline(__always)
    private static func clampFinite(_ value: Double, min lo: Double, max hi: Double, fallback: Double) -> Double {
        guard value.isFinite else { return fallback }
        return Swift.min(Swift.max(value, lo), hi)
    }

    @inline(__always)
    fileprivate static func profileIndex(_ profile: AcousticProfile) -> Int32 {
        switch profile {
        case .crystalIce: return 0
        case .frozenFruit: return 1
        case .sugarGlass: return 2
        case .wetHoneycomb: return 3
        case .powderyChalk: return 4
        case .crispyBakery: return 5
        case .soapCarving: return 6
        case .granularSand: return 7
        case .crispBotanical: return 8
        case .airyFoam: return 9
        case .bubblePop: return 10
        case .ceramicMineral: return 11
        }
    }

    @inline(__always)
    fileprivate static func studioIndex(_ studio: StudioEnvironment) -> Int32 {
        switch studio {
        case .midnightSlate: return 0
        case .kyotoHinoki: return 1
        case .patisserieMarble: return 2
        case .velvetBooth: return 3
        }
    }

    @inline(__always)
    fileprivate static func toolIndex(_ tool: TactileTool) -> Int32 {
        switch tool {
        case .pinchCrush: return 0
        case .hinokiKnife: return 1
        case .carvingBlade: return 2
        case .brassSpoon: return 3
        case .walnutRoller: return 4
        case .burstPop: return 5
        }
    }

    @inline(__always)
    fileprivate static func eventKindIndex(_ kind: TactileImpulseEvent.Kind) -> Int32 {
        switch kind {
        case .stressTick: return 0
        case .microCrack: return 1
        case .majorCrack: return 2
        case .shatter: return 3
        case .sliceComplete: return 4
        case .carveCurl: return 5
        case .brassTap: return 6
        case .rollerCrush: return 7
        case .cellPop: return 8
        }
    }

    @inline(__always)
    fileprivate static func eqPresetIndex(_ preset: BinauralEQPreset) -> Int32 {
        switch preset {
        case .standardMacro: return 0
        case .ultraCloseWhisper: return 1
        case .subZeroCrisp: return 2
        case .deepRelaxBass: return 3
        }
    }
}

// MARK: - Lock-Free Control State & Inline Event Queue (Zero Allocations)

fileprivate struct QueuedASMREvent {
    var kindIndex: Int32 = 0
    var profileIndex: Int32 = 0
    var intensity: Float = 0.65
    var pan: Float = 0.0
    var pitchOffset: Float = 0.0
    var hardness: Float = 0.55
    var wetness: Float = 0.20
    var shardCount: Int32 = 0
    var dustCount: Int32 = 0
}

/// Fixed-capacity 16-slot inline FIFO event queue (pure value type, zero heap allocation).
fileprivate struct PendingEventQueue16 {
    var e0 = QueuedASMREvent()
    var e1 = QueuedASMREvent()
    var e2 = QueuedASMREvent()
    var e3 = QueuedASMREvent()
    var e4 = QueuedASMREvent()
    var e5 = QueuedASMREvent()
    var e6 = QueuedASMREvent()
    var e7 = QueuedASMREvent()
    var e8 = QueuedASMREvent()
    var e9 = QueuedASMREvent()
    var e10 = QueuedASMREvent()
    var e11 = QueuedASMREvent()
    var e12 = QueuedASMREvent()
    var e13 = QueuedASMREvent()
    var e14 = QueuedASMREvent()
    var e15 = QueuedASMREvent()
    var count: Int32 = 0

    @inline(__always)
    mutating func push(_ event: QueuedASMREvent) {
        let slot = count < 16 ? count : 15
        set(slot, event)
        if count < 16 {
            count += 1
        }
    }

    @inline(__always)
    mutating func clear() {
        count = 0
    }

    @inline(__always)
    func get(_ index: Int32) -> QueuedASMREvent {
        switch index {
        case 0: return e0
        case 1: return e1
        case 2: return e2
        case 3: return e3
        case 4: return e4
        case 5: return e5
        case 6: return e6
        case 7: return e7
        case 8: return e8
        case 9: return e9
        case 10: return e10
        case 11: return e11
        case 12: return e12
        case 13: return e13
        case 14: return e14
        default: return e15
        }
    }

    @inline(__always)
    private mutating func set(_ index: Int32, _ value: QueuedASMREvent) {
        switch index {
        case 0: e0 = value
        case 1: e1 = value
        case 2: e2 = value
        case 3: e3 = value
        case 4: e4 = value
        case 5: e5 = value
        case 6: e6 = value
        case 7: e7 = value
        case 8: e8 = value
        case 9: e9 = value
        case 10: e10 = value
        case 11: e11 = value
        case 12: e12 = value
        case 13: e13 = value
        case 14: e14 = value
        default: e15 = value
        }
    }
}

fileprivate struct NieNieDSPSharedState {
    var asmrVolume: Float
    var roomAmbienceVolume: Float
    var binauralWidth: Float
    var earProximityBoost: Float
    var muted: Bool
    var paused: Bool
    var targetStudioIndex: Int32
    var eqPresetIndex: Int32 = 0

    // Continuous friction state
    var frictionActive: Bool = false
    var frictionVelocity: Float = 0.0
    var frictionPan: Float = 0.0
    var frictionProfileIndex: Int32 = 0
    var frictionToolIndex: Int32 = 0

    // Pending discrete events
    var pendingEvents = PendingEventQueue16()
    var unlockChimePending: Int32 = 0
}

/// Pure inline 24-band spectrum telemetry packet swapped via `os_unfair_lock_trylock` (zero heap allocation).
fileprivate struct SpectrumMetricsPacket {
    var b0: Float = 0; var b1: Float = 0; var b2: Float = 0; var b3: Float = 0
    var b4: Float = 0; var b5: Float = 0; var b6: Float = 0; var b7: Float = 0
    var b8: Float = 0; var b9: Float = 0; var b10: Float = 0; var b11: Float = 0
    var b12: Float = 0; var b13: Float = 0; var b14: Float = 0; var b15: Float = 0
    var b16: Float = 0; var b17: Float = 0; var b18: Float = 0; var b19: Float = 0
    var b20: Float = 0; var b21: Float = 0; var b22: Float = 0; var b23: Float = 0

    var leftLevel: Float = 0.0
    var rightLevel: Float = 0.0
    var peakFrequencyHz: Float = 0.0
    var activePan: Float = 0.0

    func toArray() -> [Double] {
        [
            Double(b0), Double(b1), Double(b2), Double(b3),
            Double(b4), Double(b5), Double(b6), Double(b7),
            Double(b8), Double(b9), Double(b10), Double(b11),
            Double(b12), Double(b13), Double(b14), Double(b15),
            Double(b16), Double(b17), Double(b18), Double(b19),
            Double(b20), Double(b21), Double(b22), Double(b23)
        ]
    }
}

// MARK: - Lock-Free / Try-Lock Real-Time Binaural DSP Core

fileprivate final class NieNieDSPCore: @unchecked Sendable {

    private let stateLock: UnsafeMutablePointer<os_unfair_lock_s>
    private let renderLock: UnsafeMutablePointer<os_unfair_lock_s>
    private let metricsLock: UnsafeMutablePointer<os_unfair_lock_s>

    private var sharedState: NieNieDSPSharedState
    private var metricsPacket: SpectrumMetricsPacket = SpectrumMetricsPacket()
    private var kernel: BinauralDSPKernel

    init(sampleRate: Float, studio: StudioEnvironment, settings: NieNieAudioSettings) {
        self.stateLock = UnsafeMutablePointer<os_unfair_lock_s>.allocate(capacity: 1)
        self.stateLock.initialize(to: os_unfair_lock_s())
        self.renderLock = UnsafeMutablePointer<os_unfair_lock_s>.allocate(capacity: 1)
        self.renderLock.initialize(to: os_unfair_lock_s())
        self.metricsLock = UnsafeMutablePointer<os_unfair_lock_s>.allocate(capacity: 1)
        self.metricsLock.initialize(to: os_unfair_lock_s())

        let studioIdx = BinauralASMREngine.studioIndex(studio)
        let asmrVol = Float(settings.asmrVolume)
        let roomVol = Float(settings.roomAmbienceVolume)
        let width = Float(settings.binauralWidth)
        let prox = Float(settings.earProximityBoost)

        self.sharedState = NieNieDSPSharedState(
            asmrVolume: asmrVol,
            roomAmbienceVolume: roomVol,
            binauralWidth: width,
            earProximityBoost: prox,
            muted: settings.muted,
            paused: false,
            targetStudioIndex: studioIdx,
            eqPresetIndex: 0
        )
        self.kernel = BinauralDSPKernel(
            sampleRate: sampleRate,
            initialStudioIndex: studioIdx,
            asmrVolume: asmrVol,
            roomAmbienceVolume: roomVol,
            binauralWidth: width,
            earProximityBoost: prox,
            muted: settings.muted,
            eqPresetIndex: 0
        )
    }

    deinit {
        metricsLock.deinitialize(count: 1)
        metricsLock.deallocate()
        renderLock.deinitialize(count: 1)
        renderLock.deallocate()
        stateLock.deinitialize(count: 1)
        stateLock.deallocate()
    }

    // MARK: - Control Thread Writers (~50 ns Lock)

    func enqueueEvent(_ event: QueuedASMREvent) {
        os_unfair_lock_lock(stateLock)
        sharedState.pendingEvents.push(event)
        os_unfair_lock_unlock(stateLock)
    }

    func enqueueUnlockChime() {
        os_unfair_lock_lock(stateLock)
        sharedState.unlockChimePending = min(sharedState.unlockChimePending + 1, 2)
        os_unfair_lock_unlock(stateLock)
    }

    func updateContinuousFriction(
        active: Bool,
        velocity: Float,
        pan: Float,
        profileIndex: Int32,
        toolIndex: Int32
    ) {
        os_unfair_lock_lock(stateLock)
        sharedState.frictionActive = active
        let nextVelocity: Float = active ? velocity : 0.0
        sharedState.frictionVelocity = nextVelocity
        sharedState.frictionPan = pan
        sharedState.frictionProfileIndex = profileIndex
        sharedState.frictionToolIndex = toolIndex
        os_unfair_lock_unlock(stateLock)
    }

    func stopContinuousFriction() {
        os_unfair_lock_lock(stateLock)
        sharedState.frictionActive = false
        sharedState.frictionVelocity = 0.0
        os_unfair_lock_unlock(stateLock)
    }

    func setStudio(_ studioIndex: Int32) {
        os_unfair_lock_lock(stateLock)
        sharedState.targetStudioIndex = studioIndex
        os_unfair_lock_unlock(stateLock)
    }

    func setEQPreset(_ eqPresetIndex: Int32) {
        os_unfair_lock_lock(stateLock)
        sharedState.eqPresetIndex = eqPresetIndex
        os_unfair_lock_unlock(stateLock)
    }

    func triggerDemoSpectrogramPulse(event: QueuedASMREvent) {
        os_unfair_lock_lock(stateLock)
        sharedState.pendingEvents.push(event)
        var previewSnapshot = sharedState
        os_unfair_lock_unlock(stateLock)

        // Immediately synthesize an authentic 29 ms preview snapshot on a stack-local DSP kernel
        // so Settings spectrogram & L/R meters animate cleanly without blocking the audio render thread.
        previewSnapshot.pendingEvents.clear()
        previewSnapshot.pendingEvents.push(event)
        previewSnapshot.unlockChimePending = 0
        previewSnapshot.paused = false

        var previewKernel = BinauralDSPKernel(
            sampleRate: Float(BinauralASMREngine.defaultSampleRate),
            initialStudioIndex: previewSnapshot.targetStudioIndex,
            asmrVolume: previewSnapshot.asmrVolume,
            roomAmbienceVolume: previewSnapshot.roomAmbienceVolume,
            binauralWidth: previewSnapshot.binauralWidth,
            earProximityBoost: previewSnapshot.earProximityBoost,
            muted: previewSnapshot.muted,
            eqPresetIndex: previewSnapshot.eqPresetIndex
        )
        previewKernel.applyControlSnapshot(previewSnapshot, snapMuteImmediately: true)

        let previewFrameCount = 1_280
        for _ in 0..<previewFrameCount {
            _ = previewKernel.nextStereoSample()
        }

        let packet = previewKernel.makeMetricsPacket()
        os_unfair_lock_lock(metricsLock)
        metricsPacket = packet
        os_unfair_lock_unlock(metricsLock)
    }

    func applySettings(_ settings: NieNieAudioSettings) {
        os_unfair_lock_lock(stateLock)
        sharedState.asmrVolume = Float(settings.asmrVolume)
        sharedState.roomAmbienceVolume = Float(settings.roomAmbienceVolume)
        sharedState.binauralWidth = Float(settings.binauralWidth)
        sharedState.earProximityBoost = Float(settings.earProximityBoost)
        sharedState.muted = settings.muted
        os_unfair_lock_unlock(stateLock)
    }

    func setOutputPaused(_ paused: Bool) {
        os_unfair_lock_lock(stateLock)
        sharedState.paused = paused
        os_unfair_lock_unlock(stateLock)
    }

    func currentSpectrumSnapshot() -> ASMRSpectrumSnapshot {
        os_unfair_lock_lock(metricsLock)
        let packet = metricsPacket
        os_unfair_lock_unlock(metricsLock)

        os_unfair_lock_lock(stateLock)
        let muted = sharedState.muted
        os_unfair_lock_unlock(stateLock)

        if muted {
            return ASMRSpectrumSnapshot(
                bands: Array(repeating: 0.0, count: ASMRSpectrumSnapshot.bandCount),
                leftLevel: 0.0,
                rightLevel: 0.0,
                peakFrequencyHz: 0.0,
                activePan: Double(packet.activePan),
                isMuted: true
            )
        }

        return ASMRSpectrumSnapshot(
            bands: packet.toArray(),
            leftLevel: Double(packet.leftLevel),
            rightLevel: Double(packet.rightLevel),
            peakFrequencyHz: Double(packet.peakFrequencyHz),
            activePan: Double(packet.activePan),
            isMuted: false
        )
    }

    // MARK: - Real-Time Audio Render Callback (Zero Allocations, Never Blocks)

    func render(frameCount: Int, audioBufferList: UnsafeMutablePointer<AudioBufferList>) {
        guard frameCount > 0 else { return }

        let abl = UnsafeMutableAudioBufferListPointer(audioBufferList)
        guard !abl.isEmpty else { return }

        guard os_unfair_lock_trylock(renderLock) else {
            for idx in 0..<abl.count {
                if let raw = abl[idx].mData {
                    memset(raw, 0, Int(abl[idx].mDataByteSize))
                }
            }
            return
        }
        defer { os_unfair_lock_unlock(renderLock) }

        ingestControlSnapshotNonBlocking()

        if abl.count >= 2 {
            guard let leftRaw = abl[0].mData, let rightRaw = abl[1].mData else { return }
            let leftBuf = leftRaw.assumingMemoryBound(to: Float.self)
            let rightBuf = rightRaw.assumingMemoryBound(to: Float.self)
            let capL = Int(abl[0].mDataByteSize) / MemoryLayout<Float>.size
            let capR = Int(abl[1].mDataByteSize) / MemoryLayout<Float>.size
            let safeCount = min(frameCount, min(capL, capR))

            for i in 0..<safeCount {
                let (l, r) = kernel.nextStereoSample()
                leftBuf[i] = l
                rightBuf[i] = r
            }
        } else if let raw = abl[0].mData {
            let channels = Int(abl[0].mNumberChannels)
            let floatBuf = raw.assumingMemoryBound(to: Float.self)
            let maxFloats = Int(abl[0].mDataByteSize) / MemoryLayout<Float>.size

            if channels >= 2 {
                let safeCount = min(frameCount, maxFloats / channels)
                for i in 0..<safeCount {
                    let (l, r) = kernel.nextStereoSample()
                    let base = i * channels
                    floatBuf[base] = l
                    floatBuf[base + 1] = r
                }
            } else {
                let safeCount = min(frameCount, maxFloats)
                for i in 0..<safeCount {
                    let (l, r) = kernel.nextStereoSample()
                    floatBuf[i] = 0.5 * (l + r)
                }
            }
        }

        publishMetricsNonBlocking()
    }

    // MARK: - Deterministic Stereo Offline Synthesis (CI & Unit Tests)

    func renderOfflineStereo(frameCount: Int) -> (left: [Float], right: [Float]) {
        os_unfair_lock_lock(renderLock)
        defer { os_unfair_lock_unlock(renderLock) }

        os_unfair_lock_lock(stateLock)
        let snapshot = consumePendingEventsLocked()
        os_unfair_lock_unlock(stateLock)

        kernel.applyControlSnapshot(snapshot, snapMuteImmediately: true)

        var leftOut = [Float](repeating: 0.0, count: frameCount)
        var rightOut = [Float](repeating: 0.0, count: frameCount)

        for i in 0..<frameCount {
            let (l, r) = kernel.nextStereoSample()
            leftOut[i] = l
            rightOut[i] = r
        }

        publishMetricsBlocking()
        return (leftOut, rightOut)
    }

    @inline(__always)
    private func ingestControlSnapshotNonBlocking() {
        if os_unfair_lock_trylock(stateLock) {
            let snapshot = consumePendingEventsLocked()
            os_unfair_lock_unlock(stateLock)
            kernel.applyControlSnapshot(snapshot, snapMuteImmediately: false)
        }
    }

    @inline(__always)
    private func consumePendingEventsLocked() -> NieNieDSPSharedState {
        let snap = sharedState
        sharedState.pendingEvents.clear()
        sharedState.unlockChimePending = 0
        return snap
    }

    @inline(__always)
    private func publishMetricsNonBlocking() {
        let packet = kernel.makeMetricsPacket()
        if os_unfair_lock_trylock(metricsLock) {
            metricsPacket = packet
            os_unfair_lock_unlock(metricsLock)
        }
    }

    @inline(__always)
    private func publishMetricsBlocking() {
        let packet = kernel.makeMetricsPacket()
        os_unfair_lock_lock(metricsLock)
        metricsPacket = packet
        os_unfair_lock_unlock(metricsLock)
    }
}

// MARK: - Zero-Allocation Binaural ASMR Procedural DSP Kernel

/// Pure value-type binaural DSP synthesizer running entirely on stack/inline memory.
fileprivate struct BinauralDSPKernel {
    let sampleRate: Float
    let twoPiOverSR: Float

    // Smoothed master & spatial mixer controls
    var targetASMRGain: Float
    var currentASMRGain: Float
    var targetRoomGain: Float
    var currentRoomGain: Float
    var targetMasterGain: Float
    var currentMasterGain: Float
    var targetBinauralWidth: Float
    var smoothBinauralWidth: Float
    var targetEarProximity: Float
    var smoothEarProximity: Float

    // Smooth studio crossfade weights (0: midnightSlate, 1: kyotoHinoki, 2: patisserieMarble, 3: velvetBooth)
    var targetStudioIndex: Int32
    var studioGain0: Float = 0.0
    var studioGain1: Float = 0.0
    var studioGain2: Float = 0.0
    var studioGain3: Float = 0.0

    // Real-time stereo EQ preset shaping (0: standardMacro, 1: ultraCloseWhisper, 2: subZeroCrisp, 3: deepRelaxBass)
    var targetEQPresetIndex: Int32 = 0
    var smoothEQItdScale: Float = 1.0
    var smoothEQTransientSharpness: Float = 1.0
    var smoothEQLowGainDB: Float = 0.0
    var smoothEQPresenceDeltaDB: Float = 0.0
    var smoothEQAirDeltaDB: Float = 0.0
    var smoothEQCrispPeakDB: Float = 0.0
    var smoothEQSleepRolloffMix: Float = 0.0

    // Continuous friction state
    var targetFrictionLevel: Float = 0.0
    var smoothFrictionLevel: Float = 0.0
    var targetFrictionPan: Float = 0.0
    var smoothFrictionPan: Float = 0.0
    var frictionProfileIndex: Int32 = 0
    var frictionToolIndex: Int32 = 0
    var frictionModPhase: Float = 0.0

    // Spatial telemetry focus pan
    var activePan: Float = 0.0
    var targetActivePan: Float = 0.0

    // Stochastic micro-pore / sparkle / dust cloud decay state
    var cloudEnergy: Float = 0.0
    var cloudProfileIndex: Int32 = 9
    var cloudPan: Float = 0.0
    var cloudWetness: Float = 0.0
    var cloudHardness: Float = 0.5

    // PRNG & Dual Decorrelated Pink Noise Generators
    var rng: Xorshift32 = Xorshift32(seed: 0x4E69_654E)
    var pinkL: PinkNoise3 = PinkNoise3()
    var pinkR: PinkNoise3 = PinkNoise3()

    // Inline Fixed-Capacity Voice Banks (Zero Heap Allocations)
    var modalBank = ModalVoiceBank12()
    var burstBank = FractureBurstBank12()
    var popBank = MembranePopBank10()

    // True Binaural Sub-Millisecond ITD Scatter-Add Stereo Ring Buffer (up to 30 samples via Close Whisper)
    var itdRing = BinauralITDScatterRing64()

    // Continuous Friction Filters & Inline Comb Delay Line (Soap Carving Whisper)
    var frictionPrimaryBP = BiquadFilter()
    var frictionSecondaryBP = BiquadFilter()
    var bladeEdgeHP = BiquadFilter()
    var soapComb = InlineCombDelay64()

    // Ear-Proximity High-Shelf Presence Boost (3.5 kHz - 11 kHz) & Stereo EQ Preset Filters per Ear
    var earShelfL = BiquadFilter()
    var earShelfR = BiquadFilter()
    var earAirPeakL = BiquadFilter()
    var earAirPeakR = BiquadFilter()
    var eqLowBodyL = BiquadFilter()
    var eqLowBodyR = BiquadFilter()
    var eqCrispPeakL = BiquadFilter()
    var eqCrispPeakR = BiquadFilter()
    var eqSleepLPL = BiquadFilter()
    var eqSleepLPR = BiquadFilter()

    // 4 Studio Room Atmosphere Filters
    var slateRoomLPL = BiquadFilter()
    var slateRoomLPR = BiquadFilter()
    var kyotoRainBPL = BiquadFilter()
    var kyotoRainBPR = BiquadFilter()
    var marbleAirBPL = BiquadFilter()
    var marbleAirBPR = BiquadFilter()
    var velvetBoothLPL = BiquadFilter()
    var velvetBoothLPR = BiquadFilter()

    var roomLFOSlow: Float = 0.0
    var roomLFOAir: Float = 1.9

    // Real-Time 24-Band Spectrogram Analyzer (80 Hz - 14 kHz, Zero Heap Allocations)
    var spectrumBank: SpectrumBank24

    // Stereo Post-Gain RMS Envelope Followers
    var leftEnvSq: Float = 0.0
    var rightEnvSq: Float = 0.0

    // Output DC Blockers
    var dcBlockL = DCBlocker()
    var dcBlockR = DCBlocker()

    var sampleCounter: UInt32 = 0

    init(
        sampleRate: Float,
        initialStudioIndex: Int32,
        asmrVolume: Float,
        roomAmbienceVolume: Float,
        binauralWidth: Float,
        earProximityBoost: Float,
        muted: Bool,
        eqPresetIndex: Int32 = 0
    ) {
        let safeSR = max(sampleRate, 8_000.0)
        self.sampleRate = safeSR
        self.twoPiOverSR = (2.0 * Float.pi) / safeSR

        self.targetASMRGain = asmrVolume
        self.currentASMRGain = asmrVolume
        self.targetRoomGain = roomAmbienceVolume
        self.currentRoomGain = roomAmbienceVolume
        let master: Float = muted ? 0.0 : 1.0
        self.targetMasterGain = master
        self.currentMasterGain = master
        self.targetBinauralWidth = binauralWidth
        self.smoothBinauralWidth = binauralWidth
        self.targetEarProximity = earProximityBoost
        self.smoothEarProximity = earProximityBoost

        self.targetStudioIndex = initialStudioIndex
        let initS0: Float = initialStudioIndex == 0 ? 1.0 : 0.0
        let initS1: Float = initialStudioIndex == 1 ? 1.0 : 0.0
        let initS2: Float = initialStudioIndex == 2 ? 1.0 : 0.0
        let initS3: Float = initialStudioIndex == 3 ? 1.0 : 0.0
        self.studioGain0 = initS0
        self.studioGain1 = initS1
        self.studioGain2 = initS2
        self.studioGain3 = initS3

        self.targetEQPresetIndex = eqPresetIndex
        let initialEQ = Self.eqTargets(for: eqPresetIndex)
        self.smoothEQItdScale = initialEQ.itdScale
        self.smoothEQTransientSharpness = initialEQ.transientSharpness
        self.smoothEQLowGainDB = initialEQ.lowGainDB
        self.smoothEQPresenceDeltaDB = initialEQ.presenceDeltaDB
        self.smoothEQAirDeltaDB = initialEQ.airDeltaDB
        self.smoothEQCrispPeakDB = initialEQ.crispPeakDB
        self.smoothEQSleepRolloffMix = initialEQ.sleepRolloffMix

        self.spectrumBank = SpectrumBank24(sampleRate: safeSR)

        // Configure continuous friction & ear-proximity presence filters
        frictionPrimaryBP.configureBandpass(frequency: 3_600.0, q: 1.4, sampleRate: safeSR)
        frictionSecondaryBP.configureBandpass(frequency: 6_200.0, q: 1.8, sampleRate: safeSR)
        bladeEdgeHP.configureHighpass(frequency: 4_800.0, q: 0.85, sampleRate: safeSR)
        eqSleepLPL.configureLowpass(frequency: 8_200.0, q: 0.707, sampleRate: safeSR)
        eqSleepLPR.configureLowpass(frequency: 8_200.0, q: 0.707, sampleRate: safeSR)

        // Studio room tone filters
        slateRoomLPL.configureLowpass(frequency: 340.0, q: 0.72, sampleRate: safeSR)
        slateRoomLPR.configureLowpass(frequency: 365.0, q: 0.72, sampleRate: safeSR)
        kyotoRainBPL.configureBandpass(frequency: 1_380.0, q: 0.75, sampleRate: safeSR)
        kyotoRainBPR.configureBandpass(frequency: 1_470.0, q: 0.75, sampleRate: safeSR)
        marbleAirBPL.configureBandpass(frequency: 820.0, q: 0.80, sampleRate: safeSR)
        marbleAirBPR.configureBandpass(frequency: 890.0, q: 0.80, sampleRate: safeSR)
        velvetBoothLPL.configureLowpass(frequency: 230.0, q: 0.68, sampleRate: safeSR)
        velvetBoothLPR.configureLowpass(frequency: 248.0, q: 0.68, sampleRate: safeSR)

        updatePresenceFilters()
    }

    private struct EQTargetProfile {
        let itdScale: Float
        let transientSharpness: Float
        let lowGainDB: Float
        let presenceDeltaDB: Float
        let airDeltaDB: Float
        let crispPeakDB: Float
        let sleepRolloffMix: Float
    }

    @inline(__always)
    private static func eqTargets(for presetIndex: Int32) -> EQTargetProfile {
        switch presetIndex {
        case 1:
            // Close Whisper: boosts 4-12 kHz ear-proximity air & widens ITD slightly
            return EQTargetProfile(
                itdScale: 1.22,
                transientSharpness: 1.08,
                lowGainDB: -0.8,
                presenceDeltaDB: 4.2,
                airDeltaDB: 4.6,
                crispPeakDB: 1.2,
                sleepRolloffMix: 0.0
            )
        case 2:
            // Sub-Zero Crisp: sharpens crystal transients & high-Q resonances
            return EQTargetProfile(
                itdScale: 1.06,
                transientSharpness: 1.28,
                lowGainDB: -1.4,
                presenceDeltaDB: 3.2,
                airDeltaDB: 3.6,
                crispPeakDB: 4.4,
                sleepRolloffMix: 0.0
            )
        case 3:
            // Deep Velvet: warms 120-450 Hz bass thud & rolls off harsh highs above 9 kHz for sleep
            return EQTargetProfile(
                itdScale: 0.88,
                transientSharpness: 0.82,
                lowGainDB: 5.5,
                presenceDeltaDB: -3.2,
                airDeltaDB: -6.5,
                crispPeakDB: -1.5,
                sleepRolloffMix: 1.0
            )
        default:
            // Macro Studio: neutral reference studio tuning
            return EQTargetProfile(
                itdScale: 1.0,
                transientSharpness: 1.0,
                lowGainDB: 0.0,
                presenceDeltaDB: 0.0,
                airDeltaDB: 0.0,
                crispPeakDB: 0.0,
                sleepRolloffMix: 0.0
            )
        }
    }

    mutating func applyControlSnapshot(_ snap: NieNieDSPSharedState, snapMuteImmediately: Bool) {
        targetASMRGain = snap.asmrVolume
        targetRoomGain = snap.roomAmbienceVolume
        targetBinauralWidth = snap.binauralWidth
        targetEarProximity = snap.earProximityBoost
        let masterTarget: Float = (snap.muted || snap.paused) ? 0.0 : 1.0
        targetMasterGain = masterTarget
        targetStudioIndex = snap.targetStudioIndex
        targetEQPresetIndex = snap.eqPresetIndex

        if snapMuteImmediately && (snap.muted || snap.paused) {
            currentMasterGain = 0.0
            leftEnvSq = 0.0
            rightEnvSq = 0.0
            spectrumBank.reset()
            itdRing.clear()
        } else if snapMuteImmediately && !snap.muted && !snap.paused {
            currentASMRGain = snap.asmrVolume
            currentRoomGain = snap.roomAmbienceVolume
            smoothBinauralWidth = snap.binauralWidth
            smoothEarProximity = snap.earProximityBoost
            currentMasterGain = 1.0
            let eq = Self.eqTargets(for: snap.eqPresetIndex)
            smoothEQItdScale = eq.itdScale
            smoothEQTransientSharpness = eq.transientSharpness
            smoothEQLowGainDB = eq.lowGainDB
            smoothEQPresenceDeltaDB = eq.presenceDeltaDB
            smoothEQAirDeltaDB = eq.airDeltaDB
            smoothEQCrispPeakDB = eq.crispPeakDB
            smoothEQSleepRolloffMix = eq.sleepRolloffMix
            updatePresenceFilters()
        }

        let frictionTarget: Float = snap.frictionActive ? min(max(snap.frictionVelocity, 0.0), 1.4) : 0.0
        targetFrictionLevel = frictionTarget
        targetFrictionPan = snap.frictionPan
        frictionProfileIndex = snap.frictionProfileIndex
        frictionToolIndex = snap.frictionToolIndex
        if snap.frictionActive {
            targetActivePan = snap.frictionPan
        }

        let count = snap.pendingEvents.count
        if count > 0 {
            for idx in 0..<count {
                let evt = snap.pendingEvents.get(idx)
                dispatchPhysicalEvent(evt)
            }
        }

        if snap.unlockChimePending > 0 {
            spawnUnlockChime()
        }
    }

    // MARK: - 12 Physical Material Acoustic Profile Dispatch

    private mutating func dispatchPhysicalEvent(_ evt: QueuedASMREvent) {
        let basePan = min(max(evt.pan, -1.0), 1.0)
        targetActivePan = basePan
        let intensity = min(max(evt.intensity, 0.08), 1.0)
        let pitchScale = min(max(1.0 + evt.pitchOffset, 0.62), 1.48)
        let hardness = min(max(evt.hardness, 0.10), 1.0)
        let wetness = min(max(evt.wetness, 0.0), 1.0)

        // Event-kind multipliers & cascade counts
        let kind = evt.kindIndex
        // 0: stressTick, 1: microCrack, 2: majorCrack, 3: shatter, 4: sliceComplete,
        // 5: carveCurl, 6: brassTap, 7: rollerCrush, 8: cellPop
        let isShatter = (kind == 3)
        let isMajor = (kind == 2 || kind == 3 || kind == 7)
        let isStress = (kind == 0)
        let isBrassTap = (kind == 6)
        let isSlice = (kind == 4)
        let isCarve = (kind == 5)
        let isRoller = (kind == 7)
        let isCellPop = (kind == 8)

        let baseAmpScale: Float
        switch kind {
        case 0: baseAmpScale = 0.52 * intensity
        case 1: baseAmpScale = 0.74 * intensity
        case 2: baseAmpScale = 0.94 * intensity
        case 3: baseAmpScale = 1.15 * intensity
        case 4: baseAmpScale = 0.88 * intensity
        case 5: baseAmpScale = 0.76 * intensity
        case 6: baseAmpScale = 0.90 * intensity
        case 7: baseAmpScale = 0.98 * intensity
        default: baseAmpScale = 0.95 * intensity
        }
        let ampScale: Float = baseAmpScale * min(max(smoothEQTransientSharpness, 0.75), 1.32)

        // Optional tool-colored transient overlay (Brass Spoon clink or Hinoki Board thock)
        if isBrassTap {
            modalBank.spawn(
                ModalVoice.make(
                    f1: 3_420.0 * pitchScale, a1: 0.24 * ampScale, d1: decayPerSample(seconds: 0.042),
                    f2: 6_180.0 * pitchScale, a2: 0.16 * ampScale, d2: decayPerSample(seconds: 0.022),
                    f3: 9_450.0 * pitchScale, a3: 0.09 * ampScale, d3: decayPerSample(seconds: 0.011),
                    f4: 1_480.0 * pitchScale, a4: 0.12 * ampScale, d4: decayPerSample(seconds: 0.032),
                    noiseAmp: 0.18 * ampScale, noiseDecay: decayPerSample(seconds: 0.0024),
                    pan: basePan, delaySamples: 0, twoPiOverSR: twoPiOverSR
                )
            )
        }

        switch evt.profileIndex {
        case 0:
            // 1. .crystalIce — High-Q modal crystal resonances (2.1k, 3.8k, 6.4k, 8.9kHz) + sub-zero ticks + shatter chime cascade
            spawnCrystalIce(
                pan: basePan, amp: ampScale, pitch: pitchScale, hardness: hardness,
                isStress: isStress, isMajor: isMajor, isShatter: isShatter, shardCount: Int(evt.shardCount)
            )

        case 1:
            // 2. .frozenFruit — Dual-stage: crisp 5-11kHz frost-shell snap + (+12ms) juicy 800Hz-3.2kHz hydraulic crunch!
            spawnFrozenFruit(
                pan: basePan, amp: ampScale, pitch: pitchScale, hardness: hardness, wetness: wetness,
                isStress: isStress, isShatter: isShatter, isSlice: isSlice
            )

        case 2:
            // 3. .sugarGlass — Ultra-brittle glassy impulse train (3.4k-12.5kHz) + crystalline sparkle micro-shards
            spawnSugarGlass(
                pan: basePan, amp: ampScale, pitch: pitchScale, hardness: hardness,
                isStress: isStress, isMajor: isMajor, isShatter: isShatter, shardCount: Int(evt.shardCount)
            )

        case 3:
            // 4. .wetHoneycomb — Soft beeswax wall fracture (1.4k-3.8kHz) + viscous swept honey squelch (420Hz -> 1.1kHz)
            spawnWetHoneycomb(
                pan: basePan, amp: ampScale, pitch: pitchScale, wetness: wetness,
                isShatter: isShatter, isCellPop: isCellPop
            )

        case 4:
            // 5. .powderyChalk — Punchy dry bass block fracture (160-340Hz) + velvety sifting dry dust cloud (2.2k-7.5kHz)
            spawnPowderyChalk(
                pan: basePan, amp: ampScale, pitch: pitchScale, hardness: hardness,
                isMajor: isMajor, isShatter: isShatter, dustCount: Int(evt.dustCount)
            )

        case 5:
            // 6. .crispyBakery — Multi-layered dry blistered crust crackle bursts (900Hz-6.2kHz) + hollow crust resonance
            spawnCrispyBakery(
                pan: basePan, amp: ampScale, pitch: pitchScale,
                isMajor: isMajor, isShatter: isShatter, isSlice: isSlice
            )

        case 6:
            // 7. .soapCarving — Crisp shear-blade scrape + rhythmic fluttering curl whisper (2.8k-9.5kHz comb-filtered)
            spawnSoapCarving(
                pan: basePan, amp: ampScale, pitch: pitchScale,
                isCarve: isCarve, isSlice: isSlice, isShatter: isShatter
            )

        case 7:
            // 8. .granularSand — Silky rushing granular ribbon cascade (1.6k-6.8kHz smooth modulated micro-grains)
            spawnGranularSand(
                pan: basePan, amp: ampScale, pitch: pitchScale,
                isSlice: isSlice, isShatter: isShatter, isRoller: isRoller
            )

        case 8:
            // 9. .crispBotanical — Clean juicy fibrous snap (1.1k-4.6kHz) + warm Hinoki cutting-board knock (280Hz)
            spawnCrispBotanical(
                pan: basePan, amp: ampScale, pitch: pitchScale, wetness: wetness,
                isSlice: isSlice, isShatter: isShatter, isRoller: isRoller
            )

        case 9:
            // 10. .airyFoam — Dense stochastic Poisson micro-pore collapse cloud (650Hz-8.4kHz, 40+ micro-pops/sec!)
            spawnAiryFoam(
                pan: basePan, amp: ampScale, pitch: pitchScale,
                isMajor: isMajor, isShatter: isShatter, isRoller: isRoller
            )

        case 10:
            // 11. .bubblePop — Pitch-swept damped membrane pop (180Hz -> 950Hz in 6ms) + snappy polymer rim click
            spawnBubblePop(
                pan: basePan, amp: ampScale, pitch: pitchScale,
                isShatter: isShatter, isRoller: isRoller, isCellPop: isCellPop
            )

        default:
            // 12. .ceramicMineral — Sharp vitreous bell chime (2.6k, 4.9k, 7.8kHz) + clean mineral cleavage crack
            spawnCeramicMineral(
                pan: basePan, amp: ampScale, pitch: pitchScale, hardness: hardness,
                isStress: isStress, isMajor: isMajor, isShatter: isShatter
            )
        }
    }

    // MARK: - Profile 1: Crystal Ice

    private mutating func spawnCrystalIce(
        pan: Float, amp: Float, pitch: Float, hardness: Float,
        isStress: Bool, isMajor: Bool, isShatter: Bool, shardCount: Int
    ) {
        let p = pitch * (0.92 + hardness * 0.16)
        if isStress {
            // Razor-sharp sub-zero internal ice stress tick
            modalBank.spawn(
                ModalVoice.make(
                    f1: 2_140.0 * p, a1: 0.22 * amp, d1: decayPerSample(seconds: 0.018),
                    f2: 3_840.0 * p, a2: 0.30 * amp, d2: decayPerSample(seconds: 0.014),
                    f3: 6_420.0 * p, a3: 0.34 * amp, d3: decayPerSample(seconds: 0.009),
                    f4: 8_910.0 * p, a4: 0.26 * amp, d4: decayPerSample(seconds: 0.006),
                    noiseAmp: 0.26 * amp, noiseDecay: decayPerSample(seconds: 0.0022),
                    pan: pan, delaySamples: 0, twoPiOverSR: twoPiOverSR
                )
            )
            return
        }

        // Primary crystalline cleavage chime + glassy high-pass fracture crack
        modalBank.spawn(
            ModalVoice.make(
                f1: 2_100.0 * p, a1: 0.34 * amp, d1: decayPerSample(seconds: isMajor ? 0.145 : 0.068),
                f2: 3_800.0 * p, a2: 0.36 * amp, d2: decayPerSample(seconds: isMajor ? 0.115 : 0.048),
                f3: 6_400.0 * p, a3: 0.32 * amp, d3: decayPerSample(seconds: isMajor ? 0.082 : 0.032),
                f4: 8_900.0 * p, a4: 0.22 * amp, d4: decayPerSample(seconds: isMajor ? 0.054 : 0.018),
                noiseAmp: 0.34 * amp, noiseDecay: decayPerSample(seconds: 0.0038),
                pan: pan, delaySamples: 0, twoPiOverSR: twoPiOverSR
            )
        )
        burstBank.spawn(
            FractureBurstVoice.make(
                startFreq: 5_200.0 * p, endFreq: 8_600.0 * p, q: 2.2,
                amplitude: 0.68 * amp, decayPerSample: decayPerSample(seconds: 0.022),
                brittleness: 0.92, pan: pan, delaySamples: 0, sampleRate: sampleRate
            )
        )

        if isShatter {
            let chimes = min(max(shardCount, 4), 7)
            for idx in 0..<chimes {
                let jitter = 0.84 + rng.nextUnit() * 0.42
                let shardPan = min(max(pan + rng.nextSigned() * 0.62, -1.0), 1.0)
                let delay = Int((0.014 + Float(idx) * 0.022 + rng.nextUnit() * 0.016) * sampleRate)
                let shardAmp = amp * (0.58 - Float(idx) * 0.05)
                modalBank.spawn(
                    ModalVoice.make(
                        f1: 2_180.0 * p * jitter, a1: 0.24 * shardAmp, d1: decayPerSample(seconds: 0.095),
                        f2: 3_920.0 * p * jitter, a2: 0.28 * shardAmp, d2: decayPerSample(seconds: 0.072),
                        f3: 6_540.0 * p * jitter, a3: 0.26 * shardAmp, d3: decayPerSample(seconds: 0.046),
                        f4: 9_120.0 * p * jitter, a4: 0.18 * shardAmp, d4: decayPerSample(seconds: 0.028),
                        noiseAmp: 0.18 * shardAmp, noiseDecay: decayPerSample(seconds: 0.0025),
                        pan: shardPan, delaySamples: delay, twoPiOverSR: twoPiOverSR
                    )
                )
            }
        }
    }

    // MARK: - Profile 2: Frozen Fruit (Dual-Stage Frost Snap + 12ms Hydraulic Crunch)

    private mutating func spawnFrozenFruit(
        pan: Float, amp: Float, pitch: Float, hardness: Float, wetness: Float,
        isStress: Bool, isShatter: Bool, isSlice: Bool
    ) {
        let p = pitch
        // Stage 1 (t = 0 ms): Crisp 5-11 kHz frozen frost-shell snap
        burstBank.spawn(
            FractureBurstVoice.make(
                startFreq: (5_600.0 + hardness * 2_200.0) * p,
                endFreq: (9_800.0 + rng.nextUnit() * 1_200.0) * p,
                q: 1.75,
                amplitude: (isStress ? 0.52 : 0.86) * amp,
                decayPerSample: decayPerSample(seconds: isStress ? 0.006 : 0.011),
                brittleness: 0.90,
                pan: pan,
                delaySamples: 0,
                sampleRate: sampleRate
            )
        )
        modalBank.spawn(
            ModalVoice.make(
                f1: 5_400.0 * p, a1: 0.20 * amp, d1: decayPerSample(seconds: 0.007),
                f2: 8_200.0 * p, a2: 0.18 * amp, d2: decayPerSample(seconds: 0.005),
                f3: 10_600.0 * p, a3: 0.12 * amp, d3: decayPerSample(seconds: 0.0035),
                f4: 2_600.0 * p, a4: 0.10 * amp, d4: decayPerSample(seconds: 0.010),
                noiseAmp: 0.28 * amp, noiseDecay: decayPerSample(seconds: 0.003),
                pan: pan, delaySamples: 0, twoPiOverSR: twoPiOverSR
            )
        )

        if isStress { return }

        // Stage 2 (t = +12 ms = 529 samples @ 44.1kHz): Juicy hydraulic crisp flesh crunch (800Hz - 3.2kHz)
        let stage2Delay = Int(0.012 * sampleRate)
        let wetScale: Float = 0.65 + wetness * 0.55
        burstBank.spawn(
            FractureBurstVoice.make(
                startFreq: (1_150.0 + wetness * 350.0) * p,
                endFreq: (2_850.0 + rng.nextUnit() * 350.0) * p,
                q: 1.9,
                amplitude: 0.82 * amp * wetScale,
                decayPerSample: decayPerSample(seconds: isSlice ? 0.032 : 0.044),
                brittleness: 0.68,
                pan: min(max(pan + rng.nextSigned() * 0.08, -1.0), 1.0),
                delaySamples: stage2Delay,
                sampleRate: sampleRate
            )
        )
        // Secondary juicy pulp pop at +19ms
        popBank.spawn(
            MembranePopVoice.make(
                startFreq: 680.0 * p,
                endFreq: 1_850.0 * p,
                amplitude: 0.28 * amp * wetScale,
                durationSamples: Int(0.014 * sampleRate),
                clickAmp: 0.16 * amp,
                pan: min(max(pan + rng.nextSigned() * 0.12, -1.0), 1.0),
                delaySamples: Int(0.019 * sampleRate),
                twoPiOverSR: twoPiOverSR
            )
        )

        if isShatter {
            // Cascade of crisp frost shards + juicy hydraulic bursts across stereo field
            for idx in 0..<4 {
                let d1 = Int((0.026 + Float(idx) * 0.028) * sampleRate)
                let shardPan = min(max(pan + rng.nextSigned() * 0.52, -1.0), 1.0)
                let sAmp = amp * (0.72 - Float(idx) * 0.10)
                burstBank.spawn(
                    FractureBurstVoice.make(
                        startFreq: (6_200.0 + rng.nextUnit() * 3_400.0) * p,
                        endFreq: 10_200.0 * p,
                        q: 2.1,
                        amplitude: sAmp * 0.68,
                        decayPerSample: decayPerSample(seconds: 0.009),
                        brittleness: 0.88,
                        pan: shardPan,
                        delaySamples: d1,
                        sampleRate: sampleRate
                    )
                )
                burstBank.spawn(
                    FractureBurstVoice.make(
                        startFreq: (920.0 + rng.nextUnit() * 680.0) * p,
                        endFreq: (2_400.0 + rng.nextUnit() * 750.0) * p,
                        q: 1.6,
                        amplitude: sAmp * 0.62 * wetScale,
                        decayPerSample: decayPerSample(seconds: 0.028),
                        brittleness: 0.62,
                        pan: shardPan,
                        delaySamples: d1 + stage2Delay,
                        sampleRate: sampleRate
                    )
                )
            }
        }
    }

    // MARK: - Profile 3: Sugar Glass (Candied Hawthorn / Creme Brulee / Kohakutou)

    private mutating func spawnSugarGlass(
        pan: Float, amp: Float, pitch: Float, hardness: Float,
        isStress: Bool, isMajor: Bool, isShatter: Bool, shardCount: Int
    ) {
        let p = pitch * (0.94 + hardness * 0.12)
        // Ultra-brittle high-frequency glassy impulse train (3.4k - 12.5kHz)
        let burstCount = isShatter ? min(max(shardCount, 5), 7) : (isMajor ? 4 : (isStress ? 1 : 2))
        for idx in 0..<burstCount {
            let delay = idx == 0 ? 0 : Int((0.004 + Float(idx) * 0.011 + rng.nextUnit() * 0.008) * sampleRate)
            let localPan = min(max(pan + (idx == 0 ? 0.0 : rng.nextSigned() * 0.45), -1.0), 1.0)
            let decaySec: Float = 0.007 + rng.nextUnit() * 0.011
            let startF = min((3_450.0 + rng.nextUnit() * 5_600.0) * p, 12_200.0)
            let endF = min(startF * (1.15 + rng.nextUnit() * 0.25), 12_800.0)
            let bAmp = amp * (0.86 - Float(idx) * 0.08)

            burstBank.spawn(
                FractureBurstVoice.make(
                    startFreq: startF, endFreq: endF, q: 2.6 + rng.nextUnit() * 1.8,
                    amplitude: bAmp, decayPerSample: decayPerSample(seconds: decaySec),
                    brittleness: 0.96, pan: localPan, delaySamples: delay, sampleRate: sampleRate
                )
            )
            if idx < 3 {
                modalBank.spawn(
                    ModalVoice.make(
                        f1: min(3_680.0 * p * (0.9 + rng.nextUnit() * 0.25), 12_500.0), a1: 0.24 * bAmp, d1: decayPerSample(seconds: 0.018),
                        f2: min(5_940.0 * p * (0.9 + rng.nextUnit() * 0.25), 12_800.0), a2: 0.26 * bAmp, d2: decayPerSample(seconds: 0.013),
                        f3: min(9_200.0 * p * (0.9 + rng.nextUnit() * 0.20), 13_200.0), a3: 0.22 * bAmp, d3: decayPerSample(seconds: 0.009),
                        f4: min(11_800.0 * p, 13_600.0), a4: 0.16 * bAmp, d4: decayPerSample(seconds: 0.006),
                        noiseAmp: 0.28 * bAmp, noiseDecay: decayPerSample(seconds: 0.0022),
                        pan: localPan, delaySamples: delay, twoPiOverSR: twoPiOverSR
                    )
                )
            }
        }
        // Trigger crystalline micro-shard sparkle tail
        triggerCloudTail(profileIndex: 2, energy: isShatter ? 0.92 * amp : 0.48 * amp, pan: pan, hardness: hardness, wetness: 0.0)
    }

    // MARK: - Profile 4: Wet Honeycomb (Beeswax Fracture + Sticky Viscous Honey Squelch)

    private mutating func spawnWetHoneycomb(
        pan: Float, amp: Float, pitch: Float, wetness: Float,
        isShatter: Bool, isCellPop: Bool
    ) {
        let wet = max(wetness, 0.55)
        // Layer 1: Crisp thin beeswax hexagonal cell wall fractures (1.4k - 3.8kHz)
        let waxSnaps = isShatter ? 4 : (isCellPop ? 3 : 2)
        for idx in 0..<waxSnaps {
            let delay = Int((Float(idx) * 0.014 + rng.nextUnit() * 0.008) * sampleRate)
            let localPan = min(max(pan + rng.nextSigned() * 0.30, -1.0), 1.0)
            burstBank.spawn(
                FractureBurstVoice.make(
                    startFreq: (1_450.0 + rng.nextUnit() * 1_600.0) * pitch,
                    endFreq: (2_800.0 + rng.nextUnit() * 1_000.0) * pitch,
                    q: 2.3,
                    amplitude: 0.64 * amp * (1.0 - Float(idx) * 0.12),
                    decayPerSample: decayPerSample(seconds: 0.014),
                    brittleness: 0.72,
                    pan: localPan,
                    delaySamples: delay,
                    sampleRate: sampleRate
                )
            )
        }

        // Layer 2: Viscous bandpass-swept sticky honey squelch (420 Hz -> 1.1 kHz)
        burstBank.spawn(
            FractureBurstVoice.make(
                startFreq: 420.0 * pitch,
                endFreq: 1_120.0 * pitch,
                q: 4.4,
                amplitude: 0.88 * amp * wet,
                decayPerSample: decayPerSample(seconds: isShatter ? 0.088 : 0.056),
                brittleness: 0.25,
                pan: pan,
                delaySamples: Int(0.008 * sampleRate),
                sampleRate: sampleRate
            )
        )
        // Wet golden syrup release micro-pop
        popBank.spawn(
            MembranePopVoice.make(
                startFreq: 460.0 * pitch,
                endFreq: 1_180.0 * pitch,
                amplitude: 0.34 * amp * wet,
                durationSamples: Int(0.020 * sampleRate),
                clickAmp: 0.10 * amp,
                pan: min(max(pan + rng.nextSigned() * 0.18, -1.0), 1.0),
                delaySamples: Int(0.022 * sampleRate),
                twoPiOverSR: twoPiOverSR
            )
        )
    }

    // MARK: - Profile 5: Powdery Chalk (Punchy Bass Block Fracture + Velvety Sifting Dust)

    private mutating func spawnPowderyChalk(
        pan: Float, amp: Float, pitch: Float, hardness: Float,
        isMajor: Bool, isShatter: Bool, dustCount: Int
    ) {
        // Punchy dry bass block fracture (160 - 340 Hz)
        modalBank.spawn(
            ModalVoice.make(
                f1: (165.0 + hardness * 55.0) * pitch, a1: 0.56 * amp, d1: decayPerSample(seconds: isMajor ? 0.064 : 0.038),
                f2: (285.0 + hardness * 55.0) * pitch, a2: 0.42 * amp, d2: decayPerSample(seconds: 0.032),
                f3: 640.0 * pitch, a3: 0.20 * amp, d3: decayPerSample(seconds: 0.018),
                f4: 1_520.0 * pitch, a4: 0.12 * amp, d4: decayPerSample(seconds: 0.010),
                noiseAmp: 0.24 * amp, noiseDecay: decayPerSample(seconds: 0.008),
                pan: pan, delaySamples: 0, twoPiOverSR: twoPiOverSR
            )
        )
        // Crisp dry chalk snap
        burstBank.spawn(
            FractureBurstVoice.make(
                startFreq: 2_400.0 * pitch,
                endFreq: 5_200.0 * pitch,
                q: 1.25,
                amplitude: 0.72 * amp,
                decayPerSample: decayPerSample(seconds: isShatter ? 0.095 : 0.048),
                brittleness: 0.52,
                pan: pan,
                delaySamples: Int(0.003 * sampleRate),
                sampleRate: sampleRate
            )
        )
        // Velvety sifting dry dust cloud (2.2k - 7.5kHz)
        burstBank.spawn(
            FractureBurstVoice.make(
                startFreq: 4_800.0 * pitch,
                endFreq: 7_200.0 * pitch,
                q: 0.85,
                amplitude: 0.48 * amp,
                decayPerSample: decayPerSample(seconds: isShatter ? 0.19 : 0.095),
                brittleness: 0.18,
                pan: min(max(pan + rng.nextSigned() * 0.24, -1.0), 1.0),
                delaySamples: Int(0.012 * sampleRate),
                sampleRate: sampleRate
            )
        )
        let dustBoost: Float = isShatter ? 0.95 : (dustCount > 4 ? 0.70 : 0.45)
        triggerCloudTail(profileIndex: 4, energy: dustBoost * amp, pan: pan, hardness: hardness, wetness: 0.0)
    }

    // MARK: - Profile 6: Crispy Bakery (Blistered Crust Crackle + Hollow Crusty Body)

    private mutating func spawnCrispyBakery(
        pan: Float, amp: Float, pitch: Float,
        isMajor: Bool, isShatter: Bool, isSlice: Bool
    ) {
        // Hollow crusty bakery resonance (520 - 880 Hz)
        modalBank.spawn(
            ModalVoice.make(
                f1: 540.0 * pitch, a1: 0.30 * amp, d1: decayPerSample(seconds: 0.032),
                f2: 860.0 * pitch, a2: 0.24 * amp, d2: decayPerSample(seconds: 0.022),
                f3: 1_950.0 * pitch, a3: 0.16 * amp, d3: decayPerSample(seconds: 0.012),
                f4: 3_600.0 * pitch, a4: 0.12 * amp, d4: decayPerSample(seconds: 0.008),
                noiseAmp: 0.26 * amp, noiseDecay: decayPerSample(seconds: 0.0045),
                pan: pan, delaySamples: 0, twoPiOverSR: twoPiOverSR
            )
        )
        // Multi-layered dry blistered crust crackle bursts (900Hz - 6.2kHz)
        let layers = isShatter ? 5 : (isMajor || isSlice ? 4 : 3)
        for idx in 0..<layers {
            let delay = Int((Float(idx) * 0.011 + rng.nextUnit() * 0.009) * sampleRate)
            let localPan = min(max(pan + rng.nextSigned() * 0.36, -1.0), 1.0)
            let startF = (980.0 + rng.nextUnit() * 3_400.0) * pitch
            let endF = min(startF + 1_650.0, 6_200.0)
            burstBank.spawn(
                FractureBurstVoice.make(
                    startFreq: startF, endFreq: endF, q: 1.7 + rng.nextUnit() * 1.4,
                    amplitude: amp * (0.76 - Float(idx) * 0.10),
                    decayPerSample: decayPerSample(seconds: 0.012 + rng.nextUnit() * 0.014),
                    brittleness: 0.85, pan: localPan, delaySamples: delay, sampleRate: sampleRate
                )
            )
        }
        triggerCloudTail(profileIndex: 5, energy: (isShatter ? 0.85 : 0.50) * amp, pan: pan, hardness: 0.5, wetness: 0.0)
    }

    // MARK: - Profile 7: Soap Carving (Shear-Blade Scrape + Comb-Filtered Curl Whisper)

    private mutating func spawnSoapCarving(
        pan: Float, amp: Float, pitch: Float,
        isCarve: Bool, isSlice: Bool, isShatter: Bool
    ) {
        // Silky high-frequency shear-blade curl whisper (2.8k - 9.5kHz)
        let curlDur: Float = isCarve ? 0.072 : (isSlice ? 0.058 : 0.036)
        burstBank.spawn(
            FractureBurstVoice.make(
                startFreq: 3_100.0 * pitch,
                endFreq: 8_900.0 * pitch,
                q: 1.35,
                amplitude: 0.78 * amp,
                decayPerSample: decayPerSample(seconds: curlDur),
                brittleness: 0.42,
                pan: pan,
                delaySamples: 0,
                sampleRate: sampleRate
            )
        )
        // Crisp waxy snap when a carved curl breaks off cleanly
        modalBank.spawn(
            ModalVoice.make(
                f1: 1_120.0 * pitch, a1: 0.22 * amp, d1: decayPerSample(seconds: 0.022),
                f2: 3_250.0 * pitch, a2: 0.24 * amp, d2: decayPerSample(seconds: 0.014),
                f3: 6_100.0 * pitch, a3: 0.20 * amp, d3: decayPerSample(seconds: 0.009),
                f4: 8_600.0 * pitch, a4: 0.14 * amp, d4: decayPerSample(seconds: 0.006),
                noiseAmp: 0.22 * amp, noiseDecay: decayPerSample(seconds: 0.004),
                pan: pan, delaySamples: Int(0.014 * sampleRate), twoPiOverSR: twoPiOverSR
            )
        )
        if isShatter {
            for idx in 0..<3 {
                let d = Int((0.022 + Float(idx) * 0.024) * sampleRate)
                let pOff = min(max(pan + rng.nextSigned() * 0.42, -1.0), 1.0)
                burstBank.spawn(
                    FractureBurstVoice.make(
                        startFreq: 3_800.0 * pitch, endFreq: 9_200.0 * pitch, q: 1.8,
                        amplitude: 0.62 * amp, decayPerSample: decayPerSample(seconds: 0.045),
                        brittleness: 0.55, pan: pOff, delaySamples: d, sampleRate: sampleRate
                    )
                )
            }
        }
        triggerCloudTail(profileIndex: 6, energy: (isCarve ? 0.72 : 0.48) * amp, pan: pan, hardness: 0.4, wetness: 0.0)
    }

    // MARK: - Profile 8: Granular Sand (Silky Rushing Granular Ribbon Cascade)

    private mutating func spawnGranularSand(
        pan: Float, amp: Float, pitch: Float,
        isSlice: Bool, isShatter: Bool, isRoller: Bool
    ) {
        let ribbonDur: Float = isShatter ? 0.18 : (isSlice || isRoller ? 0.12 : 0.075)
        // Warm cohesive sand-brick shift body (380 - 760 Hz)
        burstBank.spawn(
            FractureBurstVoice.make(
                startFreq: 420.0 * pitch, endFreq: 740.0 * pitch, q: 1.1,
                amplitude: 0.46 * amp, decayPerSample: decayPerSample(seconds: ribbonDur * 0.75),
                brittleness: 0.15, pan: pan, delaySamples: 0, sampleRate: sampleRate
            )
        )
        // Silky rushing granular ribbon cascade (1.6k - 6.8kHz)
        burstBank.spawn(
            FractureBurstVoice.make(
                startFreq: 1_850.0 * pitch, endFreq: 6_450.0 * pitch, q: 1.15,
                amplitude: 0.76 * amp, decayPerSample: decayPerSample(seconds: ribbonDur),
                brittleness: 0.32, pan: pan, delaySamples: Int(0.004 * sampleRate), sampleRate: sampleRate
            )
        )
        // Second stereo-shifted cascade layer
        burstBank.spawn(
            FractureBurstVoice.make(
                startFreq: 2_600.0 * pitch, endFreq: 5_900.0 * pitch, q: 1.35,
                amplitude: 0.54 * amp, decayPerSample: decayPerSample(seconds: ribbonDur * 1.15),
                brittleness: 0.28,
                pan: min(max(pan + rng.nextSigned() * 0.34, -1.0), 1.0),
                delaySamples: Int(0.018 * sampleRate),
                sampleRate: sampleRate
            )
        )
        triggerCloudTail(profileIndex: 7, energy: (isShatter ? 0.95 : 0.65) * amp, pan: pan, hardness: 0.35, wetness: 0.15)
    }

    // MARK: - Profile 9: Crisp Botanical (Fibrous Snap + 280Hz Hinoki Board Knock)

    private mutating func spawnCrispBotanical(
        pan: Float, amp: Float, pitch: Float, wetness: Float,
        isSlice: Bool, isShatter: Bool, isRoller: Bool
    ) {
        // Clean juicy fibrous snap (1.1k - 4.6kHz)
        burstBank.spawn(
            FractureBurstVoice.make(
                startFreq: (1_250.0 + wetness * 350.0) * pitch,
                endFreq: (4_450.0 - wetness * 450.0) * pitch,
                q: 1.85,
                amplitude: 0.84 * amp,
                decayPerSample: decayPerSample(seconds: 0.020 + wetness * 0.014),
                brittleness: 0.82 - wetness * 0.22,
                pan: pan,
                delaySamples: 0,
                sampleRate: sampleRate
            )
        )
        // Warm wooden Hinoki cutting-board knock (280 Hz) on slice, shatter, or crisp chop
        let boardGain: Float = (isSlice || isShatter) ? 0.56 : 0.28
        let boardDelay = isSlice ? Int(0.014 * sampleRate) : Int(0.004 * sampleRate)
        modalBank.spawn(
            ModalVoice.make(
                f1: 280.0 * pitch, a1: boardGain * amp, d1: decayPerSample(seconds: 0.048),
                f2: 590.0 * pitch, a2: boardGain * 0.42 * amp, d2: decayPerSample(seconds: 0.026),
                f3: 1_380.0 * pitch, a3: 0.22 * amp, d3: decayPerSample(seconds: 0.014),
                f4: 3_120.0 * pitch, a4: 0.16 * amp, d4: decayPerSample(seconds: 0.008),
                noiseAmp: 0.20 * amp, noiseDecay: decayPerSample(seconds: 0.0032),
                pan: pan, delaySamples: boardDelay, twoPiOverSR: twoPiOverSR
            )
        )
        if isShatter || isRoller {
            for idx in 0..<3 {
                let d = Int((0.016 + Float(idx) * 0.018) * sampleRate)
                let pOff = min(max(pan + rng.nextSigned() * 0.46, -1.0), 1.0)
                burstBank.spawn(
                    FractureBurstVoice.make(
                        startFreq: (1_500.0 + rng.nextUnit() * 1_800.0) * pitch,
                        endFreq: 4_550.0 * pitch,
                        q: 2.0,
                        amplitude: 0.62 * amp,
                        decayPerSample: decayPerSample(seconds: 0.015),
                        brittleness: 0.86,
                        pan: pOff,
                        delaySamples: d,
                        sampleRate: sampleRate
                    )
                )
            }
        }
    }

    // MARK: - Profile 10: Airy Foam (Oasis Dry Floral Foam Poisson Micro-Pore Cloud)

    private mutating func spawnAiryFoam(
        pan: Float, amp: Float, pitch: Float,
        isMajor: Bool, isShatter: Bool, isRoller: Bool
    ) {
        // Soft airy porous crush bed (650Hz - 8.4kHz)
        burstBank.spawn(
            FractureBurstVoice.make(
                startFreq: 920.0 * pitch,
                endFreq: 5_800.0 * pitch,
                q: 0.95,
                amplitude: 0.64 * amp,
                decayPerSample: decayPerSample(seconds: isShatter ? 0.16 : 0.085),
                brittleness: 0.72,
                pan: pan,
                delaySamples: 0,
                sampleRate: sampleRate
            )
        )
        // Immediate dense burst of crisp dry Oasis micro-pore collapses
        let initialPops = isShatter || isRoller ? 6 : (isMajor ? 4 : 3)
        for idx in 0..<initialPops {
            let delay = Int((Float(idx) * 0.006 + rng.nextUnit() * 0.009) * sampleRate)
            let localPan = min(max(pan + rng.nextSigned() * 0.42, -1.0), 1.0)
            let startF = (780.0 + rng.nextUnit() * 4_600.0) * pitch
            let endF = min(startF * 1.45, 8_400.0)
            popBank.spawn(
                MembranePopVoice.make(
                    startFreq: startF,
                    endFreq: endF,
                    amplitude: (0.28 + rng.nextUnit() * 0.22) * amp,
                    durationSamples: Int((0.0028 + rng.nextUnit() * 0.0035) * sampleRate),
                    clickAmp: 0.34 * amp,
                    pan: localPan,
                    delaySamples: delay,
                    twoPiOverSR: twoPiOverSR
                )
            )
        }
        // Fuel stochastic Poisson micro-pore collapse cloud (40-90+ pops/sec!)
        triggerCloudTail(profileIndex: 9, energy: (isShatter || isRoller ? 1.0 : 0.78) * amp, pan: pan, hardness: 0.25, wetness: 0.0)
    }

    // MARK: - Profile 11: Bubble Pop (Pitch-Swept 180Hz -> 950Hz in 6ms + Polymer Rim Click)

    private mutating func spawnBubblePop(
        pan: Float, amp: Float, pitch: Float,
        isShatter: Bool, isRoller: Bool, isCellPop: Bool
    ) {
        let count = isShatter ? 6 : (isRoller ? 5 : (isCellPop ? 1 : 2))
        for idx in 0..<count {
            let delay = idx == 0 ? 0 : Int((Float(idx) * 0.015 + rng.nextUnit() * 0.010) * sampleRate)
            let localPan = idx == 0 ? pan : min(max(pan + rng.nextSigned() * 0.56, -1.0), 1.0)
            let pJitter = pitch * (0.88 + rng.nextUnit() * 0.26)
            let popAmp = amp * (idx == 0 ? 0.96 : (0.78 - Float(idx) * 0.06))

            // Punchy pitch-swept damped membrane pop: 180 Hz -> 950 Hz in 6 ms!
            popBank.spawn(
                MembranePopVoice.make(
                    startFreq: 180.0 * pJitter,
                    endFreq: 950.0 * pJitter,
                    amplitude: popAmp,
                    durationSamples: Int(0.006 * sampleRate),
                    clickAmp: 0.42 * popAmp,
                    pan: localPan,
                    delaySamples: delay,
                    twoPiOverSR: twoPiOverSR
                )
            )
            // Snappy polymer rim click (4.2k - 6.8kHz, 2ms transient)
            burstBank.spawn(
                FractureBurstVoice.make(
                    startFreq: 4_300.0 * pJitter,
                    endFreq: 6_700.0 * pJitter,
                    q: 2.2,
                    amplitude: 0.52 * popAmp,
                    decayPerSample: decayPerSample(seconds: 0.0032),
                    brittleness: 0.88,
                    pan: localPan,
                    delaySamples: delay,
                    sampleRate: sampleRate
                )
            )
        }
    }

    // MARK: - Profile 12: Ceramic Mineral (Vitreous Bell Chime 2.6k/4.9k/7.8kHz + Cleavage Crack)

    private mutating func spawnCeramicMineral(
        pan: Float, amp: Float, pitch: Float, hardness: Float,
        isStress: Bool, isMajor: Bool, isShatter: Bool
    ) {
        let p = pitch * (0.94 + hardness * 0.14)
        // Sharp vitreous porcelain / quartz bell chime (2.6k, 4.9k, 7.8k, 10.4kHz)
        let ringScale: Float = isShatter ? 0.14 : (isMajor ? 0.088 : (isStress ? 0.022 : 0.048))
        modalBank.spawn(
            ModalVoice.make(
                f1: 2_600.0 * p, a1: 0.36 * amp, d1: decayPerSample(seconds: ringScale),
                f2: 4_900.0 * p, a2: 0.34 * amp, d2: decayPerSample(seconds: ringScale * 0.78),
                f3: 7_800.0 * p, a3: 0.28 * amp, d3: decayPerSample(seconds: ringScale * 0.52),
                f4: 10_400.0 * p, a4: 0.18 * amp, d4: decayPerSample(seconds: ringScale * 0.34),
                noiseAmp: 0.30 * amp, noiseDecay: decayPerSample(seconds: 0.003),
                pan: pan, delaySamples: 0, twoPiOverSR: twoPiOverSR
            )
        )
        // Clean mineral cleavage crack
        burstBank.spawn(
            FractureBurstVoice.make(
                startFreq: 3_400.0 * p, endFreq: 8_200.0 * p, q: 2.4,
                amplitude: (isStress ? 0.45 : 0.78) * amp,
                decayPerSample: decayPerSample(seconds: 0.015),
                brittleness: 0.94, pan: pan, delaySamples: 0, sampleRate: sampleRate
            )
        )
        if isShatter {
            for idx in 0..<4 {
                let d = Int((0.018 + Float(idx) * 0.024) * sampleRate)
                let shardPan = min(max(pan + rng.nextSigned() * 0.58, -1.0), 1.0)
                let j = 0.86 + rng.nextUnit() * 0.34
                let sAmp = amp * (0.62 - Float(idx) * 0.08)
                modalBank.spawn(
                    ModalVoice.make(
                        f1: 2_680.0 * p * j, a1: 0.28 * sAmp, d1: decayPerSample(seconds: 0.095),
                        f2: 5_040.0 * p * j, a2: 0.24 * sAmp, d2: decayPerSample(seconds: 0.068),
                        f3: 7_950.0 * p * j, a3: 0.20 * sAmp, d3: decayPerSample(seconds: 0.042),
                        f4: 1_120.0 * p * j, a4: 0.14 * sAmp, d4: decayPerSample(seconds: 0.036),
                        noiseAmp: 0.16 * sAmp, noiseDecay: decayPerSample(seconds: 0.0025),
                        pan: shardPan, delaySamples: d, twoPiOverSR: twoPiOverSR
                    )
                )
            }
        }
    }

    private mutating func spawnUnlockChime() {
        modalBank.spawn(
            ModalVoice.make(
                f1: 587.33, a1: 0.16, d1: decayPerSample(seconds: 0.45),
                f2: 880.00, a2: 0.14, d2: decayPerSample(seconds: 0.52),
                f3: 1_318.51, a3: 0.10, d3: decayPerSample(seconds: 0.36),
                f4: 2_637.02, a4: 0.06, d4: decayPerSample(seconds: 0.22),
                noiseAmp: 0.02, noiseDecay: decayPerSample(seconds: 0.004),
                pan: -0.22, delaySamples: 0, twoPiOverSR: twoPiOverSR
            )
        )
        modalBank.spawn(
            ModalVoice.make(
                f1: 880.00, a1: 0.14, d1: decayPerSample(seconds: 0.55),
                f2: 1_174.66, a2: 0.12, d2: decayPerSample(seconds: 0.48),
                f3: 1_760.00, a3: 0.08, d3: decayPerSample(seconds: 0.34),
                f4: 3_520.00, a4: 0.05, d4: decayPerSample(seconds: 0.20),
                noiseAmp: 0.015, noiseDecay: decayPerSample(seconds: 0.004),
                pan: 0.24, delaySamples: Int(0.055 * sampleRate), twoPiOverSR: twoPiOverSR
            )
        )
    }

    @inline(__always)
    private mutating func triggerCloudTail(
        profileIndex: Int32,
        energy: Float,
        pan: Float,
        hardness: Float,
        wetness: Float
    ) {
        cloudEnergy = min(1.0, max(cloudEnergy * 0.5 + energy, energy))
        cloudProfileIndex = profileIndex
        cloudPan = pan
        cloudHardness = hardness
        cloudWetness = wetness
    }

    // MARK: - Per-Sample Real-Time Stereo Binaural Synthesis Loop

    mutating func nextStereoSample() -> (Float, Float) {
        sampleCounter &+= 1

        // 1. Click-free parameter smoothing
        let gainSlew: Float = 0.0028
        let eqSlew: Float = 0.0032
        let eqTargets = Self.eqTargets(for: targetEQPresetIndex)
        currentASMRGain += (targetASMRGain - currentASMRGain) * gainSlew
        currentRoomGain += (targetRoomGain - currentRoomGain) * gainSlew
        currentMasterGain += (targetMasterGain - currentMasterGain) * 0.0065
        smoothBinauralWidth += (targetBinauralWidth - smoothBinauralWidth) * 0.0030
        smoothEarProximity += (targetEarProximity - smoothEarProximity) * 0.0030
        smoothEQItdScale += (eqTargets.itdScale - smoothEQItdScale) * eqSlew
        smoothEQTransientSharpness += (eqTargets.transientSharpness - smoothEQTransientSharpness) * eqSlew
        smoothEQLowGainDB += (eqTargets.lowGainDB - smoothEQLowGainDB) * eqSlew
        smoothEQPresenceDeltaDB += (eqTargets.presenceDeltaDB - smoothEQPresenceDeltaDB) * eqSlew
        smoothEQAirDeltaDB += (eqTargets.airDeltaDB - smoothEQAirDeltaDB) * eqSlew
        smoothEQCrispPeakDB += (eqTargets.crispPeakDB - smoothEQCrispPeakDB) * eqSlew
        smoothEQSleepRolloffMix += (eqTargets.sleepRolloffMix - smoothEQSleepRolloffMix) * eqSlew
        smoothFrictionLevel += (targetFrictionLevel - smoothFrictionLevel) * 0.0038
        smoothFrictionPan += (targetFrictionPan - smoothFrictionPan) * 0.0045
        activePan += (targetActivePan - activePan) * 0.0025

        // Fast bypass when muted/paused
        if currentMasterGain < 0.00001 && targetMasterGain == 0.0 {
            leftEnvSq *= 0.990
            rightEnvSq *= 0.990
            if leftEnvSq < 1e-10 { leftEnvSq = 0.0 }
            if rightEnvSq < 1e-10 { rightEnvSq = 0.0 }
            return (0.0, 0.0)
        }

        // Smooth studio atmosphere crossfade (~480 ms)
        let studioSlew: Float = 0.00008
        let targetS0: Float = targetStudioIndex == 0 ? 1.0 : 0.0
        let targetS1: Float = targetStudioIndex == 1 ? 1.0 : 0.0
        let targetS2: Float = targetStudioIndex == 2 ? 1.0 : 0.0
        let targetS3: Float = targetStudioIndex == 3 ? 1.0 : 0.0
        studioGain0 += (targetS0 - studioGain0) * studioSlew
        studioGain1 += (targetS1 - studioGain1) * studioSlew
        studioGain2 += (targetS2 - studioGain2) * studioSlew
        studioGain3 += (targetS3 - studioGain3) * studioSlew

        // Generate decorrelated white & pink noise basis
        let whiteL = rng.nextSigned()
        let whiteR = rng.nextSigned()
        let pL = pinkL.process(whiteL)
        let pR = pinkR.process(whiteR)

        // Update dynamic filters at control rate (every 32 samples ~0.72 ms)
        if (sampleCounter & 31) == 0 {
            updateControlRateFilters()
        }

        // Advance slow room atmosphere LFOs
        roomLFOSlow += 0.09 * twoPiOverSR
        if roomLFOSlow > Float.pi * 2.0 { roomLFOSlow -= Float.pi * 2.0 }
        roomLFOAir += 0.17 * twoPiOverSR
        if roomLFOAir > Float.pi * 2.0 { roomLFOAir -= Float.pi * 2.0 }

        // 2. Process all discrete tactile voices into the True Binaural ITD + ILD Scatter Ring!
        let width = smoothBinauralWidth
        let itdScale = smoothEQItdScale
        modalBank.processIntoBinauralRing(whiteNoise: whiteL, width: width, itdScale: itdScale, ring: &itdRing)
        burstBank.processIntoBinauralRing(whiteNoise: whiteR, width: width, itdScale: itdScale, ring: &itdRing)
        popBank.processIntoBinauralRing(whiteNoise: whiteL, width: width, itdScale: itdScale, ring: &itdRing)

        // 3. Stochastic micro-pore / sparkle / dust cloud generator (Poisson 40-90+ pops/sec for Oasis Foam!)
        if cloudEnergy > 0.002 {
            processStochasticCloud(whiteNoise: whiteL)
            let cloudDecay: Float = cloudProfileIndex == 9 ? 0.99968 : 0.99952
            cloudEnergy *= cloudDecay
            if cloudEnergy < 0.002 { cloudEnergy = 0.0 }
        }

        // 4. Continuous multi-tool tactile friction (knife slicing, soap shaving, roller sweeping, sand shearing)
        if smoothFrictionLevel > 0.0015 {
            let frictionSample = synthesizeContinuousFrictionSample(whiteL: whiteL, whiteR: whiteR, pinkL: pL, pinkR: pR)
            itdRing.scatterAdd(sample: frictionSample, rawPan: smoothFrictionPan, binauralWidth: width, itdScale: itdScale)
        }

        // 5. Read time-aligned binaural stereo sample from the ITD ring (exact per-voice 0..30 sample ITD + ILD!)
        let (rawBinauralL, rawBinauralR) = itdRing.consumeCurrentStereoSample()

        // 6. Apply Ear-Proximity High-Shelf Presence Boost & Real-Time Stereo EQ Preset Shaping per Ear
        var proxL = earAirPeakL.process(earShelfL.process(rawBinauralL))
        var proxR = earAirPeakR.process(earShelfR.process(rawBinauralR))
        proxL = eqCrispPeakL.process(eqLowBodyL.process(proxL))
        proxR = eqCrispPeakR.process(eqLowBodyR.process(proxR))
        let sleepL = eqSleepLPL.process(proxL)
        let sleepR = eqSleepLPR.process(proxR)
        if smoothEQSleepRolloffMix > 0.0005 {
            proxL += (sleepL - proxL) * smoothEQSleepRolloffMix
            proxR += (sleepR - proxR) * smoothEQSleepRolloffMix
        }

        let asmrOutL = proxL * currentASMRGain * currentMasterGain
        let asmrOutR = proxR * currentASMRGain * currentMasterGain

        // 7. 4 Subtle Studio Room Atmospheres
        var roomL: Float = 0.0
        var roomR: Float = 0.0
        if currentRoomGain > 0.0005 {
            let breath = 0.88 + 0.12 * sinf(roomLFOSlow)
            let shimmer = 0.86 + 0.14 * sinf(roomLFOAir)

            // 0: Midnight Slate — ultra-low-floor warm dark studio tone
            if studioGain0 > 0.0005 {
                let sL = slateRoomLPL.process(pL) * 0.042 * breath
                let sR = slateRoomLPR.process(pR) * 0.042 * breath
                roomL += sL * studioGain0
                roomR += sR * studioGain0
            }
            // 1: Kyoto Hinoki — gentle distant Kyoto rain-far-away
            if studioGain1 > 0.0005 {
                let kL = kyotoRainBPL.process(pL * 0.72 + whiteL * 0.28) * 0.036 * breath
                let kR = kyotoRainBPR.process(pR * 0.72 + whiteR * 0.28) * 0.036 * breath
                roomL += kL * studioGain1
                roomR += kR * studioGain1
            }
            // 2: Patisserie Marble — crisp sunlit marble studio stillness
            if studioGain2 > 0.0005 {
                let mL = marbleAirBPL.process(pL * 0.82 + whiteL * 0.18) * 0.026 * shimmer
                let mR = marbleAirBPR.process(pR * 0.82 + whiteR * 0.18) * 0.026 * shimmer
                roomL += mL * studioGain2
                roomR += mR * studioGain2
            }
            // 3: Velvet Booth — ultra-intimate velvety binaural booth warmth
            if studioGain3 > 0.0005 {
                let vL = velvetBoothLPL.process(pL) * 0.038 * breath
                let vR = velvetBoothLPR.process(pR) * 0.038 * breath
                roomL += vL * studioGain3
                roomR += vR * studioGain3
            }
        }

        let roomOutL = roomL * currentRoomGain * currentMasterGain
        let roomOutR = roomR * currentRoomGain * currentMasterGain

        // 8. Final master sum, DC block, and warm analog soft limiter
        let cleanL = softLimit(dcBlockL.process(asmrOutL + roomOutL))
        let cleanR = softLimit(dcBlockR.process(asmrOutR + roomOutR))

        // 9. Update real-time stereo meters & 24-band spectrogram (80 Hz - 14 kHz)
        let sqL = cleanL * cleanL
        let sqR = cleanR * cleanR
        let alphaL: Float = sqL > leftEnvSq ? 0.0065 : 0.00095
        let alphaR: Float = sqR > rightEnvSq ? 0.0065 : 0.00095
        leftEnvSq += (sqL - leftEnvSq) * alphaL
        rightEnvSq += (sqR - rightEnvSq) * alphaR
        if leftEnvSq < 1e-12 { leftEnvSq = 0.0 }
        if rightEnvSq < 1e-12 { rightEnvSq = 0.0 }

        let monoForSpectrum = 0.5 * (cleanL + cleanR)
        spectrumBank.process(monoForSpectrum)

        return (cleanL, cleanR)
    }

    // MARK: - Stochastic Micro-Pore / Sparkle / Dust Cloud Processor

    @inline(__always)
    private mutating func processStochasticCloud(whiteNoise: Float) {
        // Compute Poisson per-sample probability
        let rateHz: Float
        switch cloudProfileIndex {
        case 9:
            // Oasis Dry Floral Foam: 55-95 micro-pops/sec!
            rateHz = 48.0 + cloudEnergy * 52.0
        case 2:
            // Sugar Glass: crystalline micro-shard sparkle
            rateHz = 28.0 + cloudEnergy * 34.0
        case 5:
            // Crispy Bakery: flaky crust settle crackles
            rateHz = 26.0 + cloudEnergy * 32.0
        case 7:
            // Granular Sand: dense silky micro-grains
            rateHz = 44.0 + cloudEnergy * 46.0
        case 6:
            // Soap Carving: curl flutter ticks
            rateHz = 24.0 + cloudEnergy * 28.0
        default:
            // Powdery Chalk: soft dust particles
            rateHz = 22.0 + cloudEnergy * 30.0
        }

        let prob = rateHz / sampleRate
        guard rng.nextUnit() < prob else { return }

        let jitterPan = min(max(cloudPan + rng.nextSigned() * 0.45, -1.0), 1.0)
        switch cloudProfileIndex {
        case 9:
            // Dry Oasis floral foam micro-pore collapse (650 Hz - 8.4 kHz)
            let fStart = 680.0 + rng.nextUnit() * 5_600.0
            let fEnd = min(fStart * (1.25 + rng.nextUnit() * 0.35), 8_400.0)
            popBank.spawn(
                MembranePopVoice.make(
                    startFreq: fStart,
                    endFreq: fEnd,
                    amplitude: (0.14 + rng.nextUnit() * 0.22) * cloudEnergy,
                    durationSamples: Int((0.0022 + rng.nextUnit() * 0.0032) * sampleRate),
                    clickAmp: 0.28 * cloudEnergy,
                    pan: jitterPan,
                    delaySamples: 0,
                    twoPiOverSR: twoPiOverSR
                )
            )
        case 2:
            // Sugar glass micro-shard sparkle (4.5k - 12.2kHz)
            let f = 4_500.0 + rng.nextUnit() * 7_500.0
            burstBank.spawn(
                FractureBurstVoice.make(
                    startFreq: f, endFreq: min(f * 1.15, 12_800.0), q: 3.4,
                    amplitude: (0.20 + rng.nextUnit() * 0.22) * cloudEnergy,
                    decayPerSample: decayPerSample(seconds: 0.0045),
                    brittleness: 0.94, pan: jitterPan, delaySamples: 0, sampleRate: sampleRate
                )
            )
        default:
            // Sand / Chalk / Bakery / Soap delicate micro-crackle grain modulated by hardness & wetness
            let f = (1_650.0 + cloudHardness * 900.0) + rng.nextUnit() * (4_800.0 - cloudWetness * 1_200.0)
            let amp = (0.12 + rng.nextUnit() * 0.16) * cloudEnergy * (0.7 + abs(whiteNoise) * 0.3)
            let decaySec: Float = 0.0055 + cloudWetness * 0.0045
            burstBank.spawn(
                FractureBurstVoice.make(
                    startFreq: f, endFreq: min(f * 1.2, 8_200.0), q: 2.1,
                    amplitude: amp, decayPerSample: decayPerSample(seconds: decaySec),
                    brittleness: min(max(0.55 + cloudHardness * 0.30 - cloudWetness * 0.25, 0.20), 0.90),
                    pan: jitterPan, delaySamples: 0, sampleRate: sampleRate
                )
            )
        }
    }

    // MARK: - Continuous Multi-Tool Friction Synthesizer

    @inline(__always)
    private mutating func synthesizeContinuousFrictionSample(
        whiteL: Float, whiteR: Float, pinkL: Float, pinkR: Float
    ) -> Float {
        let vel = min(smoothFrictionLevel, 1.35)
        let modHz: Float = 11.0 + vel * 26.0
        frictionModPhase += modHz * twoPiOverSR
        if frictionModPhase > Float.pi * 2.0 { frictionModPhase -= Float.pi * 2.0 }

        let flutter = 0.72 + 0.28 * sinf(frictionModPhase)
        let exc = (whiteL * 0.62 + pinkL * 0.38) * vel

        var out: Float = 0.0
        switch frictionProfileIndex {
        case 6:
            // Soap Carving: Comb-filtered fluttering curl whisper (2.8k - 9.5kHz)
            let filtered = frictionPrimaryBP.process(exc) * 0.65 + frictionSecondaryBP.process(whiteR * vel) * 0.45
            let delayTap = 16 + Int((0.5 + 0.5 * sinf(frictionModPhase * 0.65)) * 22.0)
            let combed = soapComb.process(filtered, delaySamples: delayTap, feedback: 0.42)
            out = combed * 0.44 * flutter

        case 7:
            // Granular Sand: Silky rushing granular ribbon cascade (1.6k - 6.8kHz)
            let ribbon = frictionPrimaryBP.process(exc * flutter) * 0.52
            let grains = frictionSecondaryBP.process(whiteR * whiteR * (whiteR >= 0 ? 1.0 : -1.0) * vel) * 0.36
            out = (ribbon + grains) * 0.56

        case 9:
            // Airy Floral Foam: Continuous crush + dense Poisson micro-pore pops!
            let crushBed = frictionPrimaryBP.process(exc) * 0.42 + frictionSecondaryBP.process(whiteR * vel) * 0.32
            out = crushBed * 0.48
            let popProb = (36.0 + vel * 58.0) / sampleRate
            if rng.nextUnit() < popProb {
                let fStart = 720.0 + rng.nextUnit() * 5_800.0
                popBank.spawn(
                    MembranePopVoice.make(
                        startFreq: fStart,
                        endFreq: min(fStart * 1.4, 8_400.0),
                        amplitude: (0.14 + rng.nextUnit() * 0.16) * min(vel, 1.0),
                        durationSamples: Int((0.0022 + rng.nextUnit() * 0.0028) * sampleRate),
                        clickAmp: 0.22 * min(vel, 1.0),
                        pan: min(max(smoothFrictionPan + rng.nextSigned() * 0.28, -1.0), 1.0),
                        delaySamples: 0,
                        twoPiOverSR: twoPiOverSR
                    )
                )
            }

        case 3:
            // Wet Honeycomb: Viscous sticky honey shearing squelch
            let squelch = frictionPrimaryBP.process(pinkL * vel * flutter) * 0.56
            let waxScrape = frictionSecondaryBP.process(whiteR * vel) * 0.22
            out = (squelch + waxScrape) * 0.52

        case 4:
            // Powdery Chalk: Soft dry sifting powder brush
            let dust = frictionPrimaryBP.process(pinkL * 0.55 + whiteL * 0.45) * vel * 0.48
            out = dust * flutter

        default:
            // Crystal Ice / Frozen Fruit / Sugar Glass / Bakery / Botanical / Ceramic shear & glide
            let mainBand = frictionPrimaryBP.process(exc * flutter) * 0.44
            let sparkleBand = frictionSecondaryBP.process(whiteR * vel) * 0.28
            out = (mainBand + sparkleBand) * 0.46
        }

        // Steel Damascus blade / carving chisel subtle high-frequency cutting edge shimmer
        if frictionToolIndex == 1 || frictionToolIndex == 2 {
            out += bladeEdgeHP.process(whiteL * vel) * 0.12 * flutter
        }

        return out
    }

    // MARK: - Control-Rate Filter Updates (Every 32 Samples)

    private mutating func updateControlRateFilters() {
        updatePresenceFilters()

        // Adapt continuous friction bands to active AcousticProfile & velocity
        let vel = min(smoothFrictionLevel, 1.2)
        let f1: Float
        let f2: Float
        let q1: Float
        switch frictionProfileIndex {
        case 0: // crystalIce
            f1 = 3_600.0 + vel * 1_600.0; f2 = 7_400.0 + vel * 1_800.0; q1 = 2.4
        case 1: // frozenFruit
            f1 = 2_200.0 + vel * 1_400.0; f2 = 6_400.0 + vel * 1_600.0; q1 = 1.6
        case 2: // sugarGlass
            f1 = 4_400.0 + vel * 1_900.0; f2 = 8_600.0 + vel * 1_800.0; q1 = 2.2
        case 3: // wetHoneycomb
            let sweep = 0.5 + 0.5 * sinf(frictionModPhase * 0.45)
            f1 = 460.0 + sweep * 640.0; f2 = 2_100.0 + vel * 900.0; q1 = 3.6
        case 4: // powderyChalk
            f1 = 2_800.0 + vel * 1_400.0; f2 = 5_800.0 + vel * 1_200.0; q1 = 0.95
        case 5: // crispyBakery
            f1 = 1_650.0 + vel * 1_450.0; f2 = 4_600.0 + vel * 1_300.0; q1 = 1.5
        case 6: // soapCarving
            f1 = 3_200.0 + vel * 1_800.0; f2 = 7_200.0 + vel * 1_900.0; q1 = 1.4
        case 7: // granularSand
            f1 = 2_100.0 + vel * 1_600.0; f2 = 5_200.0 + vel * 1_400.0; q1 = 1.15
        case 8: // crispBotanical
            f1 = 1_550.0 + vel * 1_200.0; f2 = 3_800.0 + vel * 950.0; q1 = 1.7
        case 9: // airyFoam
            f1 = 1_450.0 + vel * 1_800.0; f2 = 5_600.0 + vel * 2_200.0; q1 = 1.1
        case 10: // bubblePop
            f1 = 1_200.0 + vel * 900.0; f2 = 4_800.0 + vel * 1_200.0; q1 = 1.6
        default: // ceramicMineral
            f1 = 3_100.0 + vel * 1_400.0; f2 = 6_900.0 + vel * 1_800.0; q1 = 2.6
        }

        frictionPrimaryBP.configureBandpass(frequency: f1, q: q1, sampleRate: sampleRate)
        frictionSecondaryBP.configureBandpass(frequency: f2, q: 1.75, sampleRate: sampleRate)
    }

    private mutating func updatePresenceFilters() {
        // Ear-Proximity High-Shelf Presence Boost (3.5 kHz - 11 kHz) + Binaural EQ Preset Contour
        // Gives near-ear micro-detail extra tingle when panned close to Left or Right ear.
        let baseShelfDB: Float = smoothEarProximity * 4.8 + smoothEQPresenceDeltaDB
        let panBias: Float = activePan * smoothBinauralWidth * smoothEarProximity * 1.15
        let shelfL: Float = min(max(baseShelfDB - panBias, -9.0), 10.5)
        let shelfR: Float = min(max(baseShelfDB + panBias, -9.0), 10.5)
        let baseAirDB: Float = smoothEarProximity * 2.2 + smoothEQAirDeltaDB
        let airL: Float = min(max(baseAirDB - panBias * 0.5, -10.0), 10.5)
        let airR: Float = min(max(baseAirDB + panBias * 0.5, -10.0), 10.5)

        let shelfFreq: Float = targetEQPresetIndex == 1 ? 4_200.0 : 3_900.0
        let airFreq: Float = targetEQPresetIndex == 1 ? 8_600.0 : 9_200.0
        let crispQ: Float = targetEQPresetIndex == 2 ? 2.1 : 1.25

        earShelfL.configureHighShelf(frequency: shelfFreq, gainDB: shelfL, slope: 0.72, sampleRate: sampleRate)
        earShelfR.configureHighShelf(frequency: shelfFreq, gainDB: shelfR, slope: 0.72, sampleRate: sampleRate)
        earAirPeakL.configurePeakingEQ(frequency: airFreq, q: 0.9, gainDB: airL, sampleRate: sampleRate)
        earAirPeakR.configurePeakingEQ(frequency: airFreq, q: 0.9, gainDB: airR, sampleRate: sampleRate)
        eqLowBodyL.configurePeakingEQ(frequency: 245.0, q: 0.72, gainDB: smoothEQLowGainDB, sampleRate: sampleRate)
        eqLowBodyR.configurePeakingEQ(frequency: 245.0, q: 0.72, gainDB: smoothEQLowGainDB, sampleRate: sampleRate)
        eqCrispPeakL.configurePeakingEQ(frequency: 5_400.0, q: crispQ, gainDB: smoothEQCrispPeakDB, sampleRate: sampleRate)
        eqCrispPeakR.configurePeakingEQ(frequency: 5_400.0, q: crispQ, gainDB: smoothEQCrispPeakDB, sampleRate: sampleRate)
    }

    // MARK: - Telemetry Snapshot Builder

    func makeMetricsPacket() -> SpectrumMetricsPacket {
        var packet = spectrumBank.makePacket()
        let rmsL = sqrtf(max(0.0, leftEnvSq))
        let rmsR = sqrtf(max(0.0, rightEnvSq))
        packet.leftLevel = rmsL < 0.00004 ? 0.0 : min(1.0, powf(rmsL * 3.4, 0.68))
        packet.rightLevel = rmsR < 0.00004 ? 0.0 : min(1.0, powf(rmsR * 3.4, 0.68))
        packet.activePan = min(max(activePan * smoothBinauralWidth, -1.0), 1.0)
        return packet
    }

    @inline(__always)
    private func decayPerSample(seconds: Float) -> Float {
        let clampedSec = max(seconds, 0.001)
        return expf(-6.907755 / (clampedSec * sampleRate))
    }

    @inline(__always)
    private func softLimit(_ x: Float) -> Float {
        guard x.isFinite else { return 0.0 }
        let ax = abs(x)
        if ax < 1e-18 { return 0.0 }
        let limited = x / (1.0 + 0.30 * ax)
        return min(max(limited, -0.95), 0.95)
    }
}

// MARK: - True Binaural Sub-Millisecond ITD + ILD Scatter-Add Stereo Ring Buffer (Zero Allocation)

/// Pure inline 64-sample fixed-capacity float ring buffer (zero Swift heap allocations).
fileprivate struct InlineRing64 {
    var s0: Float = 0; var s1: Float = 0; var s2: Float = 0; var s3: Float = 0
    var s4: Float = 0; var s5: Float = 0; var s6: Float = 0; var s7: Float = 0
    var s8: Float = 0; var s9: Float = 0; var s10: Float = 0; var s11: Float = 0
    var s12: Float = 0; var s13: Float = 0; var s14: Float = 0; var s15: Float = 0
    var s16: Float = 0; var s17: Float = 0; var s18: Float = 0; var s19: Float = 0
    var s20: Float = 0; var s21: Float = 0; var s22: Float = 0; var s23: Float = 0
    var s24: Float = 0; var s25: Float = 0; var s26: Float = 0; var s27: Float = 0
    var s28: Float = 0; var s29: Float = 0; var s30: Float = 0; var s31: Float = 0
    var s32: Float = 0; var s33: Float = 0; var s34: Float = 0; var s35: Float = 0
    var s36: Float = 0; var s37: Float = 0; var s38: Float = 0; var s39: Float = 0
    var s40: Float = 0; var s41: Float = 0; var s42: Float = 0; var s43: Float = 0
    var s44: Float = 0; var s45: Float = 0; var s46: Float = 0; var s47: Float = 0
    var s48: Float = 0; var s49: Float = 0; var s50: Float = 0; var s51: Float = 0
    var s52: Float = 0; var s53: Float = 0; var s54: Float = 0; var s55: Float = 0
    var s56: Float = 0; var s57: Float = 0; var s58: Float = 0; var s59: Float = 0
    var s60: Float = 0; var s61: Float = 0; var s62: Float = 0; var s63: Float = 0

    @inline(__always)
    func get(_ idx: Int) -> Float {
        switch idx & 63 {
        case 0: return s0; case 1: return s1; case 2: return s2; case 3: return s3
        case 4: return s4; case 5: return s5; case 6: return s6; case 7: return s7
        case 8: return s8; case 9: return s9; case 10: return s10; case 11: return s11
        case 12: return s12; case 13: return s13; case 14: return s14; case 15: return s15
        case 16: return s16; case 17: return s17; case 18: return s18; case 19: return s19
        case 20: return s20; case 21: return s21; case 22: return s22; case 23: return s23
        case 24: return s24; case 25: return s25; case 26: return s26; case 27: return s27
        case 28: return s28; case 29: return s29; case 30: return s30; case 31: return s31
        case 32: return s32; case 33: return s33; case 34: return s34; case 35: return s35
        case 36: return s36; case 37: return s37; case 38: return s38; case 39: return s39
        case 40: return s40; case 41: return s41; case 42: return s42; case 43: return s43
        case 44: return s44; case 45: return s45; case 46: return s46; case 47: return s47
        case 48: return s48; case 49: return s49; case 50: return s50; case 51: return s51
        case 52: return s52; case 53: return s53; case 54: return s54; case 55: return s55
        case 56: return s56; case 57: return s57; case 58: return s58; case 59: return s59
        case 60: return s60; case 61: return s61; case 62: return s62; default: return s63
        }
    }

    @inline(__always)
    mutating func set(_ idx: Int, _ val: Float) {
        switch idx & 63 {
        case 0: s0 = val; case 1: s1 = val; case 2: s2 = val; case 3: s3 = val
        case 4: s4 = val; case 5: s5 = val; case 6: s6 = val; case 7: s7 = val
        case 8: s8 = val; case 9: s9 = val; case 10: s10 = val; case 11: s11 = val
        case 12: s12 = val; case 13: s13 = val; case 14: s14 = val; case 15: s15 = val
        case 16: s16 = val; case 17: s17 = val; case 18: s18 = val; case 19: s19 = val
        case 20: s20 = val; case 21: s21 = val; case 22: s22 = val; case 23: s23 = val
        case 24: s24 = val; case 25: s25 = val; case 26: s26 = val; case 27: s27 = val
        case 28: s28 = val; case 29: s29 = val; case 30: s30 = val; case 31: s31 = val
        case 32: s32 = val; case 33: s33 = val; case 34: s34 = val; case 35: s35 = val
        case 36: s36 = val; case 37: s37 = val; case 38: s38 = val; case 39: s39 = val
        case 40: s40 = val; case 41: s41 = val; case 42: s42 = val; case 43: s43 = val
        case 44: s44 = val; case 45: s45 = val; case 46: s46 = val; case 47: s47 = val
        case 48: s48 = val; case 49: s49 = val; case 50: s50 = val; case 51: s51 = val
        case 52: s52 = val; case 53: s53 = val; case 54: s54 = val; case 55: s55 = val
        case 56: s56 = val; case 57: s57 = val; case 58: s58 = val; case 59: s59 = val
        case 60: s60 = val; case 61: s61 = val; case 62: s62 = val; default: s63 = val
        }
    }

    @inline(__always)
    mutating func add(_ idx: Int, _ delta: Float) {
        switch idx & 63 {
        case 0: s0 += delta; case 1: s1 += delta; case 2: s2 += delta; case 3: s3 += delta
        case 4: s4 += delta; case 5: s5 += delta; case 6: s6 += delta; case 7: s7 += delta
        case 8: s8 += delta; case 9: s9 += delta; case 10: s10 += delta; case 11: s11 += delta
        case 12: s12 += delta; case 13: s13 += delta; case 14: s14 += delta; case 15: s15 += delta
        case 16: s16 += delta; case 17: s17 += delta; case 18: s18 += delta; case 19: s19 += delta
        case 20: s20 += delta; case 21: s21 += delta; case 22: s22 += delta; case 23: s23 += delta
        case 24: s24 += delta; case 25: s25 += delta; case 26: s26 += delta; case 27: s27 += delta
        case 28: s28 += delta; case 29: s29 += delta; case 30: s30 += delta; case 31: s31 += delta
        case 32: s32 += delta; case 33: s33 += delta; case 34: s34 += delta; case 35: s35 += delta
        case 36: s36 += delta; case 37: s37 += delta; case 38: s38 += delta; case 39: s39 += delta
        case 40: s40 += delta; case 41: s41 += delta; case 42: s42 += delta; case 43: s43 += delta
        case 44: s44 += delta; case 45: s45 += delta; case 46: s46 += delta; case 47: s47 += delta
        case 48: s48 += delta; case 49: s49 += delta; case 50: s50 += delta; case 51: s51 += delta
        case 52: s52 += delta; case 53: s53 += delta; case 54: s54 += delta; case 55: s55 += delta
        case 56: s56 += delta; case 57: s57 += delta; case 58: s58 += delta; case 59: s59 += delta
        case 60: s60 += delta; case 61: s61 += delta; case 62: s62 += delta; default: s63 += delta
        }
    }
}

/// Simultaneous per-voice true binaural spatializer combining constant-power ILD + head-shadow attenuation
/// and exact sub-millisecond Interaural Time Delay (`ITD` up to 24 samples = 0.544 ms at 44.1 kHz).
fileprivate struct BinauralITDScatterRing64 {
    var left = InlineRing64()
    var right = InlineRing64()
    var cursor: Int = 0

    mutating func clear() {
        left = InlineRing64()
        right = InlineRing64()
        cursor = 0
    }

    @inline(__always)
    mutating func scatterAdd(sample: Float, rawPan: Float, binauralWidth: Float, itdScale: Float = 1.0) {
        if abs(sample) < 1e-12 { return }

        let effPan = min(max(rawPan * binauralWidth, -1.0), 1.0)
        // Constant-power ILD with realistic acoustic cross-head bleed (~0.06 at extreme ear proximity)
        let normPan = (effPan + 1.0) * 0.5
        let angle = normPan * (Float.pi * 0.5)
        let cpL = cosf(angle)
        let cpR = sinf(angle)
        let gainL = cpL * 0.94 + cpR * 0.06
        let gainR = cpR * 0.94 + cpL * 0.06

        // Real sub-millisecond ITD up to 24 samples (~0.544 ms standard, up to 30 samples in Close Whisper)
        let safeScale = min(max(itdScale, 0.75), 1.25)
        let maxITD = min(30, Int(24.0 * safeScale + 0.5))
        let itd = min(maxITD, Int(abs(effPan) * 24.0 * safeScale + 0.5))
        let delayL = effPan > 0.0 ? itd : 0
        let delayR = effPan < 0.0 ? itd : 0

        left.add(cursor + delayL, sample * gainL)
        right.add(cursor + delayR, sample * gainR)
    }

    @inline(__always)
    mutating func consumeCurrentStereoSample() -> (Float, Float) {
        let outL = left.get(cursor)
        let outR = right.get(cursor)
        left.set(cursor, 0.0)
        right.set(cursor, 0.0)
        cursor = (cursor + 1) & 63
        return (outL, outR)
    }
}

/// Inline comb filter delay line (64 samples) for realistic soap carving curl whisper harmonics.
fileprivate struct InlineCombDelay64 {
    var ring = InlineRing64()
    var cursor: Int = 0

    @inline(__always)
    mutating func process(_ x: Float, delaySamples: Int, feedback: Float) -> Float {
        let d = min(max(delaySamples, 4), 60)
        let delayed = ring.get(cursor - d)
        let y = x + delayed * feedback
        let clean = abs(y) < 1e-18 ? 0.0 : min(max(y, -2.0), 2.0)
        ring.set(cursor, clean)
        cursor = (cursor + 1) & 63
        return clean
    }
}

// MARK: - Inline Zero-Allocation 24-Band Real-Time Spectrogram Analyzer (80 Hz - 14 kHz)

fileprivate struct SpectrumBandDetector {
    var centerHz: Float
    var filter: BiquadFilter
    var envSq: Float = 0.0

    init(centerHz: Float, sampleRate: Float) {
        self.centerHz = centerHz
        var bp = BiquadFilter()
        bp.configureBandpass(frequency: centerHz, q: 2.5, sampleRate: sampleRate)
        self.filter = bp
    }

    @inline(__always)
    mutating func process(_ x: Float) {
        let y = filter.process(x)
        let sq = y * y
        let alpha: Float = sq > envSq ? 0.011 : 0.00085
        envSq += (sq - envSq) * alpha
        if envSq < 1e-12 { envSq = 0.0 }
    }

    @inline(__always)
    mutating func reset() {
        envSq = 0.0
        filter.z1 = 0.0
        filter.z2 = 0.0
    }

    @inline(__always)
    func normalizedLevel() -> Float {
        let rms = sqrtf(max(0.0, envSq))
        guard rms > 0.00004 else { return 0.0 }
        // Gentle perceptual gain weighting so airy high-frequency ASMR crackles glow visibly
        let freqBoost: Float = 1.0 + min(centerHz / 8_500.0, 1.35) * 0.85
        return min(1.0, powf(rms * 5.8 * freqBoost, 0.65))
    }
}

fileprivate struct SpectrumBank24 {
    var b0: SpectrumBandDetector; var b1: SpectrumBandDetector
    var b2: SpectrumBandDetector; var b3: SpectrumBandDetector
    var b4: SpectrumBandDetector; var b5: SpectrumBandDetector
    var b6: SpectrumBandDetector; var b7: SpectrumBandDetector
    var b8: SpectrumBandDetector; var b9: SpectrumBandDetector
    var b10: SpectrumBandDetector; var b11: SpectrumBandDetector
    var b12: SpectrumBandDetector; var b13: SpectrumBandDetector
    var b14: SpectrumBandDetector; var b15: SpectrumBandDetector
    var b16: SpectrumBandDetector; var b17: SpectrumBandDetector
    var b18: SpectrumBandDetector; var b19: SpectrumBandDetector
    var b20: SpectrumBandDetector; var b21: SpectrumBandDetector
    var b22: SpectrumBandDetector; var b23: SpectrumBandDetector

    init(sampleRate: Float) {
        // 24 logarithmically spaced center frequencies from 80 Hz to 14,000 Hz
        b0 = SpectrumBandDetector(centerHz: 80.0, sampleRate: sampleRate)
        b1 = SpectrumBandDetector(centerHz: 100.0, sampleRate: sampleRate)
        b2 = SpectrumBandDetector(centerHz: 125.0, sampleRate: sampleRate)
        b3 = SpectrumBandDetector(centerHz: 157.0, sampleRate: sampleRate)
        b4 = SpectrumBandDetector(centerHz: 196.0, sampleRate: sampleRate)
        b5 = SpectrumBandDetector(centerHz: 246.0, sampleRate: sampleRate)
        b6 = SpectrumBandDetector(centerHz: 308.0, sampleRate: sampleRate)
        b7 = SpectrumBandDetector(centerHz: 386.0, sampleRate: sampleRate)
        b8 = SpectrumBandDetector(centerHz: 483.0, sampleRate: sampleRate)
        b9 = SpectrumBandDetector(centerHz: 605.0, sampleRate: sampleRate)
        b10 = SpectrumBandDetector(centerHz: 758.0, sampleRate: sampleRate)
        b11 = SpectrumBandDetector(centerHz: 949.0, sampleRate: sampleRate)
        b12 = SpectrumBandDetector(centerHz: 1_189.0, sampleRate: sampleRate)
        b13 = SpectrumBandDetector(centerHz: 1_489.0, sampleRate: sampleRate)
        b14 = SpectrumBandDetector(centerHz: 1_865.0, sampleRate: sampleRate)
        b15 = SpectrumBandDetector(centerHz: 2_336.0, sampleRate: sampleRate)
        b16 = SpectrumBandDetector(centerHz: 2_926.0, sampleRate: sampleRate)
        b17 = SpectrumBandDetector(centerHz: 3_665.0, sampleRate: sampleRate)
        b18 = SpectrumBandDetector(centerHz: 4_590.0, sampleRate: sampleRate)
        b19 = SpectrumBandDetector(centerHz: 5_749.0, sampleRate: sampleRate)
        b20 = SpectrumBandDetector(centerHz: 7_201.0, sampleRate: sampleRate)
        b21 = SpectrumBandDetector(centerHz: 9_019.0, sampleRate: sampleRate)
        b22 = SpectrumBandDetector(centerHz: 11_297.0, sampleRate: sampleRate)
        b23 = SpectrumBandDetector(centerHz: 14_000.0, sampleRate: sampleRate)
    }

    @inline(__always)
    mutating func process(_ x: Float) {
        b0.process(x); b1.process(x); b2.process(x); b3.process(x)
        b4.process(x); b5.process(x); b6.process(x); b7.process(x)
        b8.process(x); b9.process(x); b10.process(x); b11.process(x)
        b12.process(x); b13.process(x); b14.process(x); b15.process(x)
        b16.process(x); b17.process(x); b18.process(x); b19.process(x)
        b20.process(x); b21.process(x); b22.process(x); b23.process(x)
    }

    mutating func reset() {
        b0.reset(); b1.reset(); b2.reset(); b3.reset()
        b4.reset(); b5.reset(); b6.reset(); b7.reset()
        b8.reset(); b9.reset(); b10.reset(); b11.reset()
        b12.reset(); b13.reset(); b14.reset(); b15.reset()
        b16.reset(); b17.reset(); b18.reset(); b19.reset()
        b20.reset(); b21.reset(); b22.reset(); b23.reset()
    }

    func makePacket() -> SpectrumMetricsPacket {
        var p = SpectrumMetricsPacket()
        p.b0 = b0.normalizedLevel(); p.b1 = b1.normalizedLevel()
        p.b2 = b2.normalizedLevel(); p.b3 = b3.normalizedLevel()
        p.b4 = b4.normalizedLevel(); p.b5 = b5.normalizedLevel()
        p.b6 = b6.normalizedLevel(); p.b7 = b7.normalizedLevel()
        p.b8 = b8.normalizedLevel(); p.b9 = b9.normalizedLevel()
        p.b10 = b10.normalizedLevel(); p.b11 = b11.normalizedLevel()
        p.b12 = b12.normalizedLevel(); p.b13 = b13.normalizedLevel()
        p.b14 = b14.normalizedLevel(); p.b15 = b15.normalizedLevel()
        p.b16 = b16.normalizedLevel(); p.b17 = b17.normalizedLevel()
        p.b18 = b18.normalizedLevel(); p.b19 = b19.normalizedLevel()
        p.b20 = b20.normalizedLevel(); p.b21 = b21.normalizedLevel()
        p.b22 = b22.normalizedLevel(); p.b23 = b23.normalizedLevel()

        var bestVal: Float = 0.012
        var bestHz: Float = 0.0
        func check(_ val: Float, _ hz: Float) {
            if val > bestVal {
                bestVal = val
                bestHz = hz
            }
        }
        check(p.b0, b0.centerHz); check(p.b1, b1.centerHz); check(p.b2, b2.centerHz); check(p.b3, b3.centerHz)
        check(p.b4, b4.centerHz); check(p.b5, b5.centerHz); check(p.b6, b6.centerHz); check(p.b7, b7.centerHz)
        check(p.b8, b8.centerHz); check(p.b9, b9.centerHz); check(p.b10, b10.centerHz); check(p.b11, b11.centerHz)
        check(p.b12, b12.centerHz); check(p.b13, b13.centerHz); check(p.b14, b14.centerHz); check(p.b15, b15.centerHz)
        check(p.b16, b16.centerHz); check(p.b17, b17.centerHz); check(p.b18, b18.centerHz); check(p.b19, b19.centerHz)
        check(p.b20, b20.centerHz); check(p.b21, b21.centerHz); check(p.b22, b22.centerHz); check(p.b23, b23.centerHz)

        p.peakFrequencyHz = bestHz
        return p
    }
}

// MARK: - Inline Zero-Allocation DSP Primitives

fileprivate struct Xorshift32 {
    var state: UInt32

    init(seed: UInt32) {
        self.state = seed == 0 ? 0x2468_ACE1 : seed
    }

    @inline(__always)
    mutating func nextUInt32() -> UInt32 {
        var x = state
        x ^= x << 13
        x ^= x >> 17
        x ^= x << 5
        state = x
        return x
    }

    @inline(__always)
    mutating func nextUnit() -> Float {
        Float(nextUInt32() & 0x00FF_FFFF) * (1.0 / 16_777_216.0)
    }

    @inline(__always)
    mutating func nextSigned() -> Float {
        nextUnit() * 2.0 - 1.0
    }
}

fileprivate struct PinkNoise3 {
    var b0: Float = 0.0
    var b1: Float = 0.0
    var b2: Float = 0.0

    @inline(__always)
    mutating func process(_ white: Float) -> Float {
        b0 = 0.99765 * b0 + white * 0.0990460
        b1 = 0.96300 * b1 + white * 0.2965164
        b2 = 0.57000 * b2 + white * 1.0526913
        return (b0 + b1 + b2 + white * 0.1848) * 0.22
    }
}

fileprivate struct DCBlocker {
    var prevX: Float = 0.0
    var prevY: Float = 0.0

    @inline(__always)
    mutating func process(_ x: Float) -> Float {
        let y = x - prevX + 0.995 * prevY
        prevX = x
        prevY = abs(y) < 1e-18 ? 0.0 : y
        return prevY
    }
}

/// Direct Form II Transposed 2-pole RBJ Audio EQ Cookbook biquad filter with strict stability clamps.
fileprivate struct BiquadFilter {
    var b0: Float = 1.0
    var b1: Float = 0.0
    var b2: Float = 0.0
    var a1: Float = 0.0
    var a2: Float = 0.0
    var z1: Float = 0.0
    var z2: Float = 0.0

    mutating func configureBandpass(frequency: Float, q: Float, sampleRate: Float) {
        let safeSR = max(sampleRate, 8_000.0)
        let f = min(max(frequency.isFinite ? frequency : 1_000.0, 25.0), safeSR * 0.44)
        let safeQ = min(max(q.isFinite ? q : 1.0, 0.35), 18.0)

        let omega = (2.0 * Float.pi * f) / safeSR
        let sinW = sinf(omega)
        let cosW = cosf(omega)
        let alpha = sinW / (2.0 * safeQ)
        let invA0 = 1.0 / (1.0 + alpha)

        b0 = alpha * invA0
        b1 = 0.0
        b2 = -alpha * invA0
        a1 = (-2.0 * cosW) * invA0
        a2 = (1.0 - alpha) * invA0
    }

    mutating func configureLowpass(frequency: Float, q: Float, sampleRate: Float) {
        let safeSR = max(sampleRate, 8_000.0)
        let f = min(max(frequency.isFinite ? frequency : 250.0, 25.0), safeSR * 0.44)
        let safeQ = min(max(q.isFinite ? q : 0.707, 0.35), 12.0)

        let omega = (2.0 * Float.pi * f) / safeSR
        let sinW = sinf(omega)
        let cosW = cosf(omega)
        let alpha = sinW / (2.0 * safeQ)
        let invA0 = 1.0 / (1.0 + alpha)

        let oneMinusCos = 1.0 - cosW
        b0 = (oneMinusCos * 0.5) * invA0
        b1 = oneMinusCos * invA0
        b2 = (oneMinusCos * 0.5) * invA0
        a1 = (-2.0 * cosW) * invA0
        a2 = (1.0 - alpha) * invA0
    }

    mutating func configureHighpass(frequency: Float, q: Float, sampleRate: Float) {
        let safeSR = max(sampleRate, 8_000.0)
        let f = min(max(frequency.isFinite ? frequency : 4_000.0, 40.0), safeSR * 0.44)
        let safeQ = min(max(q.isFinite ? q : 0.707, 0.35), 12.0)

        let omega = (2.0 * Float.pi * f) / safeSR
        let sinW = sinf(omega)
        let cosW = cosf(omega)
        let alpha = sinW / (2.0 * safeQ)
        let invA0 = 1.0 / (1.0 + alpha)

        let onePlusCos = 1.0 + cosW
        b0 = (onePlusCos * 0.5) * invA0
        b1 = -onePlusCos * invA0
        b2 = (onePlusCos * 0.5) * invA0
        a1 = (-2.0 * cosW) * invA0
        a2 = (1.0 - alpha) * invA0
    }

    mutating func configureHighShelf(frequency: Float, gainDB: Float, slope: Float, sampleRate: Float) {
        let safeSR = max(sampleRate, 8_000.0)
        let f = min(max(frequency.isFinite ? frequency : 4_000.0, 200.0), safeSR * 0.44)
        let safeGain = min(max(gainDB.isFinite ? gainDB : 0.0, -12.0), 12.0)
        if abs(safeGain) < 0.05 {
            b0 = 1.0; b1 = 0.0; b2 = 0.0; a1 = 0.0; a2 = 0.0
            return
        }
        let a = powf(10.0, safeGain * 0.025)
        let omega = (2.0 * Float.pi * f) / safeSR
        let sinW = sinf(omega)
        let cosW = cosf(omega)
        let safeSlope = min(max(slope, 0.25), 1.5)
        let alpha = (sinW * 0.5) * sqrtf(max(0.001, (a + 1.0 / a) * (1.0 / safeSlope - 1.0) + 2.0))
        let twoSqrtAAlpha = 2.0 * sqrtf(a) * alpha

        let a0 = (a + 1.0) - (a - 1.0) * cosW + twoSqrtAAlpha
        let invA0 = 1.0 / max(a0, 1e-6)

        b0 = (a * ((a + 1.0) + (a - 1.0) * cosW + twoSqrtAAlpha)) * invA0
        b1 = (-2.0 * a * ((a - 1.0) + (a + 1.0) * cosW)) * invA0
        b2 = (a * ((a + 1.0) + (a - 1.0) * cosW - twoSqrtAAlpha)) * invA0
        a1 = (2.0 * ((a - 1.0) - (a + 1.0) * cosW)) * invA0
        a2 = ((a + 1.0) - (a - 1.0) * cosW - twoSqrtAAlpha) * invA0
    }

    mutating func configurePeakingEQ(frequency: Float, q: Float, gainDB: Float, sampleRate: Float) {
        let safeSR = max(sampleRate, 8_000.0)
        let f = min(max(frequency.isFinite ? frequency : 8_000.0, 80.0), safeSR * 0.44)
        let safeGain = min(max(gainDB.isFinite ? gainDB : 0.0, -12.0), 12.0)
        if abs(safeGain) < 0.05 {
            b0 = 1.0; b1 = 0.0; b2 = 0.0; a1 = 0.0; a2 = 0.0
            return
        }
        let a = powf(10.0, safeGain * 0.025)
        let safeQ = min(max(q, 0.4), 10.0)
        let omega = (2.0 * Float.pi * f) / safeSR
        let sinW = sinf(omega)
        let cosW = cosf(omega)
        let alpha = sinW / (2.0 * safeQ)
        let invA0 = 1.0 / max(1.0 + alpha / a, 1e-6)

        b0 = (1.0 + alpha * a) * invA0
        b1 = (-2.0 * cosW) * invA0
        b2 = (1.0 - alpha * a) * invA0
        a1 = (-2.0 * cosW) * invA0
        a2 = (1.0 - alpha / a) * invA0
    }

    @inline(__always)
    mutating func process(_ x: Float) -> Float {
        let y = b0 * x + z1
        let nextZ1 = b1 * x - a1 * y + z2
        let nextZ2 = b2 * x - a2 * y
        z1 = abs(nextZ1) < 1e-18 ? 0.0 : nextZ1
        z2 = abs(nextZ2) < 1e-18 ? 0.0 : nextZ2
        return y.isFinite ? y : 0.0
    }
}

// MARK: - Inline Fixed-Capacity Voice Banks (Zero Heap Allocations)

/// 4-mode damped harmonic modal resonator + contact noise impulse (Crystal Ice, Porcelain, Hinoki, Chalk, Brass).
fileprivate struct ModalVoice {
    var active: Bool = false
    var delaySamples: Int = 0
    var pan: Float = 0.0

    var p1: Float = 0.0; var dp1: Float = 0.0; var e1: Float = 0.0; var d1: Float = 0.999
    var p2: Float = 0.0; var dp2: Float = 0.0; var e2: Float = 0.0; var d2: Float = 0.999
    var p3: Float = 0.0; var dp3: Float = 0.0; var e3: Float = 0.0; var d3: Float = 0.999
    var p4: Float = 0.0; var dp4: Float = 0.0; var e4: Float = 0.0; var d4: Float = 0.999

    var noiseEnv: Float = 0.0
    var noiseDecay: Float = 0.99

    static func make(
        f1: Float, a1: Float, d1: Float,
        f2: Float, a2: Float, d2: Float,
        f3: Float, a3: Float, d3: Float,
        f4: Float, a4: Float, d4: Float,
        noiseAmp: Float, noiseDecay: Float,
        pan: Float, delaySamples: Int,
        twoPiOverSR: Float
    ) -> ModalVoice {
        var v = ModalVoice()
        v.active = true
        v.delaySamples = max(0, delaySamples)
        v.pan = min(max(pan, -1.0), 1.0)
        v.dp1 = f1 * twoPiOverSR; v.e1 = a1; v.d1 = d1
        v.dp2 = f2 * twoPiOverSR; v.e2 = a2; v.d2 = d2
        v.dp3 = f3 * twoPiOverSR; v.e3 = a3; v.d3 = d3
        v.dp4 = f4 * twoPiOverSR; v.e4 = a4; v.d4 = d4
        v.noiseEnv = noiseAmp
        v.noiseDecay = noiseDecay
        return v
    }

    @inline(__always)
    mutating func processInto(
        whiteNoise: Float,
        width: Float,
        itdScale: Float = 1.0,
        ring: inout BinauralITDScatterRing64
    ) {
        guard active else { return }
        if delaySamples > 0 {
            delaySamples -= 1
            return
        }
        let s = sinf(p1) * e1 + sinf(p2) * e2 + sinf(p3) * e3 + sinf(p4) * e4 + whiteNoise * noiseEnv
        p1 += dp1; p2 += dp2; p3 += dp3; p4 += dp4
        e1 *= d1; e2 *= d2; e3 *= d3; e4 *= d4
        noiseEnv *= noiseDecay
        if (e1 + e2 + e3 + e4 + noiseEnv) < 0.0002 {
            active = false
        }
        ring.scatterAdd(sample: s, rawPan: pan, binauralWidth: width, itdScale: itdScale)
    }
}

fileprivate struct ModalVoiceBank12 {
    var v0 = ModalVoice(); var v1 = ModalVoice(); var v2 = ModalVoice(); var v3 = ModalVoice()
    var v4 = ModalVoice(); var v5 = ModalVoice(); var v6 = ModalVoice(); var v7 = ModalVoice()
    var v8 = ModalVoice(); var v9 = ModalVoice(); var v10 = ModalVoice(); var v11 = ModalVoice()
    var nextSlot: Int = 0

    mutating func spawn(_ voice: ModalVoice) {
        if !v0.active { v0 = voice; return }
        if !v1.active { v1 = voice; return }
        if !v2.active { v2 = voice; return }
        if !v3.active { v3 = voice; return }
        if !v4.active { v4 = voice; return }
        if !v5.active { v5 = voice; return }
        if !v6.active { v6 = voice; return }
        if !v7.active { v7 = voice; return }
        if !v8.active { v8 = voice; return }
        if !v9.active { v9 = voice; return }
        if !v10.active { v10 = voice; return }
        if !v11.active { v11 = voice; return }

        switch nextSlot % 12 {
        case 0: v0 = voice; case 1: v1 = voice; case 2: v2 = voice; case 3: v3 = voice
        case 4: v4 = voice; case 5: v5 = voice; case 6: v6 = voice; case 7: v7 = voice
        case 8: v8 = voice; case 9: v9 = voice; case 10: v10 = voice; default: v11 = voice
        }
        nextSlot &+= 1
    }

    @inline(__always)
    mutating func processIntoBinauralRing(
        whiteNoise: Float,
        width: Float,
        itdScale: Float = 1.0,
        ring: inout BinauralITDScatterRing64
    ) {
        v0.processInto(whiteNoise: whiteNoise, width: width, itdScale: itdScale, ring: &ring)
        v1.processInto(whiteNoise: whiteNoise, width: width, itdScale: itdScale, ring: &ring)
        v2.processInto(whiteNoise: whiteNoise, width: width, itdScale: itdScale, ring: &ring)
        v3.processInto(whiteNoise: whiteNoise, width: width, itdScale: itdScale, ring: &ring)
        v4.processInto(whiteNoise: whiteNoise, width: width, itdScale: itdScale, ring: &ring)
        v5.processInto(whiteNoise: whiteNoise, width: width, itdScale: itdScale, ring: &ring)
        v6.processInto(whiteNoise: whiteNoise, width: width, itdScale: itdScale, ring: &ring)
        v7.processInto(whiteNoise: whiteNoise, width: width, itdScale: itdScale, ring: &ring)
        v8.processInto(whiteNoise: whiteNoise, width: width, itdScale: itdScale, ring: &ring)
        v9.processInto(whiteNoise: whiteNoise, width: width, itdScale: itdScale, ring: &ring)
        v10.processInto(whiteNoise: whiteNoise, width: width, itdScale: itdScale, ring: &ring)
        v11.processInto(whiteNoise: whiteNoise, width: width, itdScale: itdScale, ring: &ring)
    }
}

/// Swept nonlinear fracture / crunch / squelch / crust / dust burst voice.
fileprivate struct FractureBurstVoice {
    var active: Bool = false
    var delaySamples: Int = 0
    var env: Float = 0.0
    var decay: Float = 0.995
    var brittleness: Float = 0.75
    var pan: Float = 0.0

    var currentFreq: Float = 2_000.0
    var targetFreq: Float = 4_000.0
    var q: Float = 2.0
    var sampleRate: Float = 44_100.0
    var updateCounter: UInt8 = 0
    var filter = BiquadFilter()

    static func make(
        startFreq: Float,
        endFreq: Float,
        q: Float,
        amplitude: Float,
        decayPerSample: Float,
        brittleness: Float,
        pan: Float,
        delaySamples: Int,
        sampleRate: Float
    ) -> FractureBurstVoice {
        var v = FractureBurstVoice()
        v.active = true
        v.delaySamples = max(0, delaySamples)
        v.env = amplitude
        v.decay = decayPerSample
        v.brittleness = min(max(brittleness, 0.0), 1.0)
        v.pan = min(max(pan, -1.0), 1.0)
        v.currentFreq = startFreq
        v.targetFreq = endFreq
        v.q = q
        v.sampleRate = sampleRate
        v.filter.configureBandpass(frequency: startFreq, q: q, sampleRate: sampleRate)
        return v
    }

    @inline(__always)
    mutating func processInto(
        whiteNoise: Float,
        width: Float,
        itdScale: Float = 1.0,
        ring: inout BinauralITDScatterRing64
    ) {
        guard active else { return }
        if delaySamples > 0 {
            delaySamples -= 1
            return
        }

        updateCounter &+= 1
        if (updateCounter & 15) == 0 && abs(targetFreq - currentFreq) > 12.0 {
            currentFreq += (targetFreq - currentFreq) * 0.085
            filter.configureBandpass(frequency: currentFreq, q: q, sampleRate: sampleRate)
        }

        // Nonlinear brittle snap shaping: cubic peak sharpening emphasizes glassy micro-transients
        let sign: Float = whiteNoise >= 0.0 ? 1.0 : -1.0
        let signedSq = whiteNoise * whiteNoise * sign
        let shaped = whiteNoise * (1.0 - brittleness * 0.45) + signedSq * (brittleness * 1.45)
        let sample = filter.process(shaped * env)

        env *= decay
        if env < 0.0003 {
            active = false
        }
        ring.scatterAdd(sample: sample, rawPan: pan, binauralWidth: width, itdScale: itdScale)
    }
}

fileprivate struct FractureBurstBank12 {
    var b0 = FractureBurstVoice(); var b1 = FractureBurstVoice(); var b2 = FractureBurstVoice(); var b3 = FractureBurstVoice()
    var b4 = FractureBurstVoice(); var b5 = FractureBurstVoice(); var b6 = FractureBurstVoice(); var b7 = FractureBurstVoice()
    var b8 = FractureBurstVoice(); var b9 = FractureBurstVoice(); var b10 = FractureBurstVoice(); var b11 = FractureBurstVoice()
    var nextSlot: Int = 0

    mutating func spawn(_ voice: FractureBurstVoice) {
        if !b0.active { b0 = voice; return }
        if !b1.active { b1 = voice; return }
        if !b2.active { b2 = voice; return }
        if !b3.active { b3 = voice; return }
        if !b4.active { b4 = voice; return }
        if !b5.active { b5 = voice; return }
        if !b6.active { b6 = voice; return }
        if !b7.active { b7 = voice; return }
        if !b8.active { b8 = voice; return }
        if !b9.active { b9 = voice; return }
        if !b10.active { b10 = voice; return }
        if !b11.active { b11 = voice; return }

        switch nextSlot % 12 {
        case 0: b0 = voice; case 1: b1 = voice; case 2: b2 = voice; case 3: b3 = voice
        case 4: b4 = voice; case 5: b5 = voice; case 6: b6 = voice; case 7: b7 = voice
        case 8: b8 = voice; case 9: b9 = voice; case 10: b10 = voice; default: b11 = voice
        }
        nextSlot &+= 1
    }

    @inline(__always)
    mutating func processIntoBinauralRing(
        whiteNoise: Float,
        width: Float,
        itdScale: Float = 1.0,
        ring: inout BinauralITDScatterRing64
    ) {
        b0.processInto(whiteNoise: whiteNoise, width: width, itdScale: itdScale, ring: &ring)
        b1.processInto(whiteNoise: whiteNoise, width: width, itdScale: itdScale, ring: &ring)
        b2.processInto(whiteNoise: whiteNoise, width: width, itdScale: itdScale, ring: &ring)
        b3.processInto(whiteNoise: whiteNoise, width: width, itdScale: itdScale, ring: &ring)
        b4.processInto(whiteNoise: whiteNoise, width: width, itdScale: itdScale, ring: &ring)
        b5.processInto(whiteNoise: whiteNoise, width: width, itdScale: itdScale, ring: &ring)
        b6.processInto(whiteNoise: whiteNoise, width: width, itdScale: itdScale, ring: &ring)
        b7.processInto(whiteNoise: whiteNoise, width: width, itdScale: itdScale, ring: &ring)
        b8.processInto(whiteNoise: whiteNoise, width: width, itdScale: itdScale, ring: &ring)
        b9.processInto(whiteNoise: whiteNoise, width: width, itdScale: itdScale, ring: &ring)
        b10.processInto(whiteNoise: whiteNoise, width: width, itdScale: itdScale, ring: &ring)
        b11.processInto(whiteNoise: whiteNoise, width: width, itdScale: itdScale, ring: &ring)
    }
}

/// Pitch-swept damped membrane pop voice (Bubble Wrap 180Hz -> 950Hz in 6ms, Floral Foam micro-pops, Frozen Grape pulp).
fileprivate struct MembranePopVoice {
    var active: Bool = false
    var delaySamples: Int = 0
    var phase: Float = 0.0
    var currentFreq: Float = 180.0
    var freqStep: Float = 0.0
    var sampleIdx: Int = 0
    var durationSamples: Int = 264
    var invDuration: Float = 1.0 / 264.0
    var amplitude: Float = 0.5
    var clickEnv: Float = 0.0
    var pan: Float = 0.0
    var twoPiOverSR: Float = 0.00014247586

    static func make(
        startFreq: Float,
        endFreq: Float,
        amplitude: Float,
        durationSamples: Int,
        clickAmp: Float,
        pan: Float,
        delaySamples: Int,
        twoPiOverSR: Float
    ) -> MembranePopVoice {
        let dur = max(durationSamples, 48)
        var v = MembranePopVoice()
        v.active = true
        v.delaySamples = max(0, delaySamples)
        v.currentFreq = startFreq
        v.freqStep = (endFreq - startFreq) / Float(dur)
        v.durationSamples = dur
        v.invDuration = 1.0 / Float(dur)
        v.amplitude = amplitude
        v.clickEnv = clickAmp
        v.pan = min(max(pan, -1.0), 1.0)
        v.twoPiOverSR = twoPiOverSR
        return v
    }

    @inline(__always)
    mutating func processInto(
        whiteNoise: Float,
        width: Float,
        itdScale: Float = 1.0,
        ring: inout BinauralITDScatterRing64
    ) {
        guard active else { return }
        if delaySamples > 0 {
            delaySamples -= 1
            return
        }
        let t = Float(sampleIdx) * invDuration
        // Fast punchy membrane attack + damped release
        let env = sinf(min(t * Float.pi, Float.pi)) * (1.0 - t * 0.45) * amplitude
        let sample = sinf(phase) * env + whiteNoise * clickEnv
        phase += currentFreq * twoPiOverSR
        currentFreq += freqStep
        clickEnv *= 0.915
        sampleIdx += 1
        if sampleIdx >= durationSamples {
            active = false
        }
        ring.scatterAdd(sample: sample, rawPan: pan, binauralWidth: width, itdScale: itdScale)
    }
}

fileprivate struct MembranePopBank10 {
    var p0 = MembranePopVoice(); var p1 = MembranePopVoice(); var p2 = MembranePopVoice(); var p3 = MembranePopVoice()
    var p4 = MembranePopVoice(); var p5 = MembranePopVoice(); var p6 = MembranePopVoice(); var p7 = MembranePopVoice()
    var p8 = MembranePopVoice(); var p9 = MembranePopVoice()
    var nextSlot: Int = 0

    mutating func spawn(_ voice: MembranePopVoice) {
        if !p0.active { p0 = voice; return }
        if !p1.active { p1 = voice; return }
        if !p2.active { p2 = voice; return }
        if !p3.active { p3 = voice; return }
        if !p4.active { p4 = voice; return }
        if !p5.active { p5 = voice; return }
        if !p6.active { p6 = voice; return }
        if !p7.active { p7 = voice; return }
        if !p8.active { p8 = voice; return }
        if !p9.active { p9 = voice; return }

        switch nextSlot % 10 {
        case 0: p0 = voice; case 1: p1 = voice; case 2: p2 = voice; case 3: p3 = voice
        case 4: p4 = voice; case 5: p5 = voice; case 6: p6 = voice; case 7: p7 = voice
        case 8: p8 = voice; default: p9 = voice
        }
        nextSlot &+= 1
    }

    @inline(__always)
    mutating func processIntoBinauralRing(
        whiteNoise: Float,
        width: Float,
        itdScale: Float = 1.0,
        ring: inout BinauralITDScatterRing64
    ) {
        p0.processInto(whiteNoise: whiteNoise, width: width, itdScale: itdScale, ring: &ring)
        p1.processInto(whiteNoise: whiteNoise, width: width, itdScale: itdScale, ring: &ring)
        p2.processInto(whiteNoise: whiteNoise, width: width, itdScale: itdScale, ring: &ring)
        p3.processInto(whiteNoise: whiteNoise, width: width, itdScale: itdScale, ring: &ring)
        p4.processInto(whiteNoise: whiteNoise, width: width, itdScale: itdScale, ring: &ring)
        p5.processInto(whiteNoise: whiteNoise, width: width, itdScale: itdScale, ring: &ring)
        p6.processInto(whiteNoise: whiteNoise, width: width, itdScale: itdScale, ring: &ring)
        p7.processInto(whiteNoise: whiteNoise, width: width, itdScale: itdScale, ring: &ring)
        p8.processInto(whiteNoise: whiteNoise, width: width, itdScale: itdScale, ring: &ring)
        p9.processInto(whiteNoise: whiteNoise, width: width, itdScale: itdScale, ring: &ring)
    }
}
