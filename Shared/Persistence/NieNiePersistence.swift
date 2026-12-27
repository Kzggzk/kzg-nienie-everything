import Foundation

// MARK: - Crush Commit Result

public struct NieNieCrushCommitResult: Equatable, Hashable, Sendable {
    public let records: [CompletedCrushRecord]
    public let entitlements: NieNieVaultEntitlements
    public let achievements: [NieNieAchievementProgress]
    public let widgetSnapshot: NieNieWidgetSnapshot
    public let newlyUnlockedAchievements: [NieNieAchievement]
    public let didPersistSuccessfully: Bool

    public init(
        records: [CompletedCrushRecord],
        entitlements: NieNieVaultEntitlements,
        achievements: [NieNieAchievementProgress],
        widgetSnapshot: NieNieWidgetSnapshot,
        newlyUnlockedAchievements: [NieNieAchievement],
        didPersistSuccessfully: Bool
    ) {
        self.records = records
        self.entitlements = entitlements
        self.achievements = achievements
        self.widgetSnapshot = widgetSnapshot
        self.newlyUnlockedAchievements = newlyUnlockedAchievements
        self.didPersistSuccessfully = didPersistSuccessfully
    }
}

// MARK: - Atomic JSON Persistence (Zero Launch Disk Writes, 500-Record Cap, CA92.1 Privacy-Clean)

public enum NieNiePersistence: Sendable {
    public static let maxStoredRecords: Int = 500
    public static let maxWidgetSnapshotBytes: Int = 4096
    public static let appGroupIdentifier: String = "group.com.kzg.nienie"

    private static let folderName: String = "NieNieEverything"
    private static let recordsFileName: String = "nienie_crush_records_v1.json"
    private static let preferencesFileName: String = "nienie_preferences_v1.json"
    private static let audioSettingsFileName: String = "nienie_audio_settings_v1.json"
    private static let entitlementsFileName: String = "nienie_entitlements_v1.json"
    private static let achievementsFileName: String = "nienie_achievements_v1.json"
    private static let widgetSnapshotFileName: String = "nienie_widget_snapshot_v1.json"

    private final class WidgetContainerBox: @unchecked Sendable {
        let directoryURL: URL?

        init() {
            // Opt-in via Info.plist so standard single-container builds emit zero containermanagerd warnings.
            let enabled = (Bundle.main.object(forInfoDictionaryKey: "NieNieAppGroupEnabled") as? Bool) ?? false
            if enabled {
                self.directoryURL = FileManager.default.containerURL(
                    forSecurityApplicationGroupIdentifier: NieNiePersistence.appGroupIdentifier
                )
            } else {
                self.directoryURL = nil
            }
        }
    }

    private static let widgetContainerBox = WidgetContainerBox()

    // MARK: - Completed Crush Records ([CompletedCrushRecord], Capped at 500)

    /// Read-only loader (strictly zero disk writes on cold start).
    public static func loadCrushRecords(from directory: URL? = nil) -> [CompletedCrushRecord] {
        guard let url = dataFileURL(fileName: recordsFileName, in: directory),
              let decoded: [CompletedCrushRecord] = readJSON(from: url) else {
            return []
        }
        return sanitizeRecords(decoded)
    }

    @discardableResult
    public static func saveCrushRecords(
        _ records: [CompletedCrushRecord],
        to directory: URL? = nil
    ) -> Bool {
        let cleaned = sanitizeRecords(records)
        guard let url = dataFileURL(fileName: recordsFileName, in: directory) else {
            return false
        }
        return writeJSONAtomically(cleaned, to: url)
    }

    @discardableResult
    public static func togglePinFavorite(
        recordID: UUID,
        in directory: URL? = nil
    ) -> [CompletedCrushRecord] {
        var records = loadCrushRecords(from: directory)
        if let index = records.firstIndex(where: { $0.id == recordID }) {
            records[index].isPinnedFavorite.toggle()
            _ = saveCrushRecords(records, to: directory)
        }
        return records
    }

    @discardableResult
    public static func deleteCrushRecord(
        recordID: UUID,
        in directory: URL? = nil
    ) -> [CompletedCrushRecord] {
        var records = loadCrushRecords(from: directory)
        records.removeAll { $0.id == recordID }
        _ = saveCrushRecords(records, to: directory)
        return records
    }

