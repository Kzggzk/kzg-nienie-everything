import Combine
import Foundation
import SwiftUI
import WidgetKit

// MARK: - Unified Sheet Router Enum

public enum ActiveNieNieSheet: String, Identifiable, Hashable, Sendable {
    case specimenVault
    case studioPicker
    case audioGraphicsSettings
    case crushSummary
    case exportCard
    case historyJar
    case achievements
    case vaultPaywall
    case changelog

    public var id: String { rawValue }
}

// MARK: - Swift 6 Strict-Concurrency Resource Boxes

private final class ViewModelTaskBox: @unchecked Sendable {
    private let lock = NSLock()
    private var task: Task<Void, Never>?

    func replace(with newTask: Task<Void, Never>?) {
        lock.lock()
        let previous = task
        task = newTask
        lock.unlock()
        previous?.cancel()
    }

    func cancel() {
        replace(with: nil)
    }

    var isActive: Bool {
        lock.lock()
        let active = task != nil && (task?.isCancelled == false)
        lock.unlock()
        return active
    }
}

private final class ThermalObserverBox: @unchecked Sendable {
    private let lock = NSLock()
    private var token: NSObjectProtocol?

    func store(_ newToken: NSObjectProtocol) {
        lock.lock()
        let old = token
        token = newToken
        lock.unlock()
        if let old {
            NotificationCenter.default.removeObserver(old)
        }
    }

    func remove() {
        lock.lock()
        let old = token
        token = nil
        lock.unlock()
        if let old {
            NotificationCenter.default.removeObserver(old)
        }
    }
}

// MARK: - Main Application ViewModel

@MainActor
public final class NieNieViewModel: ObservableObject {

    // MARK: - Published State

    @Published public var session: TactileSessionState
    @Published public var selectedSpecimen: ASMRSpecimen
    @Published public var activeTool: TactileTool
    @Published public var studio: StudioEnvironment
    @Published public var qualityTier: GraphicsQualityTier
    @Published public var language: NieNieLanguage
    @Published public var themeMode: NieNieThemeMode
    @Published public var audioSettings: NieNieAudioSettings
    @Published public var eqPreset: BinauralEQPreset
    @Published public var endlessFlowEnabled: Bool
    @Published public var activePlaylist: ASMRPlaylistPreset?
    @Published public var playlistCursorIndex: Int
    @Published public var vaultSearchQuery: String
    @Published public var initialVaultFilterRaw: String
    @Published public var hapticsEnabled: Bool
    @Published public var slowMoOnShatter: Bool
    @Published public var showSpectrogram: Bool
    @Published public var entitlements: NieNieVaultEntitlements
    @Published public var crushRecords: [CompletedCrushRecord]
    @Published public var achievements: [NieNieAchievementProgress]
    @Published public var spectrum: ASMRSpectrumSnapshot
    @Published public var activeSheet: ActiveNieNieSheet?
    @Published public var paywallTargetSpecimen: ASMRSpecimen?
    @Published public var latestRecord: CompletedCrushRecord?
    @Published public var toastBanner: String?
    @Published public var isThermalThrottled: Bool
    @Published public var isScenePaused: Bool
    @Published public var isInteracting: Bool
    @Published public var isAudioRunning: Bool
    @Published public var isStoreBusy: Bool
    @Published public var storeErrorMessage: String?
    @Published public var changelog: [NieNieChangelogEntry]
    @Published public var burstCounter: Int
    @Published public var lastImpulseKindRaw: String
    @Published public var lastImpulseIntensity: Double

    // MARK: - Core Services

    public let audioEngine: BinauralASMREngine
    public let storeManager: NieNieStoreManager

    // MARK: - Private Runtime & Governance State

    private let storageDirectory: URL?
    private let enableHardwareAudio: Bool
    private let isUITesting: Bool

    private let simulationTaskBox = ViewModelTaskBox()
    private let sheetSettleTaskBox = ViewModelTaskBox()
    private let toastTaskBox = ViewModelTaskBox()
    private let binauralPreviewTaskBox = ViewModelTaskBox()
    private let endlessFlowTaskBox = ViewModelTaskBox()
    private let thermalObserverBox = ThermalObserverBox()

    private var isSheetHostMounted: Bool = false
    private var pendingSheetAfterMountOrDismiss: ActiveNieNieSheet?
    private var isDismissSettling: Bool = false
    private var hasStartedStoreListener: Bool = false
    private var hasCommittedCurrentSession: Bool = false
    private var hasSeededUITestProgress: Bool = false
    private var hasSeededUITestSpectrum: Bool = false
    private var hasCompletedOnboarding: Bool = false
    private var storeChangeCancellable: AnyCancellable?

    // MARK: - Initialization (Zero Disk Writes, Zero Hardware Audio, Zero StoreKit Network Calls)

    public init(
        storageDirectory: URL? = nil,
        enableHardwareAudio: Bool = true,
        isUITesting: Bool = false
    ) {
        self.storageDirectory = storageDirectory
        self.enableHardwareAudio = enableHardwareAudio
        self.isUITesting = isUITesting

        // Strictly read-only loaders (never write files or touch UserDefaults during init).
        let loadedPrefs = NieNiePersistence.loadPreferences(from: storageDirectory)
        let loadedAudio = NieNiePersistence.loadAudioSettings(from: storageDirectory)
        let loadedEntitlements = NieNiePersistence.loadEntitlements(from: storageDirectory)
        let loadedRecords = NieNiePersistence.loadCrushRecords(from: storageDirectory)
        let loadedAchievements = NieNiePersistence.loadAchievements(from: storageDirectory)

        let candidateSpecimen = NieNieCatalog.resolvedSpecimen(id: loadedPrefs.selectedSpecimenID)
        let resolvedSpecimen: ASMRSpecimen
        if NieNieCatalog.isSpecimenUnlocked(candidateSpecimen, entitlements: loadedEntitlements) {
            resolvedSpecimen = candidateSpecimen
        } else {
            resolvedSpecimen = NieNieCatalog.defaultSpecimen
        }

        let initialTool = resolvedSpecimen.primaryTool
        let initialThermal = ProcessInfo.processInfo.thermalState
        let thermalThrottled = (initialThermal == .serious || initialThermal == .critical)

        self.selectedSpecimen = resolvedSpecimen
        self.activeTool = initialTool
        self.session = TactileSessionState.fresh(for: resolvedSpecimen, tool: initialTool)
        self.studio = loadedPrefs.studio
        self.qualityTier = loadedPrefs.qualityTier
        self.language = loadedPrefs.language
        self.themeMode = loadedPrefs.themeMode
        self.audioSettings = loadedAudio
        self.eqPreset = .standardMacro
        self.endlessFlowEnabled = false
        self.activePlaylist = nil
        self.playlistCursorIndex = 0
        self.vaultSearchQuery = ""
        self.initialVaultFilterRaw = "all"
        self.hapticsEnabled = loadedPrefs.hapticsEnabled
        self.slowMoOnShatter = loadedPrefs.slowMoOnShatter
        self.showSpectrogram = loadedPrefs.showSpectrogram
        self.entitlements = loadedEntitlements
        self.crushRecords = loadedRecords
        self.achievements = loadedAchievements
        self.spectrum = ASMRSpectrumSnapshot(isMuted: loadedAudio.muted)
        self.activeSheet = nil
        self.paywallTargetSpecimen = nil
        self.latestRecord = loadedRecords.first
        self.toastBanner = nil
        self.isThermalThrottled = thermalThrottled
        self.isScenePaused = false
        self.isInteracting = false
        self.isAudioRunning = false
        self.isStoreBusy = false
        self.storeErrorMessage = nil
        self.changelog = NieNieCatalog.defaultChangelog()
        self.burstCounter = 0
        self.lastImpulseKindRaw = ""
        self.lastImpulseIntensity = 0.0
        self.hasCompletedOnboarding = loadedPrefs.hasCompletedOnboarding

        // autoStart: false ensures zero hardware AVAudioSession/AVAudioEngine activation in init().
        self.audioEngine = BinauralASMREngine(
            initialStudio: loadedPrefs.studio,
            initialSettings: loadedAudio,
            autoStart: false,
            allowHardwareOutput: enableHardwareAudio && (isUITesting == false)
        )
        // Zero StoreKit network requests in init().
        self.storeManager = NieNieStoreManager()

        self.storeChangeCancellable = self.storeManager.objectWillChange.sink { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.objectWillChange.send()
            }
        }