    // MARK: - Preferences

    /// Read-only loader (zero launch disk writes).
    public static func loadPreferences(from directory: URL? = nil) -> NieNiePreferences {
        guard let url = dataFileURL(fileName: preferencesFileName, in: directory),
              let decoded: NieNiePreferences = readJSON(from: url) else {
            return NieNiePreferences.defaultPreferences
        }
        return sanitizePreferences(decoded)
    }

    @discardableResult
    public static func savePreferences(
        _ preferences: NieNiePreferences,
        to directory: URL? = nil
    ) -> Bool {
        let cleaned = sanitizePreferences(preferences)
        guard let url = dataFileURL(fileName: preferencesFileName, in: directory) else {
            return false
        }
        return writeJSONAtomically(cleaned, to: url)
    }

    // MARK: - Audio Settings

    /// Read-only loader (zero launch disk writes).
    public static func loadAudioSettings(from directory: URL? = nil) -> NieNieAudioSettings {
        guard let url = dataFileURL(fileName: audioSettingsFileName, in: directory),
              let decoded: NieNieAudioSettings = readJSON(from: url) else {
            return NieNieAudioSettings.defaultSettings
        }
        return sanitizeAudioSettings(decoded)
    }

    @discardableResult
    public static func saveAudioSettings(
        _ settings: NieNieAudioSettings,
        to directory: URL? = nil
    ) -> Bool {
        let cleaned = sanitizeAudioSettings(settings)
        guard let url = dataFileURL(fileName: audioSettingsFileName, in: directory) else {
            return false
        }
        return writeJSONAtomically(cleaned, to: url)
    }

    // MARK: - Vault Entitlements

    /// Read-only loader (zero launch disk writes).
    public static func loadEntitlements(from directory: URL? = nil) -> NieNieVaultEntitlements {
        guard let url = dataFileURL(fileName: entitlementsFileName, in: directory),
              let decoded: NieNieVaultEntitlements = readJSON(from: url) else {
            return NieNieVaultEntitlements.starter
        }
        return sanitizeEntitlements(decoded)
    }

    @discardableResult
    public static func saveEntitlements(
        _ entitlements: NieNieVaultEntitlements,
        to directory: URL? = nil
    ) -> Bool {
        let cleaned = sanitizeEntitlements(entitlements)
        guard let url = dataFileURL(fileName: entitlementsFileName, in: directory) else {
            return false
        }
        return writeJSONAtomically(cleaned, to: url)
    }

    @discardableResult
    public static func toggleFavoriteSpecimen(
        specimenID: String,
        in directory: URL? = nil
    ) -> NieNieVaultEntitlements {
        var entitlements = loadEntitlements(from: directory)
        guard NieNieCatalog.specimen(id: specimenID) != nil else {
            return entitlements
        }
        if entitlements.favoriteSpecimenIDs.contains(specimenID) {
            entitlements.favoriteSpecimenIDs.remove(specimenID)
        } else {
            entitlements.favoriteSpecimenIDs.insert(specimenID)
        }
        _ = saveEntitlements(entitlements, to: directory)
        return entitlements
    }

    @discardableResult
    public static func grantPurchasedProduct(
        productID: String,
        in directory: URL? = nil
    ) -> NieNieVaultEntitlements {
        var entitlements = loadEntitlements(from: directory)
        let validSKUs = Set(NieNieCatalog.allIAPProductIDs)
        if validSKUs.contains(productID) {
            entitlements.unlockedProductIDs.insert(productID)
            if productID == NieNieCatalog.allAccessProductID {
                entitlements.allAccessVaultUnlocked = true
            }
            _ = saveEntitlements(entitlements, to: directory)
        }
        return entitlements
    }

    @discardableResult
    public static func syncStoreKitEntitlements(
        purchasedProductIDs: Set<String>,
        in directory: URL? = nil
    ) -> NieNieVaultEntitlements {
        var entitlements = loadEntitlements(from: directory)
        let validSKUs = Set(NieNieCatalog.allIAPProductIDs)
        let filtered = purchasedProductIDs.intersection(validSKUs)
        entitlements.unlockedProductIDs = filtered
        entitlements.allAccessVaultUnlocked = filtered.contains(NieNieCatalog.allAccessProductID)
        _ = saveEntitlements(entitlements, to: directory)

        let records = loadCrushRecords(from: directory)
        let achievements = loadAchievements(from: directory)
        let prefs = loadPreferences(from: directory)
        let snapshot = buildWidgetSnapshot(
            records: records,
            entitlements: entitlements,
            achievements: achievements,
            preferences: prefs
        )
        _ = writeWidgetSnapshot(snapshot, to: directory)
        return entitlements
    }

    // MARK: - Achievements (All 16 Milestones in Canonical Order)

    /// Read-only loader (zero launch disk writes). Always returns all 16 achievements in canonical order.
    public static func loadAchievements(from directory: URL? = nil) -> [NieNieAchievementProgress] {
        guard let url = dataFileURL(fileName: achievementsFileName, in: directory),
              let decoded: [NieNieAchievementProgress] = readJSON(from: url) else {
            return defaultAchievementProgressList()
        }
        return normalizeAchievements(decoded)
    }

    @discardableResult
    public static func saveAchievements(
        _ achievements: [NieNieAchievementProgress],
        to directory: URL? = nil
    ) -> Bool {
        let normalized = normalizeAchievements(achievements)
        guard let url = dataFileURL(fileName: achievementsFileName, in: directory) else {
            return false
        }
        return writeJSONAtomically(normalized, to: url)
    }

    public static func defaultAchievementProgressList() -> [NieNieAchievementProgress] {
        NieNieAchievement.allCases.map { NieNieAchievementProgress(achievement: $0) }
    }

    /// Recomputes progress across all 16 milestones without ever revoking previously unlocked badges.
    public static func evaluateAchievements(
        records: [CompletedCrushRecord],
        entitlements: NieNieVaultEntitlements,
        existing: [NieNieAchievementProgress],
        now: Date = Date()
    ) -> (updated: [NieNieAchievementProgress], newlyUnlocked: [NieNieAchievement]) {
        var existingByKey: [NieNieAchievement: NieNieAchievementProgress] = [:]
        for item in existing {
            existingByKey[item.achievement] = item
        }

        let totalCrushes = max(records.count, entitlements.totalSpecimensCrushed)
        var frostCount = 0
        var sugarCount = 0
        var knifeCount = 0
        var carveCount = 0
        var popCount = 0
        var maxRecordCombo = 0

        var visitedStudios = Set<String>()
        for raw in entitlements.visitedStudioRawValues where StudioEnvironment(rawValue: raw) != nil {
            visitedStudios.insert(raw)
        }

        var usedTools = Set<String>()
        for raw in entitlements.usedToolRawValues where TactileTool(rawValue: raw) != nil {
            usedTools.insert(raw)
        }

        var freeSpecimensCrushed = Set<String>()
        var highTingleSpecimens = Set<String>()

        for record in records {
            maxRecordCombo = max(maxRecordCombo, record.comboPeak)
            if StudioEnvironment(rawValue: record.studioRawValue) != nil {
                visitedStudios.insert(record.studioRawValue)
            }
            if TactileTool(rawValue: record.toolRawValue) != nil {
                usedTools.insert(record.toolRawValue)
            }

            switch record.tool {
            case .hinokiKnife:
                knifeCount += 1
            case .carvingBlade:
                carveCount += 1
            case .burstPop:
                popCount += 1
            case .pinchCrush, .brassSpoon, .walnutRoller:
                break
            }

            if let specimen = NieNieCatalog.specimen(id: record.specimenID) {
                if specimen.family == .frostIce {
                    frostCount += 1
                }
                if specimen.family == .sugarGlass {
                    sugarCount += 1
                }
                if specimen.isFree {
                    freeSpecimensCrushed.insert(specimen.id)
                }
                if record.tingleScore >= 88 {
                    highTingleSpecimens.insert(specimen.id)
                }
            }
        }

        let bestCombo = max(entitlements.bestComboEver, maxRecordCombo)
        let slowMoCount = entitlements.slowMoTriggerCount
        let binauralCount = entitlements.binauralWideCrushCount

        var updatedList: [NieNieAchievementProgress] = []
        updatedList.reserveCapacity(NieNieAchievement.allCases.count)
        var newlyUnlocked: [NieNieAchievement] = []

        for achievement in NieNieAchievement.allCases {
            let previous = existingByKey[achievement]
            let computedValue: Int
            switch achievement {
            case .firstCrunch, .tenCrushes, .fiftyCrushes, .hundredCrushes:
                computedValue = totalCrushes
            case .frostMaster:
                computedValue = frostCount
            case .knifeVirtuoso:
                computedValue = knifeCount
            case .soapSculptor:
                computedValue = carveCount
            case .sugarBreaker:
                computedValue = sugarCount
            case .bubblePopper:
                computedValue = popCount
            case .binauralExplorer:
                computedValue = binauralCount
            case .comboTwenty:
                computedValue = bestCombo
            case .slowMoCollector:
                computedValue = slowMoCount
            case .allFourStudios:
                computedValue = visitedStudios.count
            case .allSixTools:
                computedValue = usedTools.count
            case .freeTwelveComplete:
                computedValue = freeSpecimensCrushed.count
            case .asmrGrandmaster:
                computedValue = highTingleSpecimens.count
            }

            let bestValue = max(previous?.currentValue ?? 0, computedValue)
            let wasUnlocked = previous?.isUnlocked ?? false
            let nowUnlocked = wasUnlocked || bestValue >= achievement.targetCount
            let unlockedAt: Date?
            if wasUnlocked {
                unlockedAt = previous?.unlockedAt ?? now
            } else if nowUnlocked {
                unlockedAt = now
                newlyUnlocked.append(achievement)
            } else {
                unlockedAt = nil
            }

            updatedList.append(
                NieNieAchievementProgress(
                    achievement: achievement,
                    currentValue: bestValue,
                    targetValue: achievement.targetCount,
                    isUnlocked: nowUnlocked,
                    unlockedAt: unlockedAt
                )
            )
        }

        return (updatedList, newlyUnlocked)
    }