        let token = NotificationCenter.default.addObserver(
            forName: ProcessInfo.thermalStateDidChangeNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.refreshThermalState()
            }
        }
        self.thermalObserverBox.store(token)
    }

    deinit {
        simulationTaskBox.cancel()
        sheetSettleTaskBox.cancel()
        toastTaskBox.cancel()
        binauralPreviewTaskBox.cancel()
        endlessFlowTaskBox.cancel()
        thermalObserverBox.remove()
    }

    // MARK: - Computed Properties

    public var totalCrushes: Int {
        max(crushRecords.count, entitlements.totalSpecimensCrushed)
    }

    public var bestComboEver: Int {
        let recordMax = crushRecords.reduce(0) { max($0, $1.comboPeak) }
        return max(entitlements.bestComboEver, recordMax)
    }

    public var unlockedCount: Int {
        NieNieCatalog.unlockedCount(entitlements: entitlements)
    }

    public var freeCount: Int {
        NieNieCatalog.freeSpecimens.count
    }

    public var premiumCount: Int {
        NieNieCatalog.premiumSpecimens.count
    }

    public var streakDays: Int {
        NieNiePersistence.calculateCrushStreakDays(records: crushRecords)
    }

    public var isCurrentSpecimenUnlocked: Bool {
        isSpecimenUnlocked(selectedSpecimen)
    }

    public var isInTrialPreview: Bool {
        session.isTrialPreviewActive
    }

    public var trialSecondsRemaining: Double? {
        session.trialSecondsRemaining
    }

    public var effectiveQualityTier: GraphicsQualityTier {
        isThermalThrottled ? .eco30 : qualityTier
    }

    // MARK: - Scene Snapshot, Simulation Loop & Lifecycle

    public func makeSceneSnapshot(isDarkTheme: Bool) -> NieNieSceneStateSnapshot {
        let jarHexes = Array(crushRecords.prefix(24)).map { record in
            NieNieCatalog.resolvedSpecimen(id: record.specimenID).primaryHex
        }
        let slowMoFactor: Double = (slowMoOnShatter && session.isSlowMoActive) ? 0.35 : 1.0

        return NieNieSceneStateSnapshot(
            specimen: selectedSpecimen,
            activeTool: activeTool,
            studio: studio,
            qualityTier: effectiveQualityTier,
            isDarkTheme: isDarkTheme,
            stressFraction: session.stressFraction,
            fractureProgress: session.fractureProgress,
            crackCount: session.crackCount,
            slicesCompleted: session.slicesCompleted,
            shavingsCurled: session.shavingsCurled,
            cellsPopped: session.cellsPopped,
            totalCells: session.totalCells,
            poppedMask: session.poppedMask,
            isDestroyed: session.isDestroyed,
            fingerX: session.lastFingerX,
            fingerY: session.lastFingerY,
            isInteracting: isInteracting,
            slowMoFactor: slowMoFactor,
            burstCounter: burstCounter,
            lastImpulseKindRaw: lastImpulseKindRaw,
            lastImpulseIntensity: lastImpulseIntensity,
            completedJarCount: totalCrushes,
            jarSpecimenHexes: jarHexes
        )
    }

    public func startLoopIfNeeded() {
        guard isScenePaused == false else { return }

        if hasStartedStoreListener == false, isUITesting == false, storageDirectory == nil {
            hasStartedStoreListener = true
            storeManager.startTransactionListener { [weak self] productID in
                self?.applyVerifiedPurchaseEntitlement(productID: productID, showToast: false)
            }
        }

        guard simulationTaskBox.isActive == false else { return }

        let task = Task { @MainActor [weak self] in
            var lastUptime = ProcessInfo.processInfo.systemUptime
            while Task.isCancelled == false {
                try? await Task.sleep(nanoseconds: 33_333_333)
                guard Task.isCancelled == false, let self else { break }
                let now = ProcessInfo.processInfo.systemUptime
                let rawDelta = now - lastUptime
                lastUptime = now
                if self.isScenePaused == false {
                    let clampedDT = TactilePhysicsEngine.clamped(rawDelta, min: 0.008, max: 0.10, fallback: 0.033)
                    self.stepSimulationTick(dt: clampedDT)
                }
            }
        }
        simulationTaskBox.replace(with: task)
    }

    public func stopLoop() {
        simulationTaskBox.cancel()
    }

    public func stepSimulationTick(dt: Double) {
        guard dt.isFinite, dt > 0.0 else { return }

        // Sub-step large test deltas cleanly while remaining bounded and deterministic.
        var remainingDT = min(dt, 6.0)
        while remainingDT > 0.0001 {
            let chunk = min(remainingDT, 0.20)
            remainingDT -= chunk
            stepSinglePhysicsChunk(dt: chunk)
        }

        // Update spectrogram telemetry.
        if audioSettings.muted {
            if spectrum.isMuted == false || spectrum.leftLevel > 0.0 || spectrum.rightLevel > 0.0 {
                spectrum = ASMRSpectrumSnapshot(isMuted: true)
            }
        } else if audioEngine.isRunning {
            spectrum = audioEngine.currentSpectrumSnapshot()
        } else if hasSeededUITestSpectrum == false {
            decaySyntheticSpectrum(dt: min(dt, 1.0))
        }

        isAudioRunning = audioEngine.isRunning
    }

    private func stepSinglePhysicsChunk(dt: Double) {
        let wasTrialExpired = session.isTrialExpired

        // While finger is pressed during Pinch & Crush, build realistic fracture tension organically.
        if isInteracting,
           activeTool == .pinchCrush,
           session.isDestroyed == false,
           session.isTrialExpired == false {
            let result = TactilePhysicsEngine.applyPinchForce(
                state: session,
                pressureDelta: dt * 0.48,
                fingerX: session.lastFingerX,
                fingerY: session.lastFingerY,
                specimen: selectedSpecimen
            )
            applyPhysicsResult(result)
        }

        if (isUITesting && hasSeededUITestProgress && isInteracting == false) == false {
            session = TactilePhysicsEngine.stepFrame(
                state: session,
                dt: dt,
                specimen: selectedSpecimen
            )
        }

        // Handle 5s Pro Trial preview expiration gracefully.
        if session.isTrialPreviewActive, wasTrialExpired == false, session.isTrialExpired {
            isInteracting = false
            audioEngine.stopContinuousFriction()
            showToast(NieNieL10n.HUD.trialEnded(language))
            presentPaywall(for: selectedSpecimen)
        }
    }

    public func handleScenePhase(_ phase: ScenePhase) {
        switch phase {
        case .active:
            isScenePaused = false
            refreshThermalState()
            if hapticsEnabled, isUITesting == false {
                NieNieHapticsEngine.shared.warmUpIfSupported()
            }
            if enableHardwareAudio, isUITesting == false {
                audioEngine.resumeIfNeeded()
                isAudioRunning = audioEngine.isRunning
            }
            startLoopIfNeeded()
        case .inactive:
            isInteracting = false
            audioEngine.stopContinuousFriction()
            if isUITesting == false {
                NieNieHapticsEngine.shared.pauseForBackground()
            }
        case .background:
            isInteracting = false
            isScenePaused = true
            endlessFlowTaskBox.cancel()
            stopLoop()
            audioEngine.stopContinuousFriction()
            audioEngine.pauseForBackground()
            isAudioRunning = false
            if isUITesting == false {
                NieNieHapticsEngine.shared.pauseForBackground()
            }
        @unknown default:
            break
        }
    }

    public func handleLaunchArguments(_ args: [String]) {
        guard args.isEmpty == false else { return }

        var requestedSpecimenID: String?
        var requestedToolRaw: String?
        var requestedProgress: String?
        var requestedSheet: String?
        var requestedPlaylistRaw: String?
        var requestedEQ: BinauralEQPreset?
        var shouldSeedHistory = false
        var shouldUnlockAll = false

        for arg in args {
            if arg == "--uitest-seed-history" {
                shouldSeedHistory = true
            } else if arg == "--uitest-unlock-all" {
                shouldUnlockAll = true
            } else if arg == "--uitest-endless" {
                endlessFlowEnabled = true
            } else if arg.hasPrefix("--uitest-lang=") {
                let value = String(arg.dropFirst("--uitest-lang=".count)).lowercased()
                if value == "zh" || value == "zh-hans" || value == "zh_cn" {
                    language = .zhHans
                } else if value == "en" || value == "en-us" {
                    language = .en
                }
            } else if arg.hasPrefix("--uitest-theme=") {
                let value = String(arg.dropFirst("--uitest-theme=".count)).lowercased()
                switch value {
                case "light":
                    themeMode = .light
                case "dark":
                    themeMode = .dark
                case "system":
                    themeMode = .system
                default:
                    break
                }
            } else if arg.hasPrefix("--uitest-studio=") {
                let value = String(arg.dropFirst("--uitest-studio=".count))
                if let parsedStudio = StudioEnvironment(rawValue: value) {
                    studio = parsedStudio
                    audioEngine.setStudio(parsedStudio)
                }
            } else if arg.hasPrefix("--uitest-eq=") {
                let value = String(arg.dropFirst("--uitest-eq=".count))
                if let parsedEQ = BinauralEQPreset(rawValue: value)
                    ?? BinauralEQPreset.allCases.first(where: { $0.rawValue.lowercased() == value.lowercased() }) {
                    requestedEQ = parsedEQ
                    eqPreset = parsedEQ
                    audioEngine.setEQPreset(parsedEQ)
                }
            } else if arg.hasPrefix("--uitest-playlist=") {
                requestedPlaylistRaw = String(arg.dropFirst("--uitest-playlist=".count))
            } else if arg.hasPrefix("--uitest-vault-filter=") {
                let value = String(arg.dropFirst("--uitest-vault-filter=".count)).lowercased()
                if value == "all" || value == "free" || value == "pro"
                    || SpecimenFamily.allCases.contains(where: { $0.rawValue.lowercased() == value }) {
                    initialVaultFilterRaw = value
                }
            } else if arg.hasPrefix("--uitest-specimen=") {
                requestedSpecimenID = String(arg.dropFirst("--uitest-specimen=".count))
            } else if arg.hasPrefix("--uitest-tool=") {
                requestedToolRaw = String(arg.dropFirst("--uitest-tool=".count))
            } else if arg.hasPrefix("--uitest-progress=") {
                requestedProgress = String(arg.dropFirst("--uitest-progress=".count)).lowercased()
            } else if arg.hasPrefix("--uitest-sheet=") {
                requestedSheet = String(arg.dropFirst("--uitest-sheet=".count)).lowercased()
            }
        }

        // Apply in-memory unlock-all first so Pro specimen previews render cleanly without disk writes.
        if shouldUnlockAll {
            entitlements.allAccessVaultUnlocked = true
        }

        // Seed 6 rich completed crush records strictly in memory (zero disk writes).
        if shouldSeedHistory {
            seedUITestHistoryInMemory()
        }

        // Apply requested curated ASMR playlist before explicit specimen/tool/sheet overrides.
        if let playlistRaw = requestedPlaylistRaw,
           let preset = NieNieCatalog.playlist(for: playlistRaw) {
            startPlaylist(preset)
            if let explicitEQ = requestedEQ {
                eqPreset = explicitEQ
                audioEngine.setEQPreset(explicitEQ)
            }
        }

        // Apply requested specimen & tool cleanly.
        if let specID = requestedSpecimenID, let specimen = NieNieCatalog.specimen(id: specID) {
            selectedSpecimen = specimen
            activeTool = specimen.primaryTool
            session = TactileSessionState.fresh(for: specimen, tool: specimen.primaryTool)
            hasCommittedCurrentSession = false
            if let playlist = activePlaylist {
                if let idx = playlist.specimenIDs.firstIndex(of: specimen.id) {
                    playlistCursorIndex = idx
                } else {
                    activePlaylist = nil
                    playlistCursorIndex = 0
                }
            }
            if specimen.isFree == false {
                paywallTargetSpecimen = specimen
            }
        }

        if let toolRaw = requestedToolRaw, let tool = TactileTool(rawValue: toolRaw) {
            activeTool = tool
            session.activeTool = tool
        }

        // Apply realistic mid-fracture or shattered progress + live spectrogram bands.
        if let progressMode = requestedProgress {
            applyUITestProgress(mode: progressMode)
        }

        // Route requested sheet through single-sheet safe router.
        if let sheetRaw = requestedSheet {
            routeLaunchSheet(sheetRaw)
        }
    }

    public func handleDeepLink(_ url: URL) {
        guard let scheme = url.scheme?.lowercased(), scheme == "nienie" else {
            return
        }

        let host = url.host?.lowercased() ?? ""
        let pathSegments = url.pathComponents.filter { $0 != "/" && $0.isEmpty == false }
        let firstArg = pathSegments.first

        switch host {
        case "specimen":
            if let specimenID = firstArg, let specimen = NieNieCatalog.specimen(id: specimenID) {
                selectSpecimen(specimen)
            } else {
                presentSheet(.specimenVault)
            }
        case "playlist":
            if let playlistRaw = firstArg, let preset = NieNieCatalog.playlist(for: playlistRaw) {
                startPlaylist(preset)
            } else {
                presentSheet(.specimenVault)
            }
        case "vault":
            presentSheet(.specimenVault)
        case "studio":
            if let studioRaw = firstArg, let targetStudio = StudioEnvironment(rawValue: studioRaw) {
                selectStudio(targetStudio)
            } else {
                presentSheet(.studioPicker)
            }
        case "settings", "audio":
            presentSheet(.audioGraphicsSettings)
        case "jar", "history":
            presentSheet(.historyJar)
        case "achievements":
            presentSheet(.achievements)
        case "paywall":
            if let specimenID = firstArg, let specimen = NieNieCatalog.specimen(id: specimenID) {
                presentPaywall(for: specimen)
            } else {
                presentPaywall(for: paywallTargetSpecimen ?? NieNieCatalog.premiumSpecimens.first)
            }
        case "summary":
            presentSheet(.crushSummary)
        case "export":
            presentSheet(.exportCard)
        case "changelog":
            presentSheet(.changelog)
        default:
            break
        }
    }

    // MARK: - Single-Sheet Safe Router (120ms Post-Dismiss Settle Guard + Mount Gate)

    public func setSheetHostMounted(_ mounted: Bool) {
        isSheetHostMounted = mounted
        if mounted,
           isDismissSettling == false,
           activeSheet == nil,
           let pending = pendingSheetAfterMountOrDismiss {
            pendingSheetAfterMountOrDismiss = nil
            if pending == .audioGraphicsSettings {
                triggerSettingsDemoSpectrogram()
            }
            activeSheet = pending
            triggerLazyStoreLoadIfNeeded(for: pending)
        }
    }

    public func presentSheet(_ sheet: ActiveNieNieSheet) {
        if sheet == .audioGraphicsSettings {
            triggerSettingsDemoSpectrogram()
        }
        triggerLazyStoreLoadIfNeeded(for: sheet)

        if activeSheet == sheet {
            return
        }

        if isSheetHostMounted == false {
            pendingSheetAfterMountOrDismiss = sheet
            return
        }

        if isDismissSettling {
            pendingSheetAfterMountOrDismiss = sheet
            return
        }

        if activeSheet != nil {
            pendingSheetAfterMountOrDismiss = sheet
            activeSheet = nil
            beginDismissSettle()
            return
        }

        activeSheet = sheet
    }

    public func presentPaywall(for specimen: ASMRSpecimen?) {
        if let specimen {
            paywallTargetSpecimen = specimen
        } else if paywallTargetSpecimen == nil {
            paywallTargetSpecimen = NieNieCatalog.specimen(id: "lavender_artisan_soap")
                ?? NieNieCatalog.premiumSpecimens.first
        }
        presentSheet(.vaultPaywall)
    }

    public func dismissSheet() {
        pendingSheetAfterMountOrDismiss = nil
        guard activeSheet != nil else { return }
        activeSheet = nil
        beginDismissSettle()
    }

    public func handleSheetDidDismiss() {
        activeSheet = nil
        beginDismissSettle()
    }

    private func beginDismissSettle() {
        isDismissSettling = true
        let task = Task { @MainActor [weak self] in
            try? await Task.sleep(nanoseconds: 120_000_000)
            guard Task.isCancelled == false, let self else { return }
            self.isDismissSettling = false
            if self.isSheetHostMounted,
               self.activeSheet == nil,
               let queued = self.pendingSheetAfterMountOrDismiss {
                self.pendingSheetAfterMountOrDismiss = nil
                if queued == .audioGraphicsSettings {
                    self.triggerSettingsDemoSpectrogram()
                }
                self.activeSheet = queued
                self.triggerLazyStoreLoadIfNeeded(for: queued)
            }
        }
        sheetSettleTaskBox.replace(with: task)
    }

    private func triggerLazyStoreLoadIfNeeded(for sheet: ActiveNieNieSheet) {
        guard sheet == .specimenVault || sheet == .vaultPaywall else { return }
        guard isUITesting == false, storageDirectory == nil else { return }
        Task { @MainActor [weak self] in
            guard let self else { return }
            await self.storeManager.loadProductsIfNeeded()
            self.objectWillChange.send()
        }
    }

    // MARK: - Core Tactile Actions

    public func selectSpecimen(_ specimen: ASMRSpecimen) {
        playSelectionHapticIfAllowed()

        guard isSpecimenUnlocked(specimen) else {
            presentPaywall(for: specimen)
            return
        }

        endlessFlowTaskBox.cancel()
        isInteracting = false
        audioEngine.stopContinuousFriction()
        selectedSpecimen = specimen
        activeTool = specimen.primaryTool
        session = TactileSessionState.fresh(for: specimen, tool: specimen.primaryTool, trialSecondsRemaining: nil)
        hasCommittedCurrentSession = false
        hasSeededUITestProgress = false
        hasSeededUITestSpectrum = false

        if let playlist = activePlaylist {
            if let indexInPlaylist = playlist.specimenIDs.firstIndex(of: specimen.id) {
                playlistCursorIndex = indexInPlaylist
            } else {
                activePlaylist = nil
                playlistCursorIndex = 0
            }
        }

        persistPreferencesIfAllowed()

        if activeSheet == .specimenVault || activeSheet == .vaultPaywall {
            dismissSheet()
        }
    }

    public func startTrialPreview(for specimen: ASMRSpecimen) {
        if isSpecimenUnlocked(specimen) {
            selectSpecimen(specimen)
            return
        }

        endlessFlowTaskBox.cancel()
        isInteracting = false
        audioEngine.stopContinuousFriction()
        selectedSpecimen = specimen
        activeTool = specimen.primaryTool
        paywallTargetSpecimen = specimen
        session = TactileSessionState.fresh(
            for: specimen,
            tool: specimen.primaryTool,
            trialSecondsRemaining: TactilePhysicsEngine.proTrialPreviewSeconds
        )
        hasCommittedCurrentSession = false
        hasSeededUITestProgress = false
        hasSeededUITestSpectrum = false

        playSelectionHapticIfAllowed()
        showToast(NieNieL10n.HUD.trialRemaining(Int(TactilePhysicsEngine.proTrialPreviewSeconds), language))

        if activeSheet == .specimenVault || activeSheet == .vaultPaywall {
            dismissSheet()
        }
    }

    public func selectTool(_ tool: TactileTool) {
        activeTool = tool
        session.activeTool = tool
        playSelectionHapticIfAllowed()
    }

    public func selectStudio(_ studio: StudioEnvironment) {
        self.studio = studio
        audioEngine.setStudio(studio)
        entitlements.visitedStudioRawValues.insert(studio.rawValue)
        persistPreferencesIfAllowed()
        playSelectionHapticIfAllowed()
    }

    public func handleCanvasGesture(_ gesture: NieNieCanvasGesture) {
        if session.isTrialPreviewActive, session.isTrialExpired {
            isInteracting = false
            audioEngine.stopContinuousFriction()
            if activeSheet != .vaultPaywall {
                presentPaywall(for: selectedSpecimen)
            }
            return
        }

        hasSeededUITestProgress = false
        hasSeededUITestSpectrum = false

        switch gesture {
        case .began(let x, let y):
            let cx = TactilePhysicsEngine.clamped(x, min: -1.0, max: 1.0, fallback: 0.0)
            let cy = TactilePhysicsEngine.clamped(y, min: -1.0, max: 1.0, fallback: 0.0)
            session.lastFingerX = cx
            session.lastFingerY = cy
            isInteracting = true
            ensureAudioReadyForInteraction()

            guard session.isDestroyed == false else { return }

            switch activeTool {
            case .pinchCrush:
                let result = TactilePhysicsEngine.applyPinchForce(
                    state: session,
                    pressureDelta: 0.08,
                    fingerX: cx,
                    fingerY: cy,
                    specimen: selectedSpecimen
                )
                applyPhysicsResult(result)
            case .hinokiKnife, .carvingBlade, .walnutRoller:
                audioEngine.updateContinuousFriction(
                    active: true,
                    velocity: 0.28,
                    pan: cx,
                    profile: selectedSpecimen.acousticProfile,
                    tool: activeTool
                )
            case .brassSpoon, .burstPop:
                break
            }

        case .moved(let x, let y, let dx, let dy, let velocity):
            let cx = TactilePhysicsEngine.clamped(x, min: -1.0, max: 1.0, fallback: session.lastFingerX)
            let cy = TactilePhysicsEngine.clamped(y, min: -1.0, max: 1.0, fallback: session.lastFingerY)
            session.lastFingerX = cx
            session.lastFingerY = cy
            isInteracting = true
            ensureAudioReadyForInteraction()

            guard session.isDestroyed == false else {
                audioEngine.stopContinuousFriction()
                return
            }

            let safeDX = TactilePhysicsEngine.finite(dx, fallback: 0.0)
            let safeDY = TactilePhysicsEngine.finite(dy, fallback: 0.0)
            let moveMag = hypot(safeDX, safeDY)
            let safeVel = TactilePhysicsEngine.clamped(abs(velocity), min: 0.0, max: 1.5, fallback: 0.35)

            switch activeTool {
            case .pinchCrush:
                let delta = max(0.025, moveMag * 0.45)
                let result = TactilePhysicsEngine.applyPinchForce(
                    state: session,
                    pressureDelta: delta,
                    fingerX: cx,
                    fingerY: cy,
                    specimen: selectedSpecimen
                )
                applyPhysicsResult(result)
                audioEngine.updateContinuousFriction(
                    active: session.isDestroyed == false,
                    velocity: min(1.0, safeVel * 0.55 + 0.18),
                    pan: cx,
                    profile: selectedSpecimen.acousticProfile,
                    tool: .pinchCrush
                )

            case .hinokiKnife:
                let strokeDelta = max(0.04, moveMag * 1.35)
                let result = TactilePhysicsEngine.applyKnifeSlice(
                    state: session,
                    strokeProgressDelta: strokeDelta,
                    fingerX: cx,
                    fingerY: cy,
                    specimen: selectedSpecimen
                )
                applyPhysicsResult(result)
                audioEngine.updateContinuousFriction(
                    active: session.isDestroyed == false,
                    velocity: max(0.25, safeVel),
                    pan: cx,
                    profile: selectedSpecimen.acousticProfile,
                    tool: .hinokiKnife
                )

            case .carvingBlade:
                let dragDelta = max(0.04, moveMag * 1.45)
                let result = TactilePhysicsEngine.applyCarvingStroke(
                    state: session,
                    dragDistance: dragDelta,
                    fingerX: cx,
                    fingerY: cy,
                    specimen: selectedSpecimen
                )
                applyPhysicsResult(result)
                audioEngine.updateContinuousFriction(
                    active: session.isDestroyed == false,
                    velocity: max(0.25, safeVel),
                    pan: cx,
                    profile: selectedSpecimen.acousticProfile,
                    tool: .carvingBlade
                )

            case .brassSpoon:
                if moveMag >= 0.14 {
                    let impact = TactilePhysicsEngine.clamped(0.48 + safeVel * 0.32, min: 0.38, max: 1.0)
                    let result = TactilePhysicsEngine.applyBrassTap(
                        state: session,
                        impactStrength: impact,
                        fingerX: cx,
                        fingerY: cy,
                        specimen: selectedSpecimen
                    )
                    applyPhysicsResult(result)
                }

            case .walnutRoller:
                let sweepDelta = max(0.035, moveMag * 0.95)
                let result = TactilePhysicsEngine.applyRollerSweep(
                    state: session,
                    sweepDelta: sweepDelta,
                    fingerX: cx,
                    fingerY: cy,
                    specimen: selectedSpecimen
                )
                applyPhysicsResult(result)
                audioEngine.updateContinuousFriction(
                    active: session.isDestroyed == false,
                    velocity: max(0.30, safeVel),
                    pan: cx,
                    profile: selectedSpecimen.acousticProfile,
                    tool: .walnutRoller
                )

            case .burstPop:
                let cellIndex = resolvedCellIndex(fingerX: cx, fingerY: cy, allowNearestFallback: moveMag >= 0.08)
                let result = TactilePhysicsEngine.applyCellPop(
                    state: session,
                    cellIndex: cellIndex,
                    fingerX: cx,
                    fingerY: cy,
                    specimen: selectedSpecimen
                )
                applyPhysicsResult(result)
            }

        case .tap(let x, let y):
            let cx = TactilePhysicsEngine.clamped(x, min: -1.0, max: 1.0, fallback: 0.0)
            let cy = TactilePhysicsEngine.clamped(y, min: -1.0, max: 1.0, fallback: 0.0)
            session.lastFingerX = cx
            session.lastFingerY = cy
            ensureAudioReadyForInteraction()

            guard session.isDestroyed == false else { return }

            let result: (state: TactileSessionState, events: [TactileImpulseEvent])
            switch activeTool {
            case .pinchCrush:
                result = TactilePhysicsEngine.applyPinchForce(
                    state: session,
                    pressureDelta: 0.24,
                    fingerX: cx,
                    fingerY: cy,
                    specimen: selectedSpecimen
                )
            case .hinokiKnife:
                result = TactilePhysicsEngine.applyKnifeSlice(
                    state: session,
                    strokeProgressDelta: 1.02,
                    fingerX: cx,
                    fingerY: cy,
                    specimen: selectedSpecimen
                )
            case .carvingBlade:
                result = TactilePhysicsEngine.applyCarvingStroke(
                    state: session,
                    dragDistance: 1.02,
                    fingerX: cx,
                    fingerY: cy,
                    specimen: selectedSpecimen
                )
            case .brassSpoon:
                result = TactilePhysicsEngine.applyBrassTap(
                    state: session,
                    impactStrength: 0.85,
                    fingerX: cx,
                    fingerY: cy,
                    specimen: selectedSpecimen
                )
            case .walnutRoller:
                result = TactilePhysicsEngine.applyRollerSweep(
                    state: session,
                    sweepDelta: 0.26,
                    fingerX: cx,
                    fingerY: cy,
                    specimen: selectedSpecimen
                )
            case .burstPop:
                let cellIndex = resolvedCellIndex(fingerX: cx, fingerY: cy, allowNearestFallback: true)
                result = TactilePhysicsEngine.applyCellPop(
                    state: session,
                    cellIndex: cellIndex,
                    fingerX: cx,
                    fingerY: cy,
                    specimen: selectedSpecimen
                )
            }
            applyPhysicsResult(result)

        case .pinch(let scaleDelta, let x, let y):
            let cx = TactilePhysicsEngine.clamped(x, min: -1.0, max: 1.0, fallback: 0.0)
            let cy = TactilePhysicsEngine.clamped(y, min: -1.0, max: 1.0, fallback: 0.0)
            session.lastFingerX = cx
            session.lastFingerY = cy
            isInteracting = true
            ensureAudioReadyForInteraction()

            guard session.isDestroyed == false else { return }

            let pinchDelta = TactilePhysicsEngine.clamped(abs(scaleDelta) * 0.95, min: 0.04, max: 0.65, fallback: 0.14)
            let result = TactilePhysicsEngine.applyPinchForce(
                state: session,
                pressureDelta: pinchDelta,
                fingerX: cx,
                fingerY: cy,
                specimen: selectedSpecimen
            )
            applyPhysicsResult(result)

        case .ended:
            isInteracting = false
            audioEngine.stopContinuousFriction()
        }
    }

    public func triggerPrimaryAction() {
        if session.isTrialPreviewActive, session.isTrialExpired {
            presentPaywall(for: selectedSpecimen)
            return
        }

        if session.isDestroyed {
            if endlessFlowEnabled {
                if activePlaylist != nil {
                    advancePlaylistNext()
                } else {
                    resetWithComboCarry()
                }
            } else {
                resetCurrentSpecimen()
            }
            return
        }

        hasSeededUITestProgress = false
        hasSeededUITestSpectrum = false
        ensureAudioReadyForInteraction()

        // Gentle alternating stereo panning across sequential primary actions for natural binaural width.
        let panWave = Double((session.comboCount % 5) - 2) * 0.28
        let pan = TactilePhysicsEngine.clamped(panWave, min: -0.75, max: 0.75, fallback: 0.0)

        let result: (state: TactileSessionState, events: [TactileImpulseEvent])
        switch activeTool {
        case .pinchCrush:
            result = TactilePhysicsEngine.applyPinchForce(
                state: session,
                pressureDelta: 0.42,
                fingerX: pan,
                fingerY: 0.0,
                specimen: selectedSpecimen
            )
        case .hinokiKnife:
            result = TactilePhysicsEngine.applyKnifeSlice(
                state: session,
                strokeProgressDelta: 1.05,
                fingerX: pan,
                fingerY: 0.0,
                specimen: selectedSpecimen
            )
        case .carvingBlade:
            result = TactilePhysicsEngine.applyCarvingStroke(
                state: session,
                dragDistance: 1.05,
                fingerX: pan,
                fingerY: 0.0,
                specimen: selectedSpecimen
            )
        case .brassSpoon:
            result = TactilePhysicsEngine.applyBrassTap(
                state: session,
                impactStrength: 0.95,
                fingerX: pan,
                fingerY: 0.0,
                specimen: selectedSpecimen
            )
        case .walnutRoller:
            result = TactilePhysicsEngine.applyRollerSweep(
                state: session,
                sweepDelta: 0.34,
                fingerX: pan,
                fingerY: 0.0,
                specimen: selectedSpecimen
            )
        case .burstPop:
            let nextCell = session.poppedMask.firstIndex(of: false) ?? 0
            result = TactilePhysicsEngine.applyCellPop(
                state: session,
                cellIndex: nextCell,
                fingerX: pan,
                fingerY: 0.0,
                specimen: selectedSpecimen
            )
        }
        applyPhysicsResult(result)
    }

    public func resetCurrentSpecimen() {
        endlessFlowTaskBox.cancel()
        isInteracting = false
        audioEngine.stopContinuousFriction()

        if isSpecimenUnlocked(selectedSpecimen) == false {
            if session.isTrialExpired {
                presentPaywall(for: selectedSpecimen)
                return
            }
            let remaining = session.trialSecondsRemaining
            session = TactileSessionState.fresh(
                for: selectedSpecimen,
                tool: activeTool,
                trialSecondsRemaining: remaining
            )
        } else {
            session = TactileSessionState.fresh(
                for: selectedSpecimen,
                tool: activeTool,
                trialSecondsRemaining: nil
            )
        }

        hasCommittedCurrentSession = false
        hasSeededUITestProgress = false
        hasSeededUITestSpectrum = false
        playSelectionHapticIfAllowed()
    }

    /// Respawns a fresh unbroken specimen while carrying the active combo chain forward for Endless Flow mode.
    public func resetWithComboCarry() {
        endlessFlowTaskBox.cancel()
        isInteracting = false
        audioEngine.stopContinuousFriction()

        if isSpecimenUnlocked(selectedSpecimen) == false, session.isTrialExpired {
            presentPaywall(for: selectedSpecimen)
            return
        }

        let carriedCombo = max(0, session.comboCount)
        var continuation = TactilePhysicsEngine.freshContinuationState(
            for: selectedSpecimen,
            tool: activeTool,
            carryingCombo: carriedCombo
        )
        if isSpecimenUnlocked(selectedSpecimen) == false {
            continuation.trialSecondsRemaining = session.trialSecondsRemaining
        }
        session = continuation

        hasCommittedCurrentSession = false
        hasSeededUITestProgress = false
        hasSeededUITestSpectrum = false
        playSelectionHapticIfAllowed()
    }

    // MARK: - Curated ASMR Playlists

    public func startPlaylist(_ preset: ASMRPlaylistPreset) {
        endlessFlowTaskBox.cancel()
        isInteracting = false
        audioEngine.stopContinuousFriction()

        activePlaylist = preset
        playlistCursorIndex = 0

        if let eq = BinauralEQPreset(rawValue: preset.preferredEQRawValue) {
            setEQPreset(eq)
        }
        setEndlessFlowEnabled(true)

        let specimens = preset.resolvedSpecimens()
        let chosenIndex: Int
        let chosenSpecimen: ASMRSpecimen?
        if let firstUnlockedIndex = specimens.firstIndex(where: { isSpecimenUnlocked($0) }) {
            chosenIndex = firstUnlockedIndex
            chosenSpecimen = specimens[firstUnlockedIndex]
        } else if let first = specimens.first {
            chosenIndex = 0
            chosenSpecimen = first
        } else {
            chosenIndex = 0
            chosenSpecimen = nil
        }

        playlistCursorIndex = chosenIndex

        if let target = chosenSpecimen {
            if isSpecimenUnlocked(target) {
                selectedSpecimen = target
                activeTool = target.primaryTool
                session = TactileSessionState.fresh(
                    for: target,
                    tool: target.primaryTool,
                    trialSecondsRemaining: nil
                )
                hasCommittedCurrentSession = false
                hasSeededUITestProgress = false
                hasSeededUITestSpectrum = false
                persistPreferencesIfAllowed()
            } else {
                presentPaywall(for: target)
                return
            }
        }

        if activeSheet != nil {
            dismissSheet()
        }

        playSelectionHapticIfAllowed()
    }

    public func advancePlaylistNext() {
        guard let playlist = activePlaylist else { return }

        let specimens = playlist.resolvedSpecimens()
        let unlocked = specimens.filter { isSpecimenUnlocked($0) }
        guard unlocked.isEmpty == false else { return }

        let nextSpecimen: ASMRSpecimen
        if let currentUnlockedIndex = unlocked.firstIndex(where: { $0.id == selectedSpecimen.id }) {
            let nextUnlockedIndex = (currentUnlockedIndex + 1) % unlocked.count
            nextSpecimen = unlocked[nextUnlockedIndex]
        } else if let firstUnlocked = unlocked.first {
            nextSpecimen = firstUnlocked
        } else {
            return
        }

        endlessFlowTaskBox.cancel()
        isInteracting = false
        audioEngine.stopContinuousFriction()

        let carriedCombo = max(1, session.comboCount)
        selectedSpecimen = nextSpecimen
        activeTool = nextSpecimen.primaryTool
        session = TactilePhysicsEngine.freshContinuationState(
            for: nextSpecimen,
            tool: nextSpecimen.primaryTool,
            carryingCombo: carriedCombo
        )
        playlistCursorIndex = specimens.firstIndex(where: { $0.id == nextSpecimen.id }) ?? 0
        hasCommittedCurrentSession = false
        hasSeededUITestProgress = false
        hasSeededUITestSpectrum = false

        persistPreferencesIfAllowed()
        playSelectionHapticIfAllowed()
    }

    public func stopPlaylist() {
        activePlaylist = nil
        playlistCursorIndex = 0
        playSelectionHapticIfAllowed()
    }

    // MARK: - StoreKit 2 & Entitlements

    public func isSpecimenUnlocked(_ specimen: ASMRSpecimen) -> Bool {
        NieNieCatalog.isSpecimenUnlocked(specimen, entitlements: entitlements)
    }

    public func formattedPrice(for specimen: ASMRSpecimen) -> String {
        guard specimen.isFree == false, let productID = specimen.iapProductID else {
            return NieNieL10n.Brand.free(language)
        }
        return storeManager.formattedPrice(for: productID, fallbackUSD: specimen.priceUSD)
    }

    public func formattedAllAccessPrice() -> String {
        storeManager.formattedPrice(
            for: NieNieCatalog.allAccessProductID,
            fallbackUSD: NieNieCatalog.allAccessPriceUSD
        )
    }

    public func purchaseSpecimen(_ specimen: ASMRSpecimen) async {
        if isSpecimenUnlocked(specimen) {
            selectSpecimen(specimen)
            return
        }

        guard let productID = specimen.iapProductID else {
            return
        }

        isStoreBusy = true
        storeErrorMessage = nil
        defer { isStoreBusy = false }

        let outcome = await storeManager.purchase(productID: productID)
        switch outcome {
        case .purchased(let verifiedID):
            applyVerifiedPurchaseEntitlement(productID: verifiedID, showToast: true)
            selectedSpecimen = specimen
            activeTool = specimen.primaryTool
            session = TactileSessionState.fresh(for: specimen, tool: specimen.primaryTool, trialSecondsRemaining: nil)
            hasCommittedCurrentSession = false
            persistPreferencesIfAllowed()
            if activeSheet == .vaultPaywall {
                dismissSheet()
            }
        case .userCancelled:
            showToast(NieNieL10n.IAP.purchaseCancelled(language))
        case .pending:
            showToast(NieNieL10n.IAP.purchasePending(language))
        case .failed(let message):
            storeErrorMessage = message
            showToast(NieNieL10n.IAP.purchaseFailed(language))
        }
    }

    public func purchaseAllAccessVault() async {
        if entitlements.allAccessVaultUnlocked {
            showToast(NieNieL10n.IAP.alreadyUnlocked(language))
            return
        }

        isStoreBusy = true
        storeErrorMessage = nil
        defer { isStoreBusy = false }

        let outcome = await storeManager.purchase(productID: NieNieCatalog.allAccessProductID)
        switch outcome {
        case .purchased(let verifiedID):
            applyVerifiedPurchaseEntitlement(productID: verifiedID, showToast: true)
            if let target = paywallTargetSpecimen {
                selectedSpecimen = target
                activeTool = target.primaryTool
                session = TactileSessionState.fresh(for: target, tool: target.primaryTool, trialSecondsRemaining: nil)
                hasCommittedCurrentSession = false
                persistPreferencesIfAllowed()
            }
            if activeSheet == .vaultPaywall {
                dismissSheet()
            }
        case .userCancelled:
            showToast(NieNieL10n.IAP.purchaseCancelled(language))
        case .pending:
            showToast(NieNieL10n.IAP.purchasePending(language))
        case .failed(let message):
            storeErrorMessage = message
            showToast(NieNieL10n.IAP.purchaseFailed(language))
        }
    }

    public func restorePurchases() async {
        isStoreBusy = true
        storeErrorMessage = nil
        defer { isStoreBusy = false }

        let restoredIDs = await storeManager.restorePurchases()
        if restoredIDs.isEmpty == false {
            if isUITesting {
                let valid = Set(NieNieCatalog.allIAPProductIDs)
                let filtered = restoredIDs.intersection(valid)
                entitlements.unlockedProductIDs.formUnion(filtered)
                if filtered.contains(NieNieCatalog.allAccessProductID) {
                    entitlements.allAccessVaultUnlocked = true
                }
            } else {
                entitlements = NieNiePersistence.syncStoreKitEntitlements(
                    purchasedProductIDs: restoredIDs,
                    in: storageDirectory
                )
                reloadWidgetsIfLiveStore()
            }

            if session.isTrialPreviewActive, isSpecimenUnlocked(selectedSpecimen) {
                session.trialSecondsRemaining = nil
            }
            playUnlockCelebration()
            showToast(NieNieL10n.IAP.purchaseSuccess(language))
            if activeSheet == .vaultPaywall {
                dismissSheet()
            }
        } else if let errorText = storeManager.lastErrorMessage, errorText.isEmpty == false {
            storeErrorMessage = errorText
            showToast(errorText)
        } else {
            showToast(NieNieL10n.t("未发现可恢复的已购记录", "No previous purchases found", language))
        }
    }

    public func grantLocalTestEntitlement(productID: String) {
        let validSKUs = Set(NieNieCatalog.allIAPProductIDs)
        guard validSKUs.contains(productID) else { return }

        if isUITesting {
            entitlements.unlockedProductIDs.insert(productID)
            if productID == NieNieCatalog.allAccessProductID {
                entitlements.allAccessVaultUnlocked = true
            }
        } else {
            entitlements = NieNiePersistence.grantPurchasedProduct(
                productID: productID,
                in: storageDirectory
            )
            reloadWidgetsIfLiveStore()
        }

        if session.isTrialPreviewActive, isSpecimenUnlocked(selectedSpecimen) {
            session.trialSecondsRemaining = nil
        }
    }

    // MARK: - Settings, Records & Export

    public func toggleFavoriteSpecimen(_ id: String) {
        guard NieNieCatalog.specimen(id: id) != nil else { return }

        if isUITesting {
            if entitlements.favoriteSpecimenIDs.contains(id) {
                entitlements.favoriteSpecimenIDs.remove(id)
            } else {
                entitlements.favoriteSpecimenIDs.insert(id)
            }
        } else {
            entitlements = NieNiePersistence.toggleFavoriteSpecimen(
                specimenID: id,
                in: storageDirectory
            )
        }
        playSelectionHapticIfAllowed()
    }

    public func togglePinRecord(id: UUID) {
        if isUITesting {
            if let idx = crushRecords.firstIndex(where: { $0.id == id }) {
                crushRecords[idx].isPinnedFavorite.toggle()
            }
        } else {
            crushRecords = NieNiePersistence.togglePinFavorite(
                recordID: id,
                in: storageDirectory
            )
        }
        if let updated = crushRecords.first(where: { $0.id == id }), latestRecord?.id == id {
            latestRecord = updated
        }
        playSelectionHapticIfAllowed()
    }

    public func deleteRecord(id: UUID) {
        if isUITesting {
            crushRecords.removeAll { $0.id == id }
        } else {
            crushRecords = NieNiePersistence.deleteCrushRecord(
                recordID: id,
                in: storageDirectory
            )
        }
        if latestRecord?.id == id {
            latestRecord = crushRecords.first
        }
        playSelectionHapticIfAllowed()
    }

    public func inspectRecord(_ record: CompletedCrushRecord) {
        latestRecord = record
        presentSheet(.exportCard)
    }

    public func setQualityTier(_ tier: GraphicsQualityTier) {
        qualityTier = tier
        persistPreferencesIfAllowed()
        playSelectionHapticIfAllowed()
    }

    public func setLanguage(_ lang: NieNieLanguage) {
        language = lang
        persistPreferencesIfAllowed()
        playSelectionHapticIfAllowed()
    }

    public func setThemeMode(_ mode: NieNieThemeMode) {
        themeMode = mode
        persistPreferencesIfAllowed()
        playSelectionHapticIfAllowed()
    }

    public func setASMRVolume(_ value: Double) {
        audioSettings.asmrVolume = TactilePhysicsEngine.clamped(value, min: 0.0, max: 1.0, fallback: 0.90)
        applyAndPersistAudioSettings()
    }

    public func setRoomAmbienceVolume(_ value: Double) {
        audioSettings.roomAmbienceVolume = TactilePhysicsEngine.clamped(value, min: 0.0, max: 1.0, fallback: 0.35)
        applyAndPersistAudioSettings()
    }

    public func setBinauralWidth(_ value: Double) {
        audioSettings.binauralWidth = TactilePhysicsEngine.clamped(value, min: 0.0, max: 1.0, fallback: 0.92)
        applyAndPersistAudioSettings()
    }

    public func setEarProximityBoost(_ value: Double) {
        audioSettings.earProximityBoost = TactilePhysicsEngine.clamped(value, min: 0.0, max: 1.0, fallback: 0.72)
        applyAndPersistAudioSettings()
    }

    public func setMixWithOtherAudio(_ mix: Bool) {
        audioSettings.mixWithOtherAudio = mix
        applyAndPersistAudioSettings()
    }

    public func setAudioMuted(_ muted: Bool) {
        audioSettings.muted = muted
        applyAndPersistAudioSettings()
        if muted {
            spectrum = ASMRSpectrumSnapshot(isMuted: true)
        }
    }

    public func setHapticsEnabled(_ enabled: Bool) {
        hapticsEnabled = enabled
        if isUITesting == false, storageDirectory == nil {
            NieNieHapticsEngine.shared.isEnabled = enabled
        }
        persistPreferencesIfAllowed()
    }

    public func setSlowMoOnShatter(_ enabled: Bool) {
        slowMoOnShatter = enabled
        if enabled == false {
            session.slowMoRemainingSeconds = 0.0
        }
        persistPreferencesIfAllowed()
    }

    public func setShowSpectrogram(_ enabled: Bool) {
        showSpectrogram = enabled
        persistPreferencesIfAllowed()
    }

    public func setEQPreset(_ preset: BinauralEQPreset) {
        eqPreset = preset
        audioEngine.setEQPreset(preset)
        playSelectionHapticIfAllowed()

        if audioSettings.muted == false {
            let demoPan = abs(session.lastFingerX) > 0.05 ? session.lastFingerX : -0.18
            audioEngine.triggerDemoSpectrogramPulse(
                profile: selectedSpecimen.acousticProfile,
                pan: demoPan
            )
            let liveSnapshot = audioEngine.currentSpectrumSnapshot()
            let hasEnergy = liveSnapshot.leftLevel > 0.01
                || liveSnapshot.rightLevel > 0.01
                || liveSnapshot.bands.contains(where: { $0 > 0.01 })
            if hasEnergy {
                spectrum = liveSnapshot
            } else {
                spectrum = makeSyntheticSpectrum(
                    for: selectedSpecimen.acousticProfile,
                    intensity: 0.76,
                    pan: demoPan
                )
            }
        }
    }

    public func setEndlessFlowEnabled(_ enabled: Bool) {
        endlessFlowEnabled = enabled
        if enabled == false {
            endlessFlowTaskBox.cancel()
        }
        playSelectionHapticIfAllowed()
    }

    public func previewBinauralPulse() {
        ensureAudioReadyForInteraction()
        let specimen = selectedSpecimen

        let leftEvent = TactileImpulseEvent(
            kind: .microCrack,
            intensity: 0.78,
            pan: -0.88,
            pitchOffset: -0.08,
            shardSpawnCount: 3,
            dustBurstCount: 4
        )
        audioEngine.triggerEvent(
            leftEvent,
            profile: specimen.acousticProfile,
            hardness: specimen.hardness,
            wetness: specimen.wetness
        )
        if audioSettings.muted == false, audioEngine.isRunning == false {
            hasSeededUITestSpectrum = false
            audioEngine.triggerDemoSpectrogramPulse(profile: specimen.acousticProfile, pan: -0.88)
            let liveSnapshot = audioEngine.currentSpectrumSnapshot()
            let hasEnergy = liveSnapshot.leftLevel > 0.01 || liveSnapshot.rightLevel > 0.01
            spectrum = hasEnergy
                ? liveSnapshot
                : makeSyntheticSpectrum(for: specimen.acousticProfile, intensity: 0.80, pan: -0.88)
        }
        if hapticsEnabled, isUITesting == false {
            NieNieHapticsEngine.shared.playCrackSnap(hardness: specimen.hardness)
        }

        let rightTask = Task { @MainActor [weak self] in
            try? await Task.sleep(nanoseconds: 260_000_000)
            guard Task.isCancelled == false, let self else { return }
            let rightEvent = TactileImpulseEvent(
                kind: .brassTap,
                intensity: 0.82,
                pan: 0.88,
                pitchOffset: 0.10,
                shardSpawnCount: 4,
                dustBurstCount: 5
            )
            self.audioEngine.triggerEvent(
                rightEvent,
                profile: self.selectedSpecimen.acousticProfile,
                hardness: self.selectedSpecimen.hardness,
                wetness: self.selectedSpecimen.wetness
            )
            if self.audioSettings.muted == false, self.audioEngine.isRunning == false {
                self.audioEngine.triggerDemoSpectrogramPulse(
                    profile: self.selectedSpecimen.acousticProfile,
                    pan: 0.88
                )
                let liveSnapshot = self.audioEngine.currentSpectrumSnapshot()
                let hasEnergy = liveSnapshot.leftLevel > 0.01 || liveSnapshot.rightLevel > 0.01
                self.spectrum = hasEnergy
                    ? liveSnapshot
                    : self.makeSyntheticSpectrum(
                        for: self.selectedSpecimen.acousticProfile,
                        intensity: 0.84,
                        pan: 0.88
                    )
            }
            if self.hapticsEnabled, self.isUITesting == false {
                NieNieHapticsEngine.shared.playBrassTap(hardness: self.selectedSpecimen.hardness)
            }
        }
        binauralPreviewTaskBox.replace(with: rightTask)
    }

    public func resetAllProgress(preservePurchases: Bool = true) {
        endlessFlowTaskBox.cancel()
        isInteracting = false
        audioEngine.stopContinuousFriction()

        if isUITesting {
            let preservedAllAccess = preservePurchases ? entitlements.allAccessVaultUnlocked : false
            let preservedSKUs = preservePurchases ? entitlements.unlockedProductIDs : Set<String>()
            entitlements = NieNieVaultEntitlements(
                allAccessVaultUnlocked: preservedAllAccess,
                unlockedProductIDs: preservedSKUs
            )
            crushRecords = []
            achievements = NieNiePersistence.defaultAchievementProgressList()
            latestRecord = nil
        } else {
            NieNiePersistence.resetProgress(
                preserveStorePurchases: preservePurchases,
                in: storageDirectory
            )
            crushRecords = []
            achievements = NieNiePersistence.defaultAchievementProgressList()
            entitlements = NieNiePersistence.loadEntitlements(from: storageDirectory)
            latestRecord = nil
            reloadWidgetsIfLiveStore()
        }

        if isSpecimenUnlocked(selectedSpecimen) == false {
            selectedSpecimen = NieNieCatalog.defaultSpecimen
            activeTool = selectedSpecimen.primaryTool
            if let playlist = activePlaylist {
                if let indexInPlaylist = playlist.specimenIDs.firstIndex(of: selectedSpecimen.id) {
                    playlistCursorIndex = indexInPlaylist
                } else {
                    activePlaylist = nil
                    playlistCursorIndex = 0
                }
            }
        }
        session = TactileSessionState.fresh(for: selectedSpecimen, tool: activeTool)
        hasCommittedCurrentSession = false
        hasSeededUITestProgress = false
        hasSeededUITestSpectrum = false

        showToast(NieNieL10n.t("已清空本地解压记录", "Local stats cleared", language))
    }

    public func dismissToast() {
        toastTaskBox.cancel()
        toastBanner = nil
    }

    public func exportSessionMarkdown() -> String {
        let record: CompletedCrushRecord
        if let existing = latestRecord {
            record = existing
        } else {
            record = CompletedCrushRecord(
                specimenID: selectedSpecimen.id,
                toolRawValue: activeTool.rawValue,
                studioRawValue: studio.rawValue,
                tingleScore: max(1, session.tingleScore),
                comboPeak: max(1, session.comboCount),
                crackCount: session.crackCount,
                slicesCompleted: session.slicesCompleted,
                durationSeconds: max(0.5, session.elapsedSeconds)
            )
        }
        let specimen = NieNieCatalog.resolvedSpecimen(id: record.specimenID)
        return NieNieCardRenderer.renderSingleSessionMarkdown(
            record: record,
            specimen: specimen,
            language: language
        )
    }

    public func exportJournalMarkdown() -> String {
        NieNieCardRenderer.renderJournalMarkdown(
            records: crushRecords,
            language: language
        )
    }

    // MARK: - iPad Hardware Keyboard Shortcuts

    public func handleKeyboardPrimaryAction() {
        triggerPrimaryAction()
    }

    public func handleKeyboardResetSpecimen() {
        resetCurrentSpecimen()
    }

    public func handleKeyboardCycleTool() {
        let pool = selectedSpecimen.supportedTools.isEmpty ? TactileTool.allCases : selectedSpecimen.supportedTools
        if let currentIndex = pool.firstIndex(of: activeTool) {
            let nextIndex = (currentIndex + 1) % pool.count
            selectTool(pool[nextIndex])
        } else if let first = pool.first {
            selectTool(first)
        }
    }

    /// Selects a `StudioEnvironment` by 0-based index (`0..<StudioEnvironment.allCases.count`), ignoring out-of-range values safely.
    public func handleKeyboardSelectStudio(index: Int) {
        let allStudios = StudioEnvironment.allCases
        guard allStudios.indices.contains(index) else { return }
        selectStudio(allStudios[index])
    }

    // MARK: - Private Physics, Persistence & Haptics Helpers

    private func applyPhysicsResult(
        _ result: (state: TactileSessionState, events: [TactileImpulseEvent])
    ) {
        let wasDestroyed = session.isDestroyed
        session = result.state

        for event in result.events {
            audioEngine.triggerEvent(
                event,
                profile: selectedSpecimen.acousticProfile,
                hardness: selectedSpecimen.hardness,
                wetness: selectedSpecimen.wetness
            )
            burstCounter += 1
            lastImpulseKindRaw = event.kind.rawValue
            lastImpulseIntensity = event.intensity

            fireHaptic(for: event)

            if audioSettings.muted == false, audioEngine.isRunning == false {
                spectrum = makeSyntheticSpectrum(
                    for: selectedSpecimen.acousticProfile,
                    intensity: event.intensity,
                    pan: event.pan
                )
            }
        }

        if wasDestroyed == false, session.isDestroyed {
            isInteracting = false
            audioEngine.stopContinuousFriction()
            if slowMoOnShatter == false {
                session.slowMoRemainingSeconds = 0.0
            }
            commitCompletedSessionIfNeeded()
            if endlessFlowEnabled {
                scheduleEndlessFlowContinuation()
            }
        }
    }

    private func scheduleEndlessFlowContinuation() {
        let task = Task { @MainActor [weak self] in
            try? await Task.sleep(nanoseconds: 1_400_000_000)
            guard Task.isCancelled == false, let self else { return }
            guard self.endlessFlowEnabled,
                  self.session.isDestroyed,
                  self.isScenePaused == false,
                  self.activeSheet == nil else {
                return
            }
            if self.activePlaylist != nil {
                self.advancePlaylistNext()
            } else {
                self.resetWithComboCarry()
            }
            self.showToast(NieNieL10n.HUD.endlessAutoRefillToast(self.session.comboCount, self.language))
        }
        endlessFlowTaskBox.replace(with: task)
    }

    private func triggerSettingsDemoSpectrogram() {
        guard audioSettings.muted == false else {
            spectrum = ASMRSpectrumSnapshot(isMuted: true)
            return
        }
        let demoPan = abs(session.lastFingerX) > 0.05 ? session.lastFingerX : -0.22
        audioEngine.triggerDemoSpectrogramPulse(
            profile: selectedSpecimen.acousticProfile,
            pan: demoPan
        )
        let liveSnapshot = audioEngine.currentSpectrumSnapshot()
        let hasEnergy = liveSnapshot.leftLevel > 0.01
            || liveSnapshot.rightLevel > 0.01
            || liveSnapshot.bands.contains(where: { $0 > 0.01 })
        if hasEnergy {
            spectrum = liveSnapshot
        } else {
            spectrum = makeSyntheticSpectrum(
                for: selectedSpecimen.acousticProfile,
                intensity: 0.78,
                pan: demoPan
            )
        }
        if isUITesting {
            hasSeededUITestSpectrum = true
        }
    }

    private func fireHaptic(for event: TactileImpulseEvent) {
        guard hapticsEnabled, isUITesting == false else { return }
        switch event.kind {
        case .stressTick:
            NieNieHapticsEngine.shared.playStressTick(intensity: event.intensity)
        case .microCrack, .majorCrack:
            NieNieHapticsEngine.shared.playCrackSnap(hardness: selectedSpecimen.hardness)
        case .shatter:
            NieNieHapticsEngine.shared.playShatterBurst(intensity: event.intensity)
        case .sliceComplete:
            NieNieHapticsEngine.shared.playKnifeSliceGrain(resistance: selectedSpecimen.hardness)
        case .carveCurl:
            NieNieHapticsEngine.shared.playCarveCurlTick()
        case .brassTap:
            NieNieHapticsEngine.shared.playBrassTap(hardness: selectedSpecimen.hardness)
        case .rollerCrush:
            NieNieHapticsEngine.shared.playRollerRumbleTick(intensity: event.intensity)
        case .cellPop:
            let pitchNorm = TactilePhysicsEngine.clamped(0.5 + event.pitchOffset, min: 0.0, max: 1.0, fallback: 0.55)
            NieNieHapticsEngine.shared.playBubblePop(pitchNorm: pitchNorm)
        }
    }

    private func commitCompletedSessionIfNeeded() {
        guard hasCommittedCurrentSession == false else { return }
        hasCommittedCurrentSession = true

        let record = CompletedCrushRecord(
            specimenID: selectedSpecimen.id,
            toolRawValue: activeTool.rawValue,
            studioRawValue: studio.rawValue,
            tingleScore: max(1, session.tingleScore),
            comboPeak: max(1, session.comboCount),
            crackCount: session.crackCount,
            slicesCompleted: session.slicesCompleted,
            durationSeconds: max(0.5, session.elapsedSeconds)
        )
        latestRecord = record

        let slowMoTriggered = slowMoOnShatter && session.isSlowMoActive

        if isUITesting {
            crushRecords.insert(record, at: 0)
            entitlements.totalSpecimensCrushed += 1
            entitlements.bestComboEver = max(entitlements.bestComboEver, record.comboPeak)
            entitlements.visitedStudioRawValues.insert(studio.rawValue)
            entitlements.usedToolRawValues.insert(activeTool.rawValue)
            if slowMoTriggered {
                entitlements.slowMoTriggerCount += 1
            }
            if audioSettings.binauralWidth >= 0.70 {
                entitlements.binauralWideCrushCount += 1
            }
            let eval = NieNiePersistence.evaluateAchievements(
                records: crushRecords,
                entitlements: entitlements,
                existing: achievements
            )
            achievements = eval.updated
        } else {
            let commit = NieNiePersistence.recordCompletedCrush(
                record,
                slowMoTriggered: slowMoTriggered,
                binauralWidthUsed: audioSettings.binauralWidth,
                in: storageDirectory
            )
            crushRecords = commit.records
            entitlements = commit.entitlements
            achievements = commit.achievements
            reloadWidgetsIfLiveStore()

            if let firstUnlocked = commit.newlyUnlockedAchievements.first {
                playUnlockCelebration()
                let badgeTitle = firstUnlocked.title(isChinese: language.isChinese)
                showToast(
                    NieNieL10n.t("解锁成就：\(badgeTitle)", "Achievement Unlocked: \(badgeTitle)", language)
                )
            }
        }
    }

    private func applyVerifiedPurchaseEntitlement(productID: String, showToast shouldToast: Bool) {
        let validSKUs = Set(NieNieCatalog.allIAPProductIDs)
        guard validSKUs.contains(productID) else { return }

        if isUITesting {
            entitlements.unlockedProductIDs.insert(productID)
            if productID == NieNieCatalog.allAccessProductID {
                entitlements.allAccessVaultUnlocked = true
            }
        } else {
            entitlements = NieNiePersistence.grantPurchasedProduct(
                productID: productID,
                in: storageDirectory
            )
            let snapshot = NieNiePersistence.buildWidgetSnapshot(
                records: crushRecords,
                entitlements: entitlements,
                achievements: achievements,
                preferences: currentPreferencesSnapshot()
            )
            _ = NieNiePersistence.writeWidgetSnapshot(snapshot, to: storageDirectory)
            reloadWidgetsIfLiveStore()
        }

        if session.isTrialPreviewActive, isSpecimenUnlocked(selectedSpecimen) {
            session.trialSecondsRemaining = nil
        }

        playUnlockCelebration()
        if shouldToast {
            showToast(NieNieL10n.IAP.purchaseSuccess(language))
        }
    }

    private func ensureAudioReadyForInteraction() {
        guard enableHardwareAudio, isUITesting == false else { return }
        if audioEngine.isRunning == false {
            audioEngine.resumeIfNeeded()
            isAudioRunning = audioEngine.isRunning
        }
    }

    private func playUnlockCelebration() {
        if enableHardwareAudio, isUITesting == false {
            audioEngine.triggerUnlockChime()
        }
        if hapticsEnabled, isUITesting == false {
            NieNieHapticsEngine.shared.playUnlockChime()
        }
    }

    private func playSelectionHapticIfAllowed() {
        guard hapticsEnabled, isUITesting == false else { return }
        NieNieHapticsEngine.shared.playSelection()
    }

    private func currentPreferencesSnapshot() -> NieNiePreferences {
        let persistSpecimenID = isSpecimenUnlocked(selectedSpecimen)
            ? selectedSpecimen.id
            : NieNieCatalog.defaultSpecimen.id
        return NieNiePreferences(
            languageRawValue: language.rawValue,
            themeModeRawValue: themeMode.rawValue,
            studioRawValue: studio.rawValue,
            qualityTierRawValue: qualityTier.rawValue,
            hapticsEnabled: hapticsEnabled,
            slowMoOnShatter: slowMoOnShatter,
            showSpectrogram: showSpectrogram,
            selectedSpecimenID: persistSpecimenID,
            hasCompletedOnboarding: hasCompletedOnboarding
        )
    }

    private func persistPreferencesIfAllowed() {
        guard isUITesting == false else { return }
        _ = NieNiePersistence.savePreferences(currentPreferencesSnapshot(), to: storageDirectory)
    }

    private func applyAndPersistAudioSettings() {
        audioEngine.applySettings(audioSettings)
        guard isUITesting == false else { return }
        _ = NieNiePersistence.saveAudioSettings(audioSettings, to: storageDirectory)
    }

    private func reloadWidgetsIfLiveStore() {
        guard isUITesting == false, storageDirectory == nil else { return }
        WidgetCenter.shared.reloadAllTimelines()
    }

    private func refreshThermalState() {
        let state = ProcessInfo.processInfo.thermalState
        isThermalThrottled = (state == .serious || state == .critical)
    }

    private func showToast(_ message: String) {
        toastBanner = message
        let task = Task { @MainActor [weak self] in
            try? await Task.sleep(nanoseconds: 2_600_000_000)
            guard Task.isCancelled == false, let self else { return }
            if self.toastBanner == message {
                self.toastBanner = nil
            }
        }
        toastTaskBox.replace(with: task)
    }

    private func resolvedCellIndex(
        fingerX: Double,
        fingerY: Double,
        allowNearestFallback: Bool
    ) -> Int {
        let total = max(1, session.totalCells)
        guard total > 1 else { return 0 }

        let columns = max(1, Int(ceil(sqrt(Double(total)))))
        let rows = max(1, Int(ceil(Double(total) / Double(columns))))
        let normX = TactilePhysicsEngine.clamped((fingerX + 1.0) * 0.5, min: 0.0, max: 0.9999)
        let normY = TactilePhysicsEngine.clamped((fingerY + 1.0) * 0.5, min: 0.0, max: 0.9999)
        let col = min(columns - 1, max(0, Int(floor(normX * Double(columns)))))
        let row = min(rows - 1, max(0, Int(floor(normY * Double(rows)))))
        let candidate = min(total - 1, row * columns + col)

        if session.poppedMask.indices.contains(candidate), session.poppedMask[candidate] == false {
            return candidate
        }
        guard allowNearestFallback else {
            return candidate
        }

        var bestIndex = candidate
        var bestDistSq = Double.greatestFiniteMagnitude
        for idx in 0..<min(total, session.poppedMask.count) where session.poppedMask[idx] == false {
            let r = idx / columns
            let c = idx % columns
            let dc = Double(c - col)
            let dr = Double(r - row)
            let distSq = (dc * dc) + (dr * dr)
            if distSq < bestDistSq {
                bestDistSq = distSq
                bestIndex = idx
            }
        }
        return bestIndex
    }

    // MARK: - Private UITest Launch Seeding & Synthetic Spectrogram

    private func seedUITestHistoryInMemory() {
        let now = Date()
        let day: TimeInterval = 86_400
        let seeded: [CompletedCrushRecord] = [
            CompletedCrushRecord(
                specimenID: "frozen_grape",
                toolRawValue: TactileTool.pinchCrush.rawValue,
                studioRawValue: StudioEnvironment.midnightSlate.rawValue,
                tingleScore: 96,
                comboPeak: 18,
                crackCount: 7,
                slicesCompleted: 0,
                durationSeconds: 11.4,
                createdAt: now.addingTimeInterval(-300),
                isPinnedFavorite: true
            ),
            CompletedCrushRecord(
                specimenID: "crystal_ice_cube",
                toolRawValue: TactileTool.brassSpoon.rawValue,
                studioRawValue: StudioEnvironment.midnightSlate.rawValue,
                tingleScore: 94,
                comboPeak: 14,
                crackCount: 6,
                slicesCompleted: 0,
                durationSeconds: 9.8,
                createdAt: now.addingTimeInterval(-3600),
                isPinnedFavorite: true
            ),
            CompletedCrushRecord(
                specimenID: "raw_honeycomb",
                toolRawValue: TactileTool.hinokiKnife.rawValue,
                studioRawValue: StudioEnvironment.kyotoHinoki.rawValue,
                tingleScore: 92,
                comboPeak: 19,
                crackCount: 4,
                slicesCompleted: 8,
                durationSeconds: 14.2,
                createdAt: now.addingTimeInterval(-day),
                isPinnedFavorite: false
            ),
            CompletedCrushRecord(
                specimenID: "creme_brulee_crust",
                toolRawValue: TactileTool.brassSpoon.rawValue,
                studioRawValue: StudioEnvironment.patisserieMarble.rawValue,
                tingleScore: 95,
                comboPeak: 12,
                crackCount: 5,
                slicesCompleted: 0,
                durationSeconds: 8.6,
                createdAt: now.addingTimeInterval(-day - 1800),
                isPinnedFavorite: false
            ),
            CompletedCrushRecord(
                specimenID: "tactile_bubble_wrap",
                toolRawValue: TactileTool.burstPop.rawValue,
                studioRawValue: StudioEnvironment.velvetBooth.rawValue,
                tingleScore: 91,
                comboPeak: 25,
                crackCount: 0,
                slicesCompleted: 0,
                durationSeconds: 16.5,
                createdAt: now.addingTimeInterval(-day * 2),
                isPinnedFavorite: false
            ),
            CompletedCrushRecord(
                specimenID: "kinetic_sand_brick",
                toolRawValue: TactileTool.carvingBlade.rawValue,
                studioRawValue: StudioEnvironment.kyotoHinoki.rawValue,
                tingleScore: 89,
                comboPeak: 11,
                crackCount: 2,
                slicesCompleted: 10,
                durationSeconds: 12.1,
                createdAt: now.addingTimeInterval(-day * 3),
                isPinnedFavorite: false
            )
        ]

        crushRecords = seeded
        latestRecord = seeded.first
        entitlements.totalSpecimensCrushed = max(entitlements.totalSpecimensCrushed, seeded.count)
        entitlements.bestComboEver = max(entitlements.bestComboEver, 25)
        entitlements.slowMoTriggerCount = max(entitlements.slowMoTriggerCount, 4)
        entitlements.binauralWideCrushCount = max(entitlements.binauralWideCrushCount, 6)
        entitlements.favoriteSpecimenIDs.formUnion(["frozen_grape", "crystal_ice_cube", "raw_honeycomb"])
        for rec in seeded {
            entitlements.visitedStudioRawValues.insert(rec.studioRawValue)
            entitlements.usedToolRawValues.insert(rec.toolRawValue)
        }

        let eval = NieNiePersistence.evaluateAchievements(
            records: seeded,
            entitlements: entitlements,
            existing: achievements,
            now: now
        )
        achievements = eval.updated
    }

    private func applyUITestProgress(mode: String) {
        hasSeededUITestProgress = true
        hasSeededUITestSpectrum = true

        var state = TactileSessionState.fresh(for: selectedSpecimen, tool: activeTool)

        if mode == "shattered" {
            state.stressFraction = 1.0
            state.fractureProgress = 1.0
            state.isDestroyed = true
            state.crackCount = max(6, selectedSpecimen.targetTapStrikes)
            state.slicesCompleted = (activeTool == .hinokiKnife) ? selectedSpecimen.defaultSliceCount : 0
            state.shavingsCurled = (activeTool == .carvingBlade) ? selectedSpecimen.targetCarvingCurls : 0
            state.poppedMask = Array(repeating: true, count: state.totalCells)
            state.cellsPopped = state.totalCells
            state.comboCount = 14
            state.elapsedSeconds = 9.2
            state.peakDecibelNorm = 0.96
            state.lastFingerX = 0.22
            state.lastFingerY = 0.06
            state.slowMoRemainingSeconds = slowMoOnShatter ? 0.65 : 0.0
            state.tingleScore = TactilePhysicsEngine.computeTingleScore(state: state, specimen: selectedSpecimen)
            session = state
            burstCounter = max(burstCounter + 1, 6)
            lastImpulseKindRaw = TactileImpulseEvent.Kind.shatter.rawValue
            lastImpulseIntensity = 0.96

            if latestRecord == nil {
                latestRecord = CompletedCrushRecord(
                    specimenID: selectedSpecimen.id,
                    toolRawValue: activeTool.rawValue,
                    studioRawValue: studio.rawValue,
                    tingleScore: max(88, state.tingleScore),
                    comboPeak: state.comboCount,
                    crackCount: state.crackCount,
                    slicesCompleted: state.slicesCompleted,
                    durationSeconds: state.elapsedSeconds
                )
            }
            spectrum = makeSyntheticSpectrum(for: selectedSpecimen.acousticProfile, intensity: 0.94, pan: 0.22)
            return
        }

        // Default realistic "mid" progress tailored to the active tactile tool.
        switch activeTool {
        case .pinchCrush:
            state.stressFraction = 0.68
            state.fractureProgress = 0.68
            state.crackCount = 3
            state.comboCount = 6
            lastImpulseKindRaw = TactileImpulseEvent.Kind.microCrack.rawValue
            lastImpulseIntensity = 0.74
        case .brassSpoon:
            state.tapDamageAccumulator = 0.64
            state.stressFraction = 0.64
            state.fractureProgress = 0.64
            state.crackCount = 4
            state.comboCount = 5
            lastImpulseKindRaw = TactileImpulseEvent.Kind.brassTap.rawValue
            lastImpulseIntensity = 0.80
        case .hinokiKnife:
            let halfSlices = max(2, selectedSpecimen.defaultSliceCount / 2)
            state.slicesCompleted = halfSlices
            state.fractureProgress = Double(halfSlices) / Double(max(1, selectedSpecimen.defaultSliceCount))
            state.stressFraction = state.fractureProgress * 0.85
            state.comboCount = halfSlices + 2
            lastImpulseKindRaw = TactileImpulseEvent.Kind.sliceComplete.rawValue
            lastImpulseIntensity = 0.78
        case .carvingBlade:
            let halfCurls = max(3, selectedSpecimen.targetCarvingCurls / 2)
            state.shavingsCurled = halfCurls
            state.fractureProgress = Double(halfCurls) / Double(max(1, selectedSpecimen.targetCarvingCurls))
            state.stressFraction = state.fractureProgress * 0.80
            state.comboCount = halfCurls + 2
            lastImpulseKindRaw = TactileImpulseEvent.Kind.carveCurl.rawValue
            lastImpulseIntensity = 0.75
        case .walnutRoller:
            state.rollerWaveAccumulator = 0.58
            state.fractureProgress = 0.58
            state.stressFraction = 0.58
            state.crackCount = 5
            state.comboCount = 8
            lastImpulseKindRaw = TactileImpulseEvent.Kind.rollerCrush.rawValue
            lastImpulseIntensity = 0.78
        case .burstPop:
            let popTarget = max(1, state.totalCells / 2)
            var mask = Array(repeating: false, count: state.totalCells)
            for idx in 0..<min(popTarget, mask.count) {
                mask[idx] = true
            }
            state.poppedMask = mask
            state.cellsPopped = mask.filter { $0 }.count
            state.fractureProgress = Double(state.cellsPopped) / Double(max(1, state.totalCells))
            state.stressFraction = state.fractureProgress
            state.comboCount = max(4, state.cellsPopped)
            lastImpulseKindRaw = TactileImpulseEvent.Kind.cellPop.rawValue
            lastImpulseIntensity = 0.82
        }

        state.elapsedSeconds = 6.4
        state.peakDecibelNorm = 0.82
        state.lastFingerX = -0.18
        state.lastFingerY = 0.08
        state.tingleScore = TactilePhysicsEngine.computeTingleScore(state: state, specimen: selectedSpecimen)
        session = state
        burstCounter = max(burstCounter + 1, 3)
        spectrum = makeSyntheticSpectrum(for: selectedSpecimen.acousticProfile, intensity: 0.82, pan: -0.18)
    }

    private func routeLaunchSheet(_ raw: String) {
        switch raw {
        case "vault", "specimenvault":
            presentSheet(.specimenVault)
        case "studio", "studiopicker":
            presentSheet(.studioPicker)
        case "settings", "audiographicssettings":
            presentSheet(.audioGraphicsSettings)
        case "summary", "crushsummary":
            ensureSyntheticRecordForSheetPreview()
            presentSheet(.crushSummary)
        case "export", "exportcard":
            ensureSyntheticRecordForSheetPreview()
            presentSheet(.exportCard)
        case "jar", "history", "historyjar":
            presentSheet(.historyJar)
        case "achievements":
            presentSheet(.achievements)
        case "paywall", "vaultpaywall":
            let target: ASMRSpecimen?
            if selectedSpecimen.isFree == false {
                target = selectedSpecimen
            } else {
                target = NieNieCatalog.specimen(id: "lavender_artisan_soap")
                    ?? NieNieCatalog.premiumSpecimens.first
            }
            presentPaywall(for: target)
        case "changelog":
            presentSheet(.changelog)
        default:
            break
        }
    }

    private func ensureSyntheticRecordForSheetPreview() {
        guard latestRecord == nil else { return }
        latestRecord = CompletedCrushRecord(
            specimenID: selectedSpecimen.id,
            toolRawValue: activeTool.rawValue,
            studioRawValue: studio.rawValue,
            tingleScore: max(92, session.tingleScore),
            comboPeak: max(14, session.comboCount),
            crackCount: max(6, session.crackCount),
            slicesCompleted: session.slicesCompleted,
            durationSeconds: max(8.4, session.elapsedSeconds)
        )
    }

    private func makeSyntheticSpectrum(
        for profile: AcousticProfile,
        intensity: Double,
        pan: Double
    ) -> ASMRSpectrumSnapshot {
        guard audioSettings.muted == false else {
            return ASMRSpectrumSnapshot(isMuted: true)
        }

        let safeIntensity = TactilePhysicsEngine.clamped(intensity, min: 0.1, max: 1.0, fallback: 0.72)
        let effectivePan = TactilePhysicsEngine.clamped(
            pan * audioSettings.binauralWidth,
            min: -1.0,
            max: 1.0,
            fallback: 0.0
        )

        let centerBand: Double
        let spread: Double
        let peakHz: Double
        switch profile {
        case .crystalIce:
            centerBand = 17.5; spread = 4.2; peakHz = 6400
        case .frozenFruit:
            centerBand = 13.5; spread = 5.6; peakHz = 3600
        case .sugarGlass:
            centerBand = 18.5; spread = 3.8; peakHz = 7200
        case .wetHoneycomb:
            centerBand = 7.0; spread = 4.6; peakHz = 1150
        case .powderyChalk:
            centerBand = 10.5; spread = 6.4; peakHz = 2100
        case .crispyBakery:
            centerBand = 12.5; spread = 5.0; peakHz = 2900
        case .soapCarving:
            centerBand = 15.0; spread = 4.0; peakHz = 4600
        case .granularSand:
            centerBand = 12.0; spread = 5.8; peakHz = 2600
        case .crispBotanical:
            centerBand = 11.0; spread = 5.2; peakHz = 2400
        case .airyFoam:
            centerBand = 14.0; spread = 6.5; peakHz = 3900
        case .bubblePop:
            centerBand = 8.5; spread = 4.0; peakHz = 980
        case .ceramicMineral:
            centerBand = 16.5; spread = 4.4; peakHz = 5600
        }

        var bands = [Double](repeating: 0.0, count: ASMRSpectrumSnapshot.bandCount)
        for idx in 0..<ASMRSpectrumSnapshot.bandCount {
            let d = (Double(idx) - centerBand) / spread
            let envelope = exp(-0.5 * d * d)
            let harmonicRipple = 0.78 + 0.22 * sin(Double(idx) * 1.35 + safeIntensity * 4.0)
            let proximityLift = (idx >= 14) ? (1.0 + audioSettings.earProximityBoost * 0.22) : 1.0
            let eqTilt: Double
            switch eqPreset {
            case .standardMacro:
                eqTilt = 1.0
            case .ultraCloseWhisper:
                eqTilt = (idx >= 14) ? 1.20 : (idx <= 5 ? 0.90 : 1.02)
            case .subZeroCrisp:
                eqTilt = (idx >= 16) ? 1.26 : (idx <= 6 ? 0.86 : 1.04)
            case .deepRelaxBass:
                eqTilt = (idx <= 7) ? 1.30 : (idx >= 18 ? 0.65 : 0.96)
            }
            let raw = safeIntensity * envelope * harmonicRipple * proximityLift * eqTilt * audioSettings.asmrVolume
            bands[idx] = TactilePhysicsEngine.clamped(raw, min: 0.04, max: 1.0, fallback: 0.0)
        }

        let angle = (effectivePan + 1.0) * Double.pi * 0.25
        let leftGain = cos(angle)
        let rightGain = sin(angle)
        let leftLevel = TactilePhysicsEngine.clamped(
            safeIntensity * leftGain * 0.94 * audioSettings.asmrVolume,
            min: 0.0,
            max: 1.0
        )
        let rightLevel = TactilePhysicsEngine.clamped(
            safeIntensity * rightGain * 0.94 * audioSettings.asmrVolume,
            min: 0.0,
            max: 1.0
        )

        let shapedPeakHz: Double
        switch eqPreset {
        case .standardMacro:
            shapedPeakHz = peakHz
        case .ultraCloseWhisper:
            shapedPeakHz = peakHz * 1.08
        case .subZeroCrisp:
            shapedPeakHz = peakHz * 1.14
        case .deepRelaxBass:
            shapedPeakHz = max(180.0, peakHz * 0.72)
        }

        return ASMRSpectrumSnapshot(
            bands: bands,
            leftLevel: leftLevel,
            rightLevel: rightLevel,
            peakFrequencyHz: shapedPeakHz,
            activePan: effectivePan,
            isMuted: false
        )
    }

    private func decaySyntheticSpectrum(dt: Double) {
        let decayRate: Double = (activeSheet == .audioGraphicsSettings) ? 1.8 : 6.5
        let factor = exp(-dt * decayRate)
        let decayedBands = spectrum.bands.map { val -> Double in
            let next = val * factor
            return next < 0.008 ? 0.0 : next
        }
        let nextLeft = (spectrum.leftLevel * factor) < 0.008 ? 0.0 : (spectrum.leftLevel * factor)
        let nextRight = (spectrum.rightLevel * factor) < 0.008 ? 0.0 : (spectrum.rightLevel * factor)
        let peakHz = (nextLeft > 0.0 || nextRight > 0.0) ? spectrum.peakFrequencyHz : 0.0
        spectrum = ASMRSpectrumSnapshot(
            bands: decayedBands,
            leftLevel: nextLeft,
            rightLevel: nextRight,
            peakFrequencyHz: peakHz,
            activePan: spectrum.activePan * factor,
            isMuted: false
        )
    }
}