    // MARK: - Atomic End-to-End Crush Commit

    @discardableResult
    public static func recordCompletedCrush(
        _ record: CompletedCrushRecord,
        slowMoTriggered: Bool = false,
        binauralWidthUsed: Double = 0.92,
        in directory: URL? = nil,
        now: Date = Date()
    ) -> NieNieCrushCommitResult {
        var existingRecords = loadCrushRecords(from: directory)
        var entitlements = loadEntitlements(from: directory)
        let existingAchievements = loadAchievements(from: directory)
        let preferences = loadPreferences(from: directory)

        let safeSpecimenID = NieNieCatalog.resolvedSpecimen(id: record.specimenID).id
        let sanitizedRecord = CompletedCrushRecord(
            id: record.id,
            specimenID: safeSpecimenID,
            toolRawValue: record.tool.rawValue,
            studioRawValue: record.studio.rawValue,
            tingleScore: record.tingleScore,
            comboPeak: record.comboPeak,
            crackCount: record.crackCount,
            slicesCompleted: record.slicesCompleted,
            durationSeconds: record.durationSeconds,
            createdAt: record.createdAt.timeIntervalSince1970.isFinite ? record.createdAt : now,
            isPinnedFavorite: record.isPinnedFavorite
        )

        let isDuplicate = existingRecords.contains { $0.id == sanitizedRecord.id }
        if isDuplicate == false {
            existingRecords.insert(sanitizedRecord, at: 0)
            entitlements.totalSpecimensCrushed += 1
        }
        let cleanedRecords = sanitizeRecords(existingRecords)

        entitlements.bestComboEver = max(entitlements.bestComboEver, sanitizedRecord.comboPeak)
        entitlements.visitedStudioRawValues.insert(sanitizedRecord.studio.rawValue)
        entitlements.usedToolRawValues.insert(sanitizedRecord.tool.rawValue)
        if slowMoTriggered && isDuplicate == false {
            entitlements.slowMoTriggerCount += 1
        }
        let safeWidth = TactilePhysicsEngine.clamped(binauralWidthUsed, min: 0.0, max: 1.0, fallback: 0.92)
        if safeWidth >= 0.70 && isDuplicate == false {
            entitlements.binauralWideCrushCount += 1
        }

        let eval = evaluateAchievements(
            records: cleanedRecords,
            entitlements: entitlements,
            existing: existingAchievements,
            now: now
        )

        let snapshot = buildWidgetSnapshot(
            records: cleanedRecords,
            entitlements: entitlements,
            achievements: eval.updated,
            preferences: preferences,
            now: now
        )

        let wroteRecords = saveCrushRecords(cleanedRecords, to: directory)
        let wroteEntitlements = saveEntitlements(entitlements, to: directory)
        let wroteAchievements = saveAchievements(eval.updated, to: directory)
        let wroteWidget = writeWidgetSnapshot(snapshot, to: directory)

        return NieNieCrushCommitResult(
            records: cleanedRecords,
            entitlements: entitlements,
            achievements: eval.updated,
            widgetSnapshot: snapshot,
            newlyUnlockedAchievements: eval.newlyUnlocked,
            didPersistSuccessfully: wroteRecords && wroteEntitlements && wroteAchievements && wroteWidget
        )
    }

    // MARK: - WidgetKit Snapshot (< 4 KB)

    public static func buildWidgetSnapshot(
        records: [CompletedCrushRecord],
        entitlements: NieNieVaultEntitlements,
        achievements: [NieNieAchievementProgress],
        preferences: NieNiePreferences,
        now: Date = Date()
    ) -> NieNieWidgetSnapshot {
        let latest = records.first
        let lastSpecimen = NieNieCatalog.resolvedSpecimen(id: latest?.specimenID ?? preferences.selectedSpecimenID)
        let featured = NieNieCatalog.dailyFeaturedSpecimen(for: now)
        let unlockedAchievements = achievements.filter { $0.isUnlocked }.count
        let streak = calculateCrushStreakDays(records: records, now: now)
        let totalCrushes = max(records.count, entitlements.totalSpecimensCrushed)

        return NieNieWidgetSnapshot(
            updatedAt: now,
            totalCrushes: totalCrushes,
            streakDays: streak,
            bestCombo: entitlements.bestComboEver,
            unlockedSpecimensCount: NieNieCatalog.unlockedCount(entitlements: entitlements),
            totalSpecimensCount: NieNieCatalog.specimens.count,
            unlockedAchievementsCount: unlockedAchievements,
            totalAchievementsCount: NieNieAchievement.allCases.count,
            lastSpecimenID: lastSpecimen.id,
            lastSpecimenNameZH: lastSpecimen.nameZH,
            lastSpecimenNameEN: lastSpecimen.nameEN,
            lastSpecimenFamily: lastSpecimen.family,
            lastTool: latest?.tool ?? lastSpecimen.primaryTool,
            lastTingleScore: latest?.tingleScore,
            lastCrushedAt: latest?.createdAt,
            preferredStudio: preferences.studio,
            dailyFeaturedSpecimenID: featured.id,
            dailyFeaturedSpecimenNameZH: featured.nameZH,
            dailyFeaturedSpecimenNameEN: featured.nameEN,
            dailyFeaturedFamily: featured.family,
            dailyFeaturedNotesZH: Array(featured.asmrNotesZH.prefix(3)),
            dailyFeaturedNotesEN: Array(featured.asmrNotesEN.prefix(3))
        )
    }

    /// Atomic single-shot write for WidgetKit snapshot (strictly enforces `< 4 KB` budget).
    @discardableResult
    public static func writeWidgetSnapshot(
        _ snapshot: NieNieWidgetSnapshot,
        to directory: URL? = nil
    ) -> Bool {
        let encoder = makeEncoder()
        guard let data = try? encoder.encode(snapshot),
              data.count < maxWidgetSnapshotBytes else {
            return false
        }

        var wrotePrimary = false
        if let primaryURL = widgetSnapshotFileURL(in: directory) {
            wrotePrimary = writeDataAtomically(data, to: primaryURL)
        }

        var wroteShared = false
        if directory == nil,
           let sharedURL = sharedWidgetSnapshotURL() {
            wroteShared = writeDataAtomically(data, to: sharedURL)
        }

        return wrotePrimary || wroteShared
    }

    /// Read-only WidgetKit snapshot loader (strictly zero disk writes on cold read).
    public static func loadLatestWidgetSnapshot(from directory: URL? = nil) -> NieNieWidgetSnapshot {
        if let directory {
            if let url = widgetSnapshotFileURL(in: directory),
               let decoded: NieNieWidgetSnapshot = readJSON(from: url) {
                return decoded
            }
            return coldFallbackSnapshot()
        }

        let sharedSnap: NieNieWidgetSnapshot? = sharedWidgetSnapshotURL().flatMap { readJSON(from: $0) }
        let localSnap: NieNieWidgetSnapshot? = widgetSnapshotFileURL(in: nil).flatMap { readJSON(from: $0) }

        if let shared = sharedSnap, let local = localSnap {
            return shared.updatedAt >= local.updatedAt ? shared : local
        }
        if let shared = sharedSnap {
            return shared
        }
        if let local = localSnap {
            return local
        }
        return coldFallbackSnapshot()
    }

    // MARK: - Streak & Reset

    public static func calculateCrushStreakDays(
        records: [CompletedCrushRecord],
        now: Date = Date()
    ) -> Int {
        guard records.isEmpty == false else { return 0 }
        let calendar = Calendar.current
        var uniqueDays = Set<Date>()
        for record in records where record.createdAt.timeIntervalSince1970.isFinite {
            uniqueDays.insert(calendar.startOfDay(for: record.createdAt))
        }
        guard uniqueDays.isEmpty == false else { return 0 }

        var cursor = calendar.startOfDay(for: now)
        if uniqueDays.contains(cursor) == false {
            guard let yesterday = calendar.date(byAdding: .day, value: -1, to: cursor),
                  uniqueDays.contains(yesterday) else {
                return 0
            }
            cursor = yesterday
        }

        var streak = 0
        while uniqueDays.contains(cursor) {
            streak += 1
            guard let previousDay = calendar.date(byAdding: .day, value: -1, to: cursor) else {
                break
            }
            cursor = previousDay
        }
        return streak
    }

    /// Resets persisted history, achievements, preferences, audio settings, and widget cache cleanly.
    /// By default preserves verified StoreKit non-consumable purchase entitlements unless `preserveStorePurchases == false`.
    public static func resetProgress(
        preserveStorePurchases: Bool = true,
        in directory: URL? = nil
    ) {
        let existingEntitlements = preserveStorePurchases ? loadEntitlements(from: directory) : nil

        let dataFiles = [
            recordsFileName,
            preferencesFileName,
            audioSettingsFileName,
            entitlementsFileName,
            achievementsFileName
        ]
        for fileName in dataFiles {
            if let url = dataFileURL(fileName: fileName, in: directory) {
                try? FileManager.default.removeItem(at: url)
            }
        }
        if let widgetURL = widgetSnapshotFileURL(in: directory) {
            try? FileManager.default.removeItem(at: widgetURL)
        }
        if directory == nil,
           let sharedURL = sharedWidgetSnapshotURL() {
            try? FileManager.default.removeItem(at: sharedURL)
        }

        if let preserved = existingEntitlements,
           (preserved.allAccessVaultUnlocked || preserved.unlockedProductIDs.isEmpty == false) {
            let cleanEntitlements = NieNieVaultEntitlements(
                allAccessVaultUnlocked: preserved.allAccessVaultUnlocked,
                unlockedProductIDs: preserved.unlockedProductIDs
            )
            _ = saveEntitlements(cleanEntitlements, to: directory)
        }
    }

    // MARK: - Private Sanitizers

    private static func sanitizeRecords(_ records: [CompletedCrushRecord]) -> [CompletedCrushRecord] {
        var seenIDs = Set<UUID>()
        var cleaned: [CompletedCrushRecord] = []
        cleaned.reserveCapacity(Swift.min(records.count, maxStoredRecords))

        let sorted = records.sorted { lhs, rhs in
            let lTime = lhs.createdAt.timeIntervalSince1970.isFinite ? lhs.createdAt.timeIntervalSince1970 : 0.0
            let rTime = rhs.createdAt.timeIntervalSince1970.isFinite ? rhs.createdAt.timeIntervalSince1970 : 0.0
            if lTime != rTime {
                return lTime > rTime
            }
            return lhs.id.uuidString < rhs.id.uuidString
        }

        for item in sorted {
            guard seenIDs.insert(item.id).inserted else { continue }
            let safeSpecimenID = NieNieCatalog.resolvedSpecimen(id: item.specimenID).id
            let safeTool = item.tool.rawValue
            let safeStudio = item.studio.rawValue
            let safeDate = item.createdAt.timeIntervalSince1970.isFinite ? item.createdAt : Date()
            cleaned.append(
                CompletedCrushRecord(
                    id: item.id,
                    specimenID: safeSpecimenID,
                    toolRawValue: safeTool,
                    studioRawValue: safeStudio,
                    tingleScore: Swift.min(100, Swift.max(0, item.tingleScore)),
                    comboPeak: Swift.max(0, item.comboPeak),
                    crackCount: Swift.max(0, item.crackCount),
                    slicesCompleted: Swift.max(0, item.slicesCompleted),
                    durationSeconds: TactilePhysicsEngine.clamped(item.durationSeconds, min: 0.1, max: 7200.0, fallback: 5.0),
                    createdAt: safeDate,
                    isPinnedFavorite: item.isPinnedFavorite
                )
            )
            if cleaned.count >= maxStoredRecords {
                break
            }
        }
        return cleaned
    }

    private static func sanitizePreferences(_ prefs: NieNiePreferences) -> NieNiePreferences {
        var copy = prefs
        copy.studioRawValue = prefs.studio.rawValue
        copy.qualityTierRawValue = prefs.qualityTier.rawValue
        copy.languageRawValue = prefs.language.rawValue
        copy.themeModeRawValue = prefs.themeMode.rawValue
        copy.selectedSpecimenID = NieNieCatalog.resolvedSpecimen(id: prefs.selectedSpecimenID).id
        return copy
    }

    private static func sanitizeAudioSettings(_ settings: NieNieAudioSettings) -> NieNieAudioSettings {
        NieNieAudioSettings(
            asmrVolume: TactilePhysicsEngine.clamped(settings.asmrVolume, min: 0.0, max: 1.0, fallback: 0.90),
            roomAmbienceVolume: TactilePhysicsEngine.clamped(settings.roomAmbienceVolume, min: 0.0, max: 1.0, fallback: 0.35),
            binauralWidth: TactilePhysicsEngine.clamped(settings.binauralWidth, min: 0.0, max: 1.0, fallback: 0.92),
            earProximityBoost: TactilePhysicsEngine.clamped(settings.earProximityBoost, min: 0.0, max: 1.0, fallback: 0.72),
            mixWithOtherAudio: settings.mixWithOtherAudio,
            muted: settings.muted
        )
    }

    private static func sanitizeEntitlements(_ state: NieNieVaultEntitlements) -> NieNieVaultEntitlements {
        let validSKUs = Set(NieNieCatalog.allIAPProductIDs)
        let validSpecimenIDs = Set(NieNieCatalog.specimens.map { $0.id })
        let cleanedProducts = state.unlockedProductIDs.intersection(validSKUs)
        let allAccess = state.allAccessVaultUnlocked || cleanedProducts.contains(NieNieCatalog.allAccessProductID)
        let cleanedFavorites = state.favoriteSpecimenIDs.intersection(validSpecimenIDs)
        let cleanedStudios = state.visitedStudioRawValues.filter { StudioEnvironment(rawValue: $0) != nil }
        let cleanedTools = state.usedToolRawValues.filter { TactileTool(rawValue: $0) != nil }

        return NieNieVaultEntitlements(
            allAccessVaultUnlocked: allAccess,
            unlockedProductIDs: cleanedProducts,
            totalSpecimensCrushed: Swift.max(0, state.totalSpecimensCrushed),
            bestComboEver: Swift.max(0, state.bestComboEver),
            favoriteSpecimenIDs: cleanedFavorites,
            visitedStudioRawValues: cleanedStudios,
            usedToolRawValues: cleanedTools,
            slowMoTriggerCount: Swift.max(0, state.slowMoTriggerCount),
            binauralWideCrushCount: Swift.max(0, state.binauralWideCrushCount)
        )
    }

    private static func normalizeAchievements(_ items: [NieNieAchievementProgress]) -> [NieNieAchievementProgress] {
        var byKey: [NieNieAchievement: NieNieAchievementProgress] = [:]
        for item in items {
            if let existing = byKey[item.achievement] {
                let bestVal = Swift.max(existing.currentValue, item.currentValue)
                let unlocked = existing.isUnlocked || item.isUnlocked || bestVal >= item.achievement.targetCount
                byKey[item.achievement] = NieNieAchievementProgress(
                    achievement: item.achievement,
                    currentValue: bestVal,
                    targetValue: item.achievement.targetCount,
                    isUnlocked: unlocked,
                    unlockedAt: existing.unlockedAt ?? item.unlockedAt
                )
            } else {
                byKey[item.achievement] = NieNieAchievementProgress(
                    achievement: item.achievement,
                    currentValue: item.currentValue,
                    targetValue: item.achievement.targetCount,
                    isUnlocked: item.isUnlocked,
                    unlockedAt: item.unlockedAt
                )
            }
        }
        return NieNieAchievement.allCases.map { achievement in
            byKey[achievement] ?? NieNieAchievementProgress(achievement: achievement)
        }
    }

    private static func coldFallbackSnapshot(now: Date = Date()) -> NieNieWidgetSnapshot {
        let featured = NieNieCatalog.dailyFeaturedSpecimen(for: now)
        let starter = NieNieCatalog.defaultSpecimen
        return NieNieWidgetSnapshot(
            updatedAt: now,
            totalCrushes: 0,
            streakDays: 0,
            bestCombo: 0,
            unlockedSpecimensCount: NieNieCatalog.freeSpecimens.count,
            totalSpecimensCount: NieNieCatalog.specimens.count,
            unlockedAchievementsCount: 0,
            totalAchievementsCount: NieNieAchievement.allCases.count,
            lastSpecimenID: starter.id,
            lastSpecimenNameZH: starter.nameZH,
            lastSpecimenNameEN: starter.nameEN,
            lastSpecimenFamily: starter.family,
            lastTool: starter.primaryTool,
            lastTingleScore: nil,
            lastCrushedAt: nil,
            preferredStudio: .midnightSlate,
            dailyFeaturedSpecimenID: featured.id,
            dailyFeaturedSpecimenNameZH: featured.nameZH,
            dailyFeaturedSpecimenNameEN: featured.nameEN,
            dailyFeaturedFamily: featured.family,
            dailyFeaturedNotesZH: Array(featured.asmrNotesZH.prefix(3)),
            dailyFeaturedNotesEN: Array(featured.asmrNotesEN.prefix(3))
        )
    }

    // MARK: - Private Atomic File IO

    private static func dataFileURL(fileName: String, in directory: URL?) -> URL? {
        if let directory {
            return directory.appendingPathComponent(fileName, isDirectory: false)
        }
        guard let appSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first else {
            return nil
        }
        return appSupport
            .appendingPathComponent(folderName, isDirectory: true)
            .appendingPathComponent(fileName, isDirectory: false)
    }

    private static func widgetSnapshotFileURL(in directory: URL?) -> URL? {
        if let directory {
            return directory.appendingPathComponent(widgetSnapshotFileName, isDirectory: false)
        }
        guard let caches = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first else {
            return nil
        }
        return caches
            .appendingPathComponent(folderName, isDirectory: true)
            .appendingPathComponent(widgetSnapshotFileName, isDirectory: false)
    }

    private static func sharedWidgetSnapshotURL() -> URL? {
        guard let sharedDir = widgetContainerBox.directoryURL else {
            return nil
        }
        return sharedDir
            .appendingPathComponent(folderName, isDirectory: true)
            .appendingPathComponent(widgetSnapshotFileName, isDirectory: false)
    }

    private static func makeEncoder() -> JSONEncoder {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        return encoder
    }

    private static func makeDecoder() -> JSONDecoder {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }

    private static func readJSON<T: Decodable>(from fileURL: URL) -> T? {
        guard FileManager.default.fileExists(atPath: fileURL.path),
              let data = try? Data(contentsOf: fileURL) else {
            return nil
        }
        let decoder = makeDecoder()
        return try? decoder.decode(T.self, from: data)
    }

    private static func writeJSONAtomically<T: Encodable>(_ value: T, to fileURL: URL) -> Bool {
        let encoder = makeEncoder()
        guard let data = try? encoder.encode(value) else {
            return false
        }
        return writeDataAtomically(data, to: fileURL)
    }

    private static func writeDataAtomically(_ data: Data, to fileURL: URL) -> Bool {
        let parentDir = fileURL.deletingLastPathComponent()
        do {
            try FileManager.default.createDirectory(at: parentDir, withIntermediateDirectories: true)
            try data.write(to: fileURL, options: [.atomic])
            return true
        } catch {
            return false
        }
    }
}
