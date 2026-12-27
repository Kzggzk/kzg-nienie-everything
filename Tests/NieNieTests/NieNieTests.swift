import CoreGraphics
import Foundation
import SceneKit
import SwiftUI
import UIKit
import XCTest
@testable import NieNieEverything

// MARK: - Swift 6 Concurrency-Clean File-Scope Test Helpers

private final class NieNieTestTempRegistry: @unchecked Sendable {
    static let shared = NieNieTestTempRegistry()
    private let lock = NSLock()
    private var directories: [URL] = []

    func register(_ url: URL) {
        lock.lock()
        directories.append(url)
        lock.unlock()
    }

    func cleanupAll() {
        lock.lock()
        let pending = directories
        directories.removeAll()
        lock.unlock()
        for url in pending {
            try? FileManager.default.removeItem(at: url)
        }
    }
}

private func makeTempDirectory() throws -> URL {
    let dir = FileManager.default.temporaryDirectory
        .appendingPathComponent("NieNieTests_\(UUID().uuidString)", isDirectory: true)
    try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
    NieNieTestTempRegistry.shared.register(dir)
    return dir
}

private func directoryContents(at url: URL) throws -> [URL] {
    try FileManager.default.contentsOfDirectory(
        at: url,
        includingPropertiesForKeys: nil,
        options: [.skipsHiddenFiles]
    )
}

private func rms(_ samples: [Float]) -> Double {
    guard samples.isEmpty == false else { return 0.0 }
    var sumSquares = 0.0
    for sample in samples {
        let value = Double(sample)
        sumSquares += value * value
    }
    return sqrt(sumSquares / Double(samples.count))
}

private func allFinite(_ samples: [Float]) -> Bool {
    for sample in samples {
        if sample.isFinite == false {
            return false
        }
    }
    return true
}

private func maxAbs(_ samples: [Float]) -> Float {
    var peak: Float = 0.0
    for sample in samples {
        let mag = abs(sample)
        if mag > peak {
            peak = mag
        }
    }
    return peak
}

private func makeUTCDate(year: Int, month: Int, day: Int) throws -> Date {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = try XCTUnwrap(TimeZone(secondsFromGMT: 0))
    var components = DateComponents()
    components.year = year
    components.month = month
    components.day = day
    components.hour = 12
    components.minute = 0
    components.second = 0
    return try XCTUnwrap(calendar.date(from: components))
}

private func rgbaComponents(of color: Color, isDark: Bool) -> (r: Double, g: Double, b: Double, a: Double) {
    let style: UIUserInterfaceStyle = isDark ? .dark : .light
    let trait = UITraitCollection(userInterfaceStyle: style)
    let resolved = UIColor(color).resolvedColor(with: trait)
    var r: CGFloat = 0
    var g: CGFloat = 0
    var b: CGFloat = 0
    var a: CGFloat = 0
    if resolved.getRed(&r, green: &g, blue: &b, alpha: &a) {
        return (Double(r), Double(g), Double(b), Double(a))
    }
    var white: CGFloat = 0
    if resolved.getWhite(&white, alpha: &a) {
        return (Double(white), Double(white), Double(white), Double(a))
    }
    return (0.0, 0.0, 0.0, 1.0)
}

private func compositeOver(
    foreground: (r: Double, g: Double, b: Double, a: Double),
    background: (r: Double, g: Double, b: Double, a: Double)
) -> (r: Double, g: Double, b: Double) {
    let alpha = min(1.0, max(0.0, foreground.a))
    return (
        r: foreground.r * alpha + background.r * (1.0 - alpha),
        g: foreground.g * alpha + background.g * (1.0 - alpha),
        b: foreground.b * alpha + background.b * (1.0 - alpha)
    )
}

private func relativeLuminance(r: Double, g: Double, b: Double) -> Double {
    func linearize(_ channel: Double) -> Double {
        let c = min(1.0, max(0.0, channel))
        return c <= 0.04045 ? (c / 12.92) : pow((c + 0.055) / 1.055, 2.4)
    }
    return 0.2126 * linearize(r) + 0.7152 * linearize(g) + 0.0722 * linearize(b)
}

private func wcagContrastRatio(
    foreground: Color,
    background: Color,
    canvasFallback: Color,
    isDark: Bool
) -> Double {
    let canvasRGBA = rgbaComponents(of: canvasFallback, isDark: isDark)
    let bgRaw = rgbaComponents(of: background, isDark: isDark)
    let bg = compositeOver(foreground: bgRaw, background: canvasRGBA)
    let fgRaw = rgbaComponents(of: foreground, isDark: isDark)
    let fg = compositeOver(foreground: fgRaw, background: (bg.r, bg.g, bg.b, 1.0))

    let lum1 = relativeLuminance(r: fg.r, g: fg.g, b: fg.b)
    let lum2 = relativeLuminance(r: bg.r, g: bg.g, b: bg.b)
    let lighter = max(lum1, lum2)
    let darker = min(lum1, lum2)
    return (lighter + 0.05) / (darker + 0.05)
}

private func parsePNGDimensions(_ data: Data) -> (width: Int, height: Int)? {
    guard data.count >= 24 else { return nil }
    let signature: [UInt8] = [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]
    let bytes = [UInt8](data.prefix(24))
    for idx in 0..<signature.count {
        if bytes[idx] != signature[idx] {
            return nil
        }
    }
    // IHDR chunk tag at bytes 12...15
    guard bytes[12] == 0x49, bytes[13] == 0x48, bytes[14] == 0x44, bytes[15] == 0x52 else {
        return nil
    }
    let width = (Int(bytes[16]) << 24) | (Int(bytes[17]) << 16) | (Int(bytes[18]) << 8) | Int(bytes[19])
    let height = (Int(bytes[20]) << 24) | (Int(bytes[21]) << 16) | (Int(bytes[22]) << 8) | Int(bytes[23])
    return (width, height)
}

private func averageImageRGB(_ image: UIImage) -> (r: Double, g: Double, b: Double)? {
    guard let cgImage = image.cgImage else { return nil }
    let width = min(64, max(1, cgImage.width))
    let height = min(64, max(1, cgImage.height))
    var bytes = [UInt8](repeating: 0, count: width * height * 4)
    guard let colorSpace = CGColorSpace(name: CGColorSpace.sRGB) else { return nil }
    let bitmapInfo = CGImageAlphaInfo.premultipliedLast.rawValue | CGBitmapInfo.byteOrder32Big.rawValue
    guard let ctx = CGContext(
        data: &bytes,
        width: width,
        height: height,
        bitsPerComponent: 8,
        bytesPerRow: width * 4,
        space: colorSpace,
        bitmapInfo: bitmapInfo
    ) else {
        return nil
    }
    ctx.draw(cgImage, in: CGRect(x: 0, y: 0, width: width, height: height))
    let pixelCount = Double(width * height)
    var sumR = 0.0
    var sumG = 0.0
    var sumB = 0.0
    for idx in 0..<(width * height) {
        let base = idx * 4
        sumR += Double(bytes[base]) / 255.0
        sumG += Double(bytes[base + 1]) / 255.0
        sumB += Double(bytes[base + 2]) / 255.0
    }
    return (sumR / pixelCount, sumG / pixelCount, sumB / pixelCount)
}

private func averageGrayscale(_ image: UIImage) -> Double? {
    guard let cgImage = image.cgImage else { return nil }
    let width = min(64, max(1, cgImage.width))
    let height = min(64, max(1, cgImage.height))
    var bytes = [UInt8](repeating: 0, count: width * height)
    let colorSpace = CGColorSpaceCreateDeviceGray()
    guard let ctx = CGContext(
        data: &bytes,
        width: width,
        height: height,
        bitsPerComponent: 8,
        bytesPerRow: width,
        space: colorSpace,
        bitmapInfo: CGImageAlphaInfo.none.rawValue
    ) else {
        return nil
    }
    ctx.draw(cgImage, in: CGRect(x: 0, y: 0, width: width, height: height))
    var sum = 0.0
    for byte in bytes {
        sum += Double(byte) / 255.0
    }
    return sum / Double(width * height)
}

private struct DeterministicPRNG: Sendable {
    private var state: UInt64

    init(seed: UInt64) {
        self.state = seed == 0 ? 0x9E37_79B9_7F4A_7C15 : seed
    }

    mutating func nextUInt64() -> UInt64 {
        state = state &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
        return state
    }

    mutating func nextInt(upperBound: Int) -> Int {
        guard upperBound > 0 else { return 0 }
        return Int(nextUInt64() % UInt64(upperBound))
    }

    mutating func nextUnitDouble() -> Double {
        Double(nextUInt64() >> 11) / Double(UInt64(1) << 53)
    }

    mutating func nextSignedUnitDouble() -> Double {
        nextUnitDouble() * 2.0 - 1.0
    }
}

private func makeSampleRecord(
    specimenID: String = "frozen_grape",
    tool: TactileTool = .pinchCrush,
    studio: StudioEnvironment = .midnightSlate,
    tingleScore: Int = 94,
    comboPeak: Int = 18,
    crackCount: Int = 6,
    slicesCompleted: Int = 0,
    durationSeconds: Double = 14.5,
    createdAt: Date = Date(),
    isPinnedFavorite: Bool = false
) -> CompletedCrushRecord {
    CompletedCrushRecord(
        specimenID: specimenID,
        toolRawValue: tool.rawValue,
        studioRawValue: studio.rawValue,
        tingleScore: tingleScore,
        comboPeak: comboPeak,
        crackCount: crackCount,
        slicesCompleted: slicesCompleted,
        durationSeconds: durationSeconds,
        createdAt: createdAt,
        isPinnedFavorite: isPinnedFavorite
    )
}

final class NieNieTests: XCTestCase {

    override func tearDown() {
        NieNieTestTempRegistry.shared.cleanupAll()
        super.tearDown()
    }

    // =========================================================================
    // MARK: - SECTION A: Catalog & 34-Specimen Spec (28 Tests)
    // =========================================================================

    func testCatalog_01_TotalCountIsExact34() {
        XCTAssertEqual(NieNieCatalog.specimens.count, 34)
    }

    func testCatalog_02_FreeCountIsExact12() {
        XCTAssertEqual(NieNieCatalog.freeSpecimens.count, 12)
        XCTAssertTrue(NieNieCatalog.freeSpecimens.allSatisfy { $0.isFree })
    }

    func testCatalog_03_PremiumCountIsExact22() {
        XCTAssertEqual(NieNieCatalog.premiumSpecimens.count, 22)
        XCTAssertTrue(NieNieCatalog.premiumSpecimens.allSatisfy { $0.isFree == false })
    }

    func testCatalog_04_ZeroDuplicateSpecimenIDs() {
        let ids = NieNieCatalog.specimens.map { $0.id }
        XCTAssertEqual(Set(ids).count, 34)
        XCTAssertTrue(ids.allSatisfy { $0.isEmpty == false })
    }

    func testCatalog_05_AllFreeSpecimensHaveNilProductIDAndZeroPrice() {
        for specimen in NieNieCatalog.freeSpecimens {
            XCTAssertNil(specimen.iapProductID, "Free specimen \(specimen.id) must not carry an IAP product ID")
            XCTAssertEqual(specimen.priceUSD, 0.0, accuracy: 0.0001, "Free specimen \(specimen.id) must cost $0.00")
        }
    }

    func testCatalog_06_AllPremiumSpecimensHaveCanonicalProductIDAnd099Price() {
        for specimen in NieNieCatalog.premiumSpecimens {
            XCTAssertEqual(
                specimen.iapProductID,
                "com.kzg.nienie.item.\(specimen.id)",
                "Premium specimen \(specimen.id) has non-canonical SKU"
            )
            XCTAssertEqual(specimen.priceUSD, 0.99, accuracy: 0.0001)
        }
    }

    func testCatalog_07_AllAccessVaultProductIDAndPrice() {
        XCTAssertEqual(NieNieCatalog.allAccessProductID, "com.kzg.nienie.vault.all")
        XCTAssertEqual(NieNieCatalog.allAccessPriceUSD, 4.99, accuracy: 0.0001)
        XCTAssertEqual(NieNieCatalog.singleSpecimenPriceUSD, 0.99, accuracy: 0.0001)
    }

    func testCatalog_08_AllIAPProductIDsContainsExact23UniqueSKUs() {
        let skus = NieNieCatalog.allIAPProductIDs
        XCTAssertEqual(skus.count, 23)
        XCTAssertEqual(Set(skus).count, 23)
        XCTAssertTrue(skus.contains("com.kzg.nienie.vault.all"))
        for specimen in NieNieCatalog.premiumSpecimens {
            XCTAssertTrue(skus.contains("com.kzg.nienie.item.\(specimen.id)"))
        }
    }

    func testCatalog_09_EverySpecimenGeometryKindCoveredExactlyOnce() {
        XCTAssertEqual(SpecimenGeometryKind.allCases.count, 34)
        let covered = NieNieCatalog.specimens.map { $0.geometryKind }
        XCTAssertEqual(Set(covered).count, 34)
        XCTAssertEqual(Set(covered), Set(SpecimenGeometryKind.allCases))
    }

    func testCatalog_10_EveryAcousticProfileCoveredAcrossCatalog() {
        XCTAssertEqual(AcousticProfile.allCases.count, 12)
        let covered = Set(NieNieCatalog.specimens.map { $0.acousticProfile })
        XCTAssertEqual(covered, Set(AcousticProfile.allCases))
        for profile in AcousticProfile.allCases {
            XCTAssertFalse(profile.titleEN.isEmpty)
            XCTAssertFalse(profile.titleZH.isEmpty)
            XCTAssertFalse(profile.dominantFrequencyBandLabel.isEmpty)
            XCTAssertEqual(profile.title(isChinese: true), profile.titleZH)
            XCTAssertEqual(profile.title(isChinese: false), profile.titleEN)
        }
    }

    func testCatalog_11_EverySpecimenFamilyCoveredWithValidMetadata() {
        XCTAssertEqual(SpecimenFamily.allCases.count, 6)
        let covered = Set(NieNieCatalog.specimens.map { $0.family })
        XCTAssertEqual(covered, Set(SpecimenFamily.allCases))
        for family in SpecimenFamily.allCases {
            XCTAssertFalse(family.titleEN.isEmpty)
            XCTAssertFalse(family.titleZH.isEmpty)
            XCTAssertFalse(family.shortTitleEN.isEmpty)
            XCTAssertFalse(family.shortTitleZH.isEmpty)
            XCTAssertFalse(family.systemImage.isEmpty)
            XCTAssertGreaterThan(family.accentHex, 0)
            XCTAssertGreaterThan(NieNieCatalog.specimens(in: family).count, 0)
        }
    }

    func testCatalog_12_EveryTactileToolCoveredAsPrimaryAndSupported() {
        XCTAssertEqual(TactileTool.allCases.count, 6)
        let primaries = Set(NieNieCatalog.specimens.map { $0.primaryTool })
        XCTAssertEqual(primaries, Set(TactileTool.allCases))
        for tool in TactileTool.allCases {
            XCTAssertFalse(tool.titleEN.isEmpty)
            XCTAssertFalse(tool.titleZH.isEmpty)
            XCTAssertFalse(tool.shortTitleEN.isEmpty)
            XCTAssertFalse(tool.shortTitleZH.isEmpty)
            XCTAssertFalse(tool.actionVerbEN.isEmpty)
            XCTAssertFalse(tool.actionVerbZH.isEmpty)
            XCTAssertFalse(tool.gestureHintEN.isEmpty)
            XCTAssertFalse(tool.gestureHintZH.isEmpty)
            XCTAssertFalse(tool.systemImage.isEmpty)
            XCTAssertGreaterThan(NieNieCatalog.specimens(supporting: tool).count, 0)
        }
    }

    func testCatalog_13_ShortNameLengthCapsEN16AndZH6() {
        for specimen in NieNieCatalog.specimens {
            XCTAssertFalse(specimen.shortNameEN.isEmpty, "\(specimen.id) shortNameEN empty")
            XCTAssertFalse(specimen.shortNameZH.isEmpty, "\(specimen.id) shortNameZH empty")
            XCTAssertLessThanOrEqual(
                specimen.shortNameEN.count,
                16,
                "\(specimen.id) shortNameEN '\(specimen.shortNameEN)' exceeds 16 chars"
            )
            XCTAssertLessThanOrEqual(
                specimen.shortNameZH.count,
                6,
                "\(specimen.id) shortNameZH '\(specimen.shortNameZH)' exceeds 6 chars"
            )
        }
    }

    func testCatalog_14_FullNamesAndSubtitlesAreNonEmptyBilingual() {
        for specimen in NieNieCatalog.specimens {
            XCTAssertFalse(specimen.nameEN.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            XCTAssertFalse(specimen.nameZH.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            XCTAssertFalse(specimen.subtitleEN.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            XCTAssertFalse(specimen.subtitleZH.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            XCTAssertEqual(specimen.name(isChinese: true), specimen.nameZH)
            XCTAssertEqual(specimen.name(isChinese: false), specimen.nameEN)
            XCTAssertEqual(specimen.shortName(isChinese: true), specimen.shortNameZH)
            XCTAssertEqual(specimen.shortName(isChinese: false), specimen.shortNameEN)
            XCTAssertEqual(specimen.subtitle(isChinese: true), specimen.subtitleZH)
            XCTAssertEqual(specimen.subtitle(isChinese: false), specimen.subtitleEN)
        }
    }

    func testCatalog_15_ThreeNonEmptyBilingualASMRNotesPerSpecimen() {
        for specimen in NieNieCatalog.specimens {
            XCTAssertEqual(specimen.asmrNotesEN.count, 3, "\(specimen.id) must have 3 EN notes")
            XCTAssertEqual(specimen.asmrNotesZH.count, 3, "\(specimen.id) must have 3 ZH notes")
            XCTAssertTrue(specimen.asmrNotesEN.allSatisfy { $0.trimmingCharacters(in: .whitespaces).isEmpty == false })
            XCTAssertTrue(specimen.asmrNotesZH.allSatisfy { $0.trimmingCharacters(in: .whitespaces).isEmpty == false })
            XCTAssertEqual(specimen.asmrNotes(isChinese: true), specimen.asmrNotesZH)
            XCTAssertEqual(specimen.asmrNotes(isChinese: false), specimen.asmrNotesEN)
        }
    }

    func testCatalog_16_PhysicalParametersWithinDocumentedBounds() {
        for specimen in NieNieCatalog.specimens {
            XCTAssertTrue((0.15...0.98).contains(specimen.hardness), "\(specimen.id) hardness out of bounds")
            XCTAssertTrue((0.15...0.98).contains(specimen.brittleness), "\(specimen.id) brittleness out of bounds")
            XCTAssertTrue((0.0...1.0).contains(specimen.wetness), "\(specimen.id) wetness out of bounds")
            XCTAssertTrue((1...36).contains(specimen.popCellCount), "\(specimen.id) popCellCount out of bounds")
            XCTAssertTrue((4...12).contains(specimen.defaultSliceCount), "\(specimen.id) defaultSliceCount out of bounds")
            XCTAssertTrue((6...14).contains(specimen.targetCarvingCurls))
            XCTAssertTrue((3...8).contains(specimen.targetTapStrikes))
        }
    }

    func testCatalog_17_SupportedToolsContainsPrimaryWithoutDuplicates() {
        for specimen in NieNieCatalog.specimens {
            XCTAssertTrue(specimen.supportedTools.contains(specimen.primaryTool))
            XCTAssertEqual(Set(specimen.supportedTools).count, specimen.supportedTools.count)
            XCTAssertGreaterThanOrEqual(specimen.supportedTools.count, 3)
        }
    }

    func testCatalog_18_LookupHelpersAndFallbackToFrozenGrape() throws {
        XCTAssertEqual(NieNieCatalog.defaultSpecimen.id, "frozen_grape")
        let soap = try XCTUnwrap(NieNieCatalog.specimen(id: "lavender_artisan_soap"))
        XCTAssertEqual(soap.family, .soapWax)
        let bySKU = try XCTUnwrap(NieNieCatalog.specimen(forProductID: "com.kzg.nienie.item.lavender_artisan_soap"))
        XCTAssertEqual(bySKU.id, soap.id)
        XCTAssertNil(NieNieCatalog.specimen(id: "nonexistent_specimen"))
        XCTAssertNil(NieNieCatalog.specimen(forProductID: "com.kzg.nienie.item.nonexistent"))
        XCTAssertEqual(NieNieCatalog.resolvedSpecimen(id: "nonexistent_specimen").id, "frozen_grape")
    }

    func testCatalog_19_FamilyCountsSumTo34() {
        let summed = SpecimenFamily.allCases.reduce(0) { partial, family in
            partial + NieNieCatalog.specimens(in: family).count
        }
        XCTAssertEqual(summed, 34)
    }

    func testCatalog_20_DailyFeaturedCyclesAll34SpecimensAcross34ConsecutiveDays() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try XCTUnwrap(TimeZone(secondsFromGMT: 0))
        let start = try makeUTCDate(year: 2026, month: 6, day: 1)

        var seenIDs = Set<String>()
        for offset in 0..<34 {
            let day = try XCTUnwrap(calendar.date(byAdding: .day, value: offset, to: start))
            let featured = NieNieCatalog.dailyFeaturedSpecimen(for: day)
            seenIDs.insert(featured.id)
        }
        XCTAssertEqual(seenIDs.count, 34)
    }

    func testCatalog_21_DailyFeaturedCyclesAll34UniquelyAcrossDec31ToJan1Boundary() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try XCTUnwrap(TimeZone(secondsFromGMT: 0))
        // Spans Dec 15, 2026 through Jan 17, 2027 (crossing Dec 31 -> Jan 1 cleanly!)
        let start = try makeUTCDate(year: 2026, month: 12, day: 15)

        var seenIDs = Set<String>()
        var dec31ID = ""
        var jan1ID = ""
        for offset in 0..<34 {
            let day = try XCTUnwrap(calendar.date(byAdding: .day, value: offset, to: start))
            let featured = NieNieCatalog.dailyFeaturedSpecimen(for: day)
            seenIDs.insert(featured.id)
            if offset == 16 { dec31ID = featured.id } // Dec 31
            if offset == 17 { jan1ID = featured.id }  // Jan 1
        }
        XCTAssertEqual(seenIDs.count, 34)
        XCTAssertNotEqual(dec31ID, jan1ID)
    }

    func testCatalog_22_DailyFeaturedRepeatsDeterministicallyEvery34Days() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try XCTUnwrap(TimeZone(secondsFromGMT: 0))
        let day0 = try makeUTCDate(year: 2026, month: 12, day: 27)
        let day34 = try XCTUnwrap(calendar.date(byAdding: .day, value: 34, to: day0))
        let day68 = try XCTUnwrap(calendar.date(byAdding: .day, value: 68, to: day0))

        let first = NieNieCatalog.dailyFeaturedSpecimen(for: day0)
        XCTAssertEqual(NieNieCatalog.dailyFeaturedSpecimen(for: day34).id, first.id)
        XCTAssertEqual(NieNieCatalog.dailyFeaturedSpecimen(for: day68).id, first.id)
    }

    func testCatalog_23_SixteenUniqueAchievementsWithPositiveTargetsAndBilingualCopy() {
        let all = NieNieAchievement.allCases
        XCTAssertEqual(all.count, 16)
        XCTAssertEqual(Set(all.map { $0.id }).count, 16)
        for achievement in all {
            XCTAssertGreaterThan(achievement.targetCount, 0)
            XCTAssertFalse(achievement.titleEN.isEmpty)
            XCTAssertFalse(achievement.titleZH.isEmpty)
            XCTAssertFalse(achievement.subtitleEN.isEmpty)
            XCTAssertFalse(achievement.subtitleZH.isEmpty)
            XCTAssertFalse(achievement.systemImage.isEmpty)
            XCTAssertEqual(achievement.title(isChinese: true), achievement.titleZH)
            XCTAssertEqual(achievement.subtitle(isChinese: false), achievement.subtitleEN)
        }
    }

    func testCatalog_24_StudioEnvironmentsAllFourHaveValidMetadata() {
        XCTAssertEqual(StudioEnvironment.allCases.count, 4)
        for studio in StudioEnvironment.allCases {
            XCTAssertFalse(studio.titleEN.isEmpty)
            XCTAssertFalse(studio.titleZH.isEmpty)
            XCTAssertFalse(studio.subtitleEN.isEmpty)
            XCTAssertFalse(studio.subtitleZH.isEmpty)
            XCTAssertFalse(studio.systemImage.isEmpty)
            XCTAssertTrue((2800.0...6500.0).contains(studio.keyLightKelvin))
        }
    }

    func testCatalog_25_GraphicsQualityTiersHaveExactFPSMSAAAndTextureBudgets() {
        XCTAssertEqual(GraphicsQualityTier.allCases.count, 3)
        XCTAssertEqual(GraphicsQualityTier.eco30.preferredFramesPerSecond, 30)
        XCTAssertEqual(GraphicsQualityTier.eco30.antialiasingSampleCount, 1)
        XCTAssertEqual(GraphicsQualityTier.eco30.textureResolution, 256)
        XCTAssertEqual(GraphicsQualityTier.eco30.qualityIndex, 0)

        XCTAssertEqual(GraphicsQualityTier.balanced60.preferredFramesPerSecond, 60)
        XCTAssertEqual(GraphicsQualityTier.balanced60.antialiasingSampleCount, 2)
        XCTAssertEqual(GraphicsQualityTier.balanced60.textureResolution, 512)
        XCTAssertEqual(GraphicsQualityTier.balanced60.qualityIndex, 1)

        XCTAssertEqual(GraphicsQualityTier.studioAA.preferredFramesPerSecond, 60)
        XCTAssertEqual(GraphicsQualityTier.studioAA.antialiasingSampleCount, 4)
        XCTAssertEqual(GraphicsQualityTier.studioAA.textureResolution, 512)
        XCTAssertEqual(GraphicsQualityTier.studioAA.qualityIndex, 2)
    }

    func testCatalog_26_DefaultChangelogNonEmptyBilingualAndVersion292() throws {
        let log = NieNieCatalog.defaultChangelog()
        XCTAssertFalse(log.isEmpty)
        let first = try XCTUnwrap(log.first)
        XCTAssertEqual(first.version, "2.92")
        XCTAssertTrue(log.contains(where: { $0.version == "1.92" }))
        XCTAssertTrue(log.contains(where: { $0.version == "1.32" }))
        XCTAssertFalse(first.headlineZH.isEmpty)
        XCTAssertFalse(first.headlineEN.isEmpty)
        XCTAssertGreaterThanOrEqual(first.highlightsZH.count, 3)
        XCTAssertGreaterThanOrEqual(first.highlightsEN.count, 3)
    }

    func testCatalog_27_EntitlementUnlockQueriesFreeSingleAndAllAccess() throws {
        let freeItem = try XCTUnwrap(NieNieCatalog.specimen(id: "frozen_grape"))
        let soap = try XCTUnwrap(NieNieCatalog.specimen(id: "lavender_artisan_soap"))
        let chalk = try XCTUnwrap(NieNieCatalog.specimen(id: "gym_chalk_block"))

        let starter = NieNieVaultEntitlements.starter
        XCTAssertTrue(NieNieCatalog.isSpecimenUnlocked(freeItem, entitlements: starter))
        XCTAssertFalse(NieNieCatalog.isSpecimenUnlocked(soap, entitlements: starter))
        XCTAssertFalse(NieNieCatalog.isSpecimenUnlocked(chalk, entitlements: starter))
        XCTAssertEqual(NieNieCatalog.unlockedCount(entitlements: starter), 12)

        let single = NieNieVaultEntitlements(unlockedProductIDs: ["com.kzg.nienie.item.lavender_artisan_soap"])
        XCTAssertTrue(NieNieCatalog.isSpecimenUnlocked(soap, entitlements: single))
        XCTAssertFalse(NieNieCatalog.isSpecimenUnlocked(chalk, entitlements: single))
        XCTAssertEqual(NieNieCatalog.unlockedCount(entitlements: single), 13)

        let vaultAll = NieNieVaultEntitlements(allAccessVaultUnlocked: true)
        XCTAssertTrue(NieNieCatalog.isSpecimenUnlocked(soap, entitlements: vaultAll))
        XCTAssertTrue(NieNieCatalog.isSpecimenUnlocked(chalk, entitlements: vaultAll))
        XCTAssertEqual(NieNieCatalog.unlockedCount(entitlements: vaultAll), 34)
    }

    func testCatalog_28_MultiCellSpecimensHaveExpectedCellCounts() throws {
        let bubble = try XCTUnwrap(NieNieCatalog.specimen(id: "tactile_bubble_wrap"))
        let honeycomb = try XCTUnwrap(NieNieCatalog.specimen(id: "raw_honeycomb"))
        let berries = try XCTUnwrap(NieNieCatalog.specimen(id: "frozen_blueberry_cluster"))
        let lotus = try XCTUnwrap(NieNieCatalog.specimen(id: "dried_lotus_pod"))
        let floam = try XCTUnwrap(NieNieCatalog.specimen(id: "crunchy_floam_slime"))

        XCTAssertTrue(bubble.isMultiCell)
        XCTAssertEqual(bubble.popCellCount, 25)
        XCTAssertEqual(honeycomb.popCellCount, 19)
        XCTAssertEqual(berries.popCellCount, 16)
        XCTAssertEqual(lotus.popCellCount, 12)
        XCTAssertEqual(floam.popCellCount, 20)
    }

    // =========================================================================
    // MARK: - SECTION B: 6-Tool Tactile Fracture Physics Engine (34 Tests)
    // =========================================================================

    func testPhysics_01_PinchForceRampsStressMonotonically() {
        let grape = NieNieCatalog.defaultSpecimen
        var state = TactileSessionState.fresh(for: grape, tool: .pinchCrush)
        var previousStress = 0.0

        for _ in 0..<6 {
            let result = TactilePhysicsEngine.applyPinchForce(
                state: state,
                pressureDelta: 0.12,
                fingerX: -0.25,
                fingerY: 0.1,
                specimen: grape
            )
            XCTAssertGreaterThan(result.state.stressFraction, previousStress)
            XCTAssertGreaterThanOrEqual(result.state.fractureProgress, result.state.stressFraction)
            previousStress = result.state.stressFraction
            state = result.state
        }
    }

    func testPhysics_02_PinchForceEmitsStressTickAcrossEarlyBands() {
        let grape = NieNieCatalog.defaultSpecimen
        let state = TactileSessionState.fresh(for: grape, tool: .pinchCrush)
        let result = TactilePhysicsEngine.applyPinchForce(
            state: state,
            pressureDelta: 0.20,
            fingerX: -0.6,
            fingerY: 0.0,
            specimen: grape
        )
        XCTAssertTrue(result.events.contains(where: { $0.kind == .stressTick }))
        XCTAssertEqual(result.state.lastFingerX, -0.6, accuracy: 0.0001)
    }

    func testPhysics_03_PinchForceTriggersMicroCracksAtAllThreeThresholds() {
        let grape = NieNieCatalog.defaultSpecimen
        var state = TactileSessionState.fresh(for: grape, tool: .pinchCrush)
        var microCrackCount = 0

        for _ in 0..<18 {
            let result = TactilePhysicsEngine.applyPinchForce(
                state: state,
                pressureDelta: 0.06,
                fingerX: 0.2,
                fingerY: 0.0,
                specimen: grape
            )
            microCrackCount += result.events.filter { $0.kind == .microCrack }.count
            state = result.state
            if state.stressFraction >= 0.80 {
                break
            }
        }
        XCTAssertEqual(microCrackCount, 3)
        XCTAssertGreaterThanOrEqual(state.crackCount, 3)
    }

    func testPhysics_04_PinchForceTriggersMajorCrackAt086Threshold() {
        let grape = NieNieCatalog.defaultSpecimen
        var state = TactileSessionState.fresh(for: grape, tool: .pinchCrush)
        state.stressFraction = 0.80
        state.fractureProgress = 0.80

        let result = TactilePhysicsEngine.applyPinchForce(
            state: state,
            pressureDelta: 0.12,
            fingerX: 0.4,
            fingerY: 0.0,
            specimen: grape
        )
        XCTAssertGreaterThanOrEqual(result.state.stressFraction, 0.86)
        XCTAssertLessThan(result.state.stressFraction, 1.0)
        XCTAssertTrue(result.events.contains(where: { $0.kind == .majorCrack }))
    }

    func testPhysics_05_PinchForceShattersAtFullTensionAndActivatesSlowMo() {
        let grape = NieNieCatalog.defaultSpecimen
        var state = TactileSessionState.fresh(for: grape, tool: .pinchCrush)
        var sawShatter = false

        for _ in 0..<20 {
            let result = TactilePhysicsEngine.applyPinchForce(
                state: state,
                pressureDelta: 0.18,
                fingerX: 0.5,
                fingerY: -0.2,
                specimen: grape
            )
            if result.events.contains(where: { $0.kind == .shatter }) {
                sawShatter = true
            }
            state = result.state
            if state.isDestroyed { break }
        }

        XCTAssertTrue(state.isDestroyed)
        XCTAssertTrue(sawShatter)
        XCTAssertEqual(state.stressFraction, 1.0, accuracy: 0.0001)
        XCTAssertEqual(state.fractureProgress, 1.0, accuracy: 0.0001)
        XCTAssertEqual(state.slowMoRemainingSeconds, TactilePhysicsEngine.shatterSlowMoSeconds, accuracy: 0.0001)
        XCTAssertTrue(state.isSlowMoActive)
    }

    func testPhysics_06_PinchForceHardnessModulatesResistance() throws {
        let ice = try XCTUnwrap(NieNieCatalog.specimen(id: "crystal_ice_cube"))
        let foam = try XCTUnwrap(NieNieCatalog.specimen(id: "floral_dry_foam"))

        let iceRes = TactilePhysicsEngine.applyPinchForce(
            state: .fresh(for: ice, tool: .pinchCrush),
            pressureDelta: 0.25,
            fingerX: 0.0,
            fingerY: 0.0,
            specimen: ice
        )
        let foamRes = TactilePhysicsEngine.applyPinchForce(
            state: .fresh(for: foam, tool: .pinchCrush),
            pressureDelta: 0.25,
            fingerX: 0.0,
            fingerY: 0.0,
            specimen: foam
        )

        XCTAssertLessThan(iceRes.state.stressFraction, foamRes.state.stressFraction)
    }

    func testPhysics_07_PinchForceNoOpWhenDestroyedOrTrialExpired() {
        let grape = NieNieCatalog.defaultSpecimen
        var destroyed = TactileSessionState.fresh(for: grape, tool: .pinchCrush)
        destroyed.isDestroyed = true
        let afterDestroyed = TactilePhysicsEngine.applyPinchForce(
            state: destroyed,
            pressureDelta: 0.5,
            fingerX: 0.0,
            fingerY: 0.0,
            specimen: grape
        )
        XCTAssertTrue(afterDestroyed.events.isEmpty)

        let expired = TactileSessionState.fresh(for: grape, tool: .pinchCrush, trialSecondsRemaining: 0.0)
        XCTAssertTrue(expired.isTrialExpired)
        let afterExpired = TactilePhysicsEngine.applyPinchForce(
            state: expired,
            pressureDelta: 0.5,
            fingerX: 0.0,
            fingerY: 0.0,
            specimen: grape
        )
        XCTAssertTrue(afterExpired.events.isEmpty)
        XCTAssertEqual(afterExpired.state.stressFraction, 0.0, accuracy: 0.0001)
    }

    func testPhysics_08_KnifeSliceAdvancesMonotonicallyThroughDefaultSliceCount() throws {
        let honeycomb = try XCTUnwrap(NieNieCatalog.specimen(id: "raw_honeycomb"))
        var state = TactileSessionState.fresh(for: honeycomb, tool: .hinokiKnife)
        var prevSlices = 0

        for _ in 0..<honeycomb.defaultSliceCount {
            let res = TactilePhysicsEngine.applyKnifeSlice(
                state: state,
                strokeProgressDelta: 1.0,
                fingerX: 0.3,
                fingerY: 0.0,
                specimen: honeycomb
            )
            XCTAssertGreaterThan(res.state.slicesCompleted, prevSlices)
            XCTAssertTrue(res.events.contains(where: { $0.kind == .sliceComplete }))
            prevSlices = res.state.slicesCompleted
            state = res.state
        }

        XCTAssertEqual(state.slicesCompleted, honeycomb.defaultSliceCount)
        XCTAssertTrue(state.isDestroyed)
        XCTAssertEqual(state.fractureProgress, 1.0, accuracy: 0.0001)
    }

    func testPhysics_09_KnifeSliceEmitsIntermediateShearTickBeforeCompletion() throws {
        let cucumber = try XCTUnwrap(NieNieCatalog.specimen(id: "chilled_cucumber"))
        let initial = TactileSessionState.fresh(for: cucumber, tool: .hinokiKnife)
        let midStroke = TactilePhysicsEngine.applyKnifeSlice(
            state: initial,
            strokeProgressDelta: 0.50,
            fingerX: -0.4,
            fingerY: 0.0,
            specimen: cucumber
        )
        XCTAssertEqual(midStroke.state.slicesCompleted, 0)
        XCTAssertTrue(midStroke.events.contains(where: { $0.kind == .stressTick }))
    }

    func testPhysics_10_KnifeSliceSweepsStereoPanWhenCentered() throws {
        let baguette = try XCTUnwrap(NieNieCatalog.specimen(id: "artisan_baguette"))
        var state = TactileSessionState.fresh(for: baguette, tool: .hinokiKnife)
        var pans: [Double] = []

        for _ in 0..<baguette.defaultSliceCount {
            let res = TactilePhysicsEngine.applyKnifeSlice(
                state: state,
                strokeProgressDelta: 1.0,
                fingerX: 0.0,
                fingerY: 0.0,
                specimen: baguette
            )
            if let sliceEvent = res.events.first(where: { $0.kind == .sliceComplete }) {
                pans.append(sliceEvent.pan)
            }
            state = res.state
        }

        XCTAssertEqual(pans.count, baguette.defaultSliceCount)
        let firstPan = try XCTUnwrap(pans.first)
        let lastPan = try XCTUnwrap(pans.last)
        XCTAssertLessThan(firstPan, 0.0)
        XCTAssertGreaterThan(lastPan, 0.0)
    }

    func testPhysics_11_KnifeSliceTriggersShatterAndSlowMoOnFinalSlice() throws {
        let apple = try XCTUnwrap(NieNieCatalog.specimen(id: "honeycrisp_apple"))
        var state = TactileSessionState.fresh(for: apple, tool: .hinokiKnife)
        var finalEvents: [TactileImpulseEvent] = []

        for _ in 0..<apple.defaultSliceCount {
            let res = TactilePhysicsEngine.applyKnifeSlice(
                state: state,
                strokeProgressDelta: 1.0,
                fingerX: 0.15,
                fingerY: 0.0,
                specimen: apple
            )
            finalEvents = res.events
            state = res.state
        }

        XCTAssertTrue(state.isDestroyed)
        XCTAssertTrue(finalEvents.contains(where: { $0.kind == .shatter }))
        XCTAssertGreaterThan(state.slowMoRemainingSeconds, 0.0)
    }

    func testPhysics_12_CarvingStrokeAccumulatesTranslucentCurls() throws {
        let soap = try XCTUnwrap(NieNieCatalog.specimen(id: "lavender_artisan_soap"))
        var state = TactileSessionState.fresh(for: soap, tool: .carvingBlade)

        for step in 1...4 {
            let res = TactilePhysicsEngine.applyCarvingStroke(
                state: state,
                dragDistance: 1.0,
                fingerX: -0.3,
                fingerY: 0.2,
                specimen: soap
            )
            XCTAssertEqual(res.state.shavingsCurled, step)
            XCTAssertTrue(res.events.contains(where: { $0.kind == .carveCurl }))
            state = res.state
        }
    }

    func testPhysics_13_CarvingStrokeEmitsScrapeTickMidGlide() throws {
        let wax = try XCTUnwrap(NieNieCatalog.specimen(id: "molten_wax_seal"))
        let state = TactileSessionState.fresh(for: wax, tool: .carvingBlade)
        let res = TactilePhysicsEngine.applyCarvingStroke(
            state: state,
            dragDistance: 0.55,
            fingerX: 0.2,
            fingerY: 0.1,
            specimen: wax
        )
        XCTAssertEqual(res.state.shavingsCurled, 0)
        XCTAssertTrue(res.events.contains(where: { $0.kind == .stressTick }))
    }

    func testPhysics_14_CarvingStrokeCompletesAtTargetCarvingCurls() throws {
        let soap = try XCTUnwrap(NieNieCatalog.specimen(id: "lavender_artisan_soap"))
        var state = TactileSessionState.fresh(for: soap, tool: .carvingBlade)
        var sawShatter = false

        for _ in 0..<(soap.targetCarvingCurls + 2) {
            let res = TactilePhysicsEngine.applyCarvingStroke(
                state: state,
                dragDistance: 1.0,
                fingerX: 0.0,
                fingerY: 0.0,
                specimen: soap
            )
            if res.events.contains(where: { $0.kind == .shatter }) {
                sawShatter = true
            }
            state = res.state
            if state.isDestroyed { break }
        }

        XCTAssertTrue(state.isDestroyed)
        XCTAssertEqual(state.shavingsCurled, soap.targetCarvingCurls)
        XCTAssertTrue(sawShatter)
    }

    func testPhysics_15_BrassTapIncrementsCrackCountAndEmitsBrassTapEvent() throws {
        let brulee = try XCTUnwrap(NieNieCatalog.specimen(id: "creme_brulee_crust"))
        let state = TactileSessionState.fresh(for: brulee, tool: .brassSpoon)
        let res = TactilePhysicsEngine.applyBrassTap(
            state: state,
            impactStrength: 0.7,
            fingerX: 0.25,
            fingerY: -0.1,
            specimen: brulee
        )
        XCTAssertEqual(res.state.crackCount, 1)
        XCTAssertTrue(res.events.contains(where: { $0.kind == .brassTap }))
        XCTAssertGreaterThan(res.state.fractureProgress, 0.0)
    }

    func testPhysics_16_BrassTapEmitsSpiderwebMicroAndMajorCrackMilestones() throws {
        let porcelain = try XCTUnwrap(NieNieCatalog.specimen(id: "eggshell_porcelain"))
        var state = TactileSessionState.fresh(for: porcelain, tool: .brassSpoon)
        var sawMicro = false
        var sawMajor = false

        for _ in 0..<10 {
            let res = TactilePhysicsEngine.applyBrassTap(
                state: state,
                impactStrength: 0.55,
                fingerX: 0.0,
                fingerY: 0.0,
                specimen: porcelain
            )
            if res.events.contains(where: { $0.kind == .microCrack }) { sawMicro = true }
            if res.events.contains(where: { $0.kind == .majorCrack }) { sawMajor = true }
            state = res.state
            if state.isDestroyed { break }
        }

        XCTAssertTrue(sawMicro)
        XCTAssertTrue(sawMajor)
        XCTAssertTrue(state.isDestroyed)
    }

    func testPhysics_17_BrassTapBreaksBrittleShellAndActivatesSlowMo() throws {
        let tanghulu = try XCTUnwrap(NieNieCatalog.specimen(id: "candied_hawthorn"))
        var state = TactileSessionState.fresh(for: tanghulu, tool: .brassSpoon)
        var sawShatter = false

        for _ in 0..<10 {
            let res = TactilePhysicsEngine.applyBrassTap(
                state: state,
                impactStrength: 0.9,
                fingerX: -0.3,
                fingerY: 0.0,
                specimen: tanghulu
            )
            if res.events.contains(where: { $0.kind == .shatter }) { sawShatter = true }
            state = res.state
            if state.isDestroyed { break }
        }

        XCTAssertTrue(state.isDestroyed)
        XCTAssertTrue(sawShatter)
        XCTAssertEqual(state.slowMoRemainingSeconds, TactilePhysicsEngine.shatterSlowMoSeconds, accuracy: 0.0001)
    }

    func testPhysics_18_RollerSweepEmitsWaveCompressionCrackles() throws {
        let salt = try XCTUnwrap(NieNieCatalog.specimen(id: "flaky_sea_salt"))
        let state = TactileSessionState.fresh(for: salt, tool: .walnutRoller)
        let res = TactilePhysicsEngine.applyRollerSweep(
            state: state,
            sweepDelta: 0.30,
            fingerX: -0.5,
            fingerY: 0.0,
            specimen: salt
        )
        XCTAssertTrue(res.events.contains(where: { $0.kind == .rollerCrush }))
        XCTAssertGreaterThan(res.state.crackCount, 0)
        XCTAssertGreaterThan(res.state.fractureProgress, 0.0)
    }

    func testPhysics_19_RollerSweepPopsMultiCellSpecimenUnderWaveFront() throws {
        let bubble = try XCTUnwrap(NieNieCatalog.specimen(id: "tactile_bubble_wrap"))
        let state = TactileSessionState.fresh(for: bubble, tool: .walnutRoller)
        let res = TactilePhysicsEngine.applyRollerSweep(
            state: state,
            sweepDelta: 0.35,
            fingerX: 0.0,
            fingerY: 0.0,
            specimen: bubble
        )
        XCTAssertGreaterThan(res.state.cellsPopped, 0)
        XCTAssertEqual(res.state.poppedMask.filter { $0 }.count, res.state.cellsPopped)
    }

    func testPhysics_20_RollerSweepDestroysAtFullWaveCompletion() throws {
        let leaf = try XCTUnwrap(NieNieCatalog.specimen(id: "autumn_maple_leaf"))
        var state = TactileSessionState.fresh(for: leaf, tool: .walnutRoller)
        var sawShatter = false

        for _ in 0..<8 {
            let res = TactilePhysicsEngine.applyRollerSweep(
                state: state,
                sweepDelta: 0.25,
                fingerX: 0.4,
                fingerY: 0.0,
                specimen: leaf
            )
            if res.events.contains(where: { $0.kind == .shatter }) { sawShatter = true }
            state = res.state
            if state.isDestroyed { break }
        }

        XCTAssertTrue(state.isDestroyed)
        XCTAssertTrue(sawShatter)
        XCTAssertEqual(state.fractureProgress, 1.0, accuracy: 0.0001)
    }

    func testPhysics_21_CellPopTogglesPoppedMaskAndIncrementsCounter() throws {
        let bubble = try XCTUnwrap(NieNieCatalog.specimen(id: "tactile_bubble_wrap"))
        let state = TactileSessionState.fresh(for: bubble, tool: .burstPop)
        XCTAssertEqual(state.poppedMask.count, 25)

        let res = TactilePhysicsEngine.applyCellPop(
            state: state,
            cellIndex: 7,
            fingerX: 0.0,
            fingerY: 0.0,
            specimen: bubble
        )
        XCTAssertTrue(res.state.poppedMask[7])
        XCTAssertEqual(res.state.cellsPopped, 1)
        XCTAssertTrue(res.events.contains(where: { $0.kind == .cellPop }))
    }

    func testPhysics_22_CellPopIgnoresAlreadyPoppedCell() throws {
        let bubble = try XCTUnwrap(NieNieCatalog.specimen(id: "tactile_bubble_wrap"))
        let first = TactilePhysicsEngine.applyCellPop(
            state: .fresh(for: bubble, tool: .burstPop),
            cellIndex: 3,
            fingerX: 0.0,
            fingerY: 0.0,
            specimen: bubble
        )
        let second = TactilePhysicsEngine.applyCellPop(
            state: first.state,
            cellIndex: 3,
            fingerX: 0.0,
            fingerY: 0.0,
            specimen: bubble
        )
        XCTAssertTrue(second.events.isEmpty)
        XCTAssertEqual(second.state.cellsPopped, 1)
    }

    func testPhysics_23_CellPopOutOfBoundsIndicesAreSafeNoOps() throws {
        let bubble = try XCTUnwrap(NieNieCatalog.specimen(id: "tactile_bubble_wrap"))
        let state = TactileSessionState.fresh(for: bubble, tool: .burstPop)

        for badIndex in [-100, -1, 25, 26, 999] {
            let res = TactilePhysicsEngine.applyCellPop(
                state: state,
                cellIndex: badIndex,
                fingerX: 0.0,
                fingerY: 0.0,
                specimen: bubble
            )
            XCTAssertTrue(res.events.isEmpty)
            XCTAssertEqual(res.state.cellsPopped, 0)
        }
    }

    func testPhysics_24_CellPopCompletesWhenAll25CellsPopped() throws {
        let bubble = try XCTUnwrap(NieNieCatalog.specimen(id: "tactile_bubble_wrap"))
        var state = TactileSessionState.fresh(for: bubble, tool: .burstPop)
        var lastEvents: [TactileImpulseEvent] = []

        for idx in 0..<bubble.popCellCount {
            let res = TactilePhysicsEngine.applyCellPop(
                state: state,
                cellIndex: idx,
                fingerX: 0.0,
                fingerY: 0.0,
                specimen: bubble
            )
            lastEvents = res.events
            state = res.state
        }

        XCTAssertEqual(state.cellsPopped, 25)
        XCTAssertTrue(state.poppedMask.allSatisfy { $0 })
        XCTAssertTrue(state.isDestroyed)
        XCTAssertTrue(lastEvents.contains(where: { $0.kind == .shatter }))
    }

    func testPhysics_25_CellPopSingleCellSpecimenEscalatesToShatterIn4Bursts() {
        let grape = NieNieCatalog.defaultSpecimen
        var state = TactileSessionState.fresh(for: grape, tool: .burstPop)

        for _ in 0..<4 {
            let res = TactilePhysicsEngine.applyCellPop(
                state: state,
                cellIndex: 0,
                fingerX: 0.2,
                fingerY: 0.0,
                specimen: grape
            )
            state = res.state
        }

        XCTAssertTrue(state.isDestroyed)
        XCTAssertEqual(state.cellsPopped, 1)
    }

    func testPhysics_26_CellPopGridPanSpansLeftToRight() throws {
        let bubble = try XCTUnwrap(NieNieCatalog.specimen(id: "tactile_bubble_wrap"))
        let base = TactileSessionState.fresh(for: bubble, tool: .burstPop)

        let leftCell = TactilePhysicsEngine.applyCellPop(state: base, cellIndex: 0, fingerX: 0.0, fingerY: 0.0, specimen: bubble)
        let rightCell = TactilePhysicsEngine.applyCellPop(state: base, cellIndex: 4, fingerX: 0.0, fingerY: 0.0, specimen: bubble)

        let leftPan = try XCTUnwrap(leftCell.events.first?.pan)
        let rightPan = try XCTUnwrap(rightCell.events.first?.pan)
        XCTAssertLessThan(leftPan, -0.5)
        XCTAssertGreaterThan(rightPan, 0.5)
    }

    func testPhysics_27_StepFrameDecaysSlowMoRemainingSecondsToZero() {
        let grape = NieNieCatalog.defaultSpecimen
        var state = TactileSessionState.fresh(for: grape, tool: .pinchCrush)
        state.isDestroyed = true
        state.slowMoRemainingSeconds = 0.50

        state = TactilePhysicsEngine.stepFrame(state: state, dt: 0.20, specimen: grape)
        XCTAssertEqual(state.slowMoRemainingSeconds, 0.30, accuracy: 0.001)
        XCTAssertTrue(state.isSlowMoActive)

        for _ in 0..<3 {
            state = TactilePhysicsEngine.stepFrame(state: state, dt: 0.15, specimen: grape)
        }
        XCTAssertEqual(state.slowMoRemainingSeconds, 0.0, accuracy: 0.0001)
        XCTAssertFalse(state.isSlowMoActive)
    }

    func testPhysics_28_StepFrameCountsDown5SecondTrialToExpiry() throws {
        let soap = try XCTUnwrap(NieNieCatalog.specimen(id: "lavender_artisan_soap"))
        var state = TactileSessionState.fresh(
            for: soap,
            tool: .carvingBlade,
            trialSecondsRemaining: TactilePhysicsEngine.proTrialPreviewSeconds
        )
        XCTAssertTrue(state.isTrialPreviewActive)
        XCTAssertFalse(state.isTrialExpired)

        // 25 steps * 0.20s = 5.0s
        for _ in 0..<25 {
            state = TactilePhysicsEngine.stepFrame(state: state, dt: 0.20, specimen: soap)
        }

        XCTAssertTrue(state.isTrialExpired)
        XCTAssertEqual(state.trialSecondsRemaining ?? -1.0, 0.0, accuracy: 0.0001)
    }

    func testPhysics_29_StepFrameElasticRelaxationAppliesToCompliantOnly() throws {
        let floam = try XCTUnwrap(NieNieCatalog.specimen(id: "crunchy_floam_slime"))
        let ice = try XCTUnwrap(NieNieCatalog.specimen(id: "crystal_ice_cube"))

        var floamState = TactileSessionState.fresh(for: floam, tool: .pinchCrush)
        floamState.stressFraction = 0.60
        floamState.fractureProgress = 0.20
        let relaxedFloam = TactilePhysicsEngine.stepFrame(state: floamState, dt: 0.25, specimen: floam)
        XCTAssertLessThan(relaxedFloam.stressFraction, 0.60)

        var iceState = TactileSessionState.fresh(for: ice, tool: .pinchCrush)
        iceState.stressFraction = 0.60
        iceState.fractureProgress = 0.20
        let steppedIce = TactilePhysicsEngine.stepFrame(state: iceState, dt: 0.25, specimen: ice)
        XCTAssertEqual(steppedIce.stressFraction, 0.60, accuracy: 0.0001)
    }

    func testPhysics_30_StepFrameResilientToNaNInfinityAndNegativeDT() {
        let grape = NieNieCatalog.defaultSpecimen
        let initial = TactileSessionState.fresh(for: grape, tool: .pinchCrush)

        for badDT in [Double.nan, Double.infinity, -Double.infinity, -1.0, 0.0] {
            let next = TactilePhysicsEngine.stepFrame(state: initial, dt: badDT, specimen: grape)
            XCTAssertEqual(next.elapsedSeconds, 0.0, accuracy: 0.0001)
            XCTAssertTrue(next.stressFraction.isFinite)
            XCTAssertTrue(next.fractureProgress.isFinite)
            XCTAssertTrue(next.peakDecibelNorm.isFinite)
        }
    }

    func testPhysics_31_AllSixToolsResilientToNaNAndInfinityInputs() {
        let grape = NieNieCatalog.defaultSpecimen
        let base = TactileSessionState.fresh(for: grape, tool: .pinchCrush)

        let r1 = TactilePhysicsEngine.applyPinchForce(state: base, pressureDelta: .nan, fingerX: .infinity, fingerY: -.infinity, specimen: grape)
        let r2 = TactilePhysicsEngine.applyKnifeSlice(state: base, strokeProgressDelta: .infinity, fingerX: .nan, fingerY: .nan, specimen: grape)
        let r3 = TactilePhysicsEngine.applyCarvingStroke(state: base, dragDistance: -.infinity, fingerX: .nan, fingerY: .infinity, specimen: grape)
        let r4 = TactilePhysicsEngine.applyBrassTap(state: base, impactStrength: .nan, fingerX: .nan, fingerY: .nan, specimen: grape)
        let r5 = TactilePhysicsEngine.applyRollerSweep(state: base, sweepDelta: .nan, fingerX: .infinity, fingerY: .nan, specimen: grape)
        let r6 = TactilePhysicsEngine.applyCellPop(state: base, cellIndex: 0, fingerX: .nan, fingerY: .infinity, specimen: grape)

        for state in [r1.state, r2.state, r3.state, r4.state, r5.state, r6.state] {
            XCTAssertTrue(state.stressFraction.isFinite)
            XCTAssertTrue(state.fractureProgress.isFinite)
            XCTAssertTrue(state.lastFingerX.isFinite)
            XCTAssertTrue(state.lastFingerY.isFinite)
            XCTAssertTrue((0...100).contains(state.tingleScore))
        }
    }

    func testPhysics_32_ComputeTingleScoreZeroWhenIdleAndClamped0To100() {
        let grape = NieNieCatalog.defaultSpecimen
        let idle = TactileSessionState.fresh(for: grape, tool: .pinchCrush)
        XCTAssertEqual(TactilePhysicsEngine.computeTingleScore(state: idle, specimen: grape), 0)

        var maxed = idle
        maxed.fractureProgress = 1.0
        maxed.stressFraction = 1.0
        maxed.isDestroyed = true
        maxed.comboCount = 99
        maxed.crackCount = 50
        maxed.slicesCompleted = 20
        maxed.peakDecibelNorm = 1.0
        maxed.lastFingerX = 1.0
        let score = TactilePhysicsEngine.computeTingleScore(state: maxed, specimen: grape)
        XCTAssertTrue((80...100).contains(score))
    }

    func testPhysics_33_VisualCrackBucketMatchesAllFiveStages0Through4() {
        var state = TactileSessionState.fresh(for: NieNieCatalog.defaultSpecimen)
        state.stressFraction = 0.00
        XCTAssertEqual(state.visualCrackBucket, 0)
        state.stressFraction = 0.16
        XCTAssertEqual(state.visualCrackBucket, 1)
        state.stressFraction = 0.40
        XCTAssertEqual(state.visualCrackBucket, 2)
        state.stressFraction = 0.65
        XCTAssertEqual(state.visualCrackBucket, 3)
        state.stressFraction = 0.88
        XCTAssertEqual(state.visualCrackBucket, 4)

        state.stressFraction = 0.0
        state.isDestroyed = true
        XCTAssertEqual(state.visualCrackBucket, 4)
    }

    func testPhysics_34_FormattersAndNumericHygieneHelpers() {
        XCTAssertEqual(TactilePhysicsEngine.finite(.nan, fallback: 2.5), 2.5, accuracy: 0.0001)
        XCTAssertEqual(TactilePhysicsEngine.finite(.infinity, fallback: 1.0), 1.0, accuracy: 0.0001)
        XCTAssertEqual(TactilePhysicsEngine.clamped(5.0, min: 0.0, max: 1.0), 1.0, accuracy: 0.0001)
        XCTAssertEqual(TactilePhysicsEngine.clamped(.nan, min: 0.0, max: 1.0, fallback: 0.5), 0.5, accuracy: 0.0001)
        XCTAssertEqual(TactilePhysicsEngine.formatDuration(0.0), "0:00")
        XCTAssertEqual(TactilePhysicsEngine.formatDuration(65.9), "1:05")
        XCTAssertEqual(TactilePhysicsEngine.formatDuration(.nan), "0:00")
        XCTAssertEqual(TactilePhysicsEngine.formatScore(150), "100")
        XCTAssertEqual(TactilePhysicsEngine.formatScore(-5), "0")
        XCTAssertEqual(TactilePhysicsEngine.formatPriceUSD(0.99), "$0.99")
        XCTAssertEqual(TactilePhysicsEngine.formatPriceUSD(4.99), "$4.99")
    }

    // =========================================================================
    // MARK: - SECTION C: Binaural Stereo ASMR DSP & Procedural PBR (25 Tests)
    // =========================================================================

    func testAudio_01_OfflineInitDoesNotStartHardwareEngine() {
        let engine = BinauralASMREngine(autoStart: false, allowHardwareOutput: false)
        XCTAssertFalse(engine.isRunning)
        engine.start()
        XCTAssertFalse(engine.isRunning)
    }

    func testAudio_02_All12AcousticProfilesProduceFiniteNonSilentOfflineAudio() {
        for profile in AcousticProfile.allCases {
            let settings = NieNieAudioSettings(
                asmrVolume: 0.95,
                roomAmbienceVolume: 0.0,
                binauralWidth: 0.90,
                earProximityBoost: 0.70,
                mixWithOtherAudio: true,
                muted: false
            )
            let engine = BinauralASMREngine(
                initialStudio: .midnightSlate,
                initialSettings: settings,
                autoStart: false,
                allowHardwareOutput: false
            )
            let impulse = TactileImpulseEvent(
                kind: .shatter,
                intensity: 0.92,
                pan: 0.0,
                pitchOffset: 0.0,
                shardSpawnCount: 16,
                dustBurstCount: 14
            )
            engine.triggerEvent(impulse, profile: profile, hardness: 0.72, wetness: 0.45)
            let rendered = engine.renderOfflineFrames(2048)

            XCTAssertEqual(rendered.left.count, 2048)
            XCTAssertEqual(rendered.right.count, 2048)
            XCTAssertTrue(allFinite(rendered.left), "Non-finite left sample for \(profile.rawValue)")
            XCTAssertTrue(allFinite(rendered.right), "Non-finite right sample for \(profile.rawValue)")
            XCTAssertGreaterThan(rms(rendered.left), 0.0005, "Silent left channel for \(profile.rawValue)")
            XCTAssertGreaterThan(rms(rendered.right), 0.0005, "Silent right channel for \(profile.rawValue)")
        }
    }

    func testAudio_03_TrueBinauralStereoLeftPanProducesHigherLeftRMSThanRight() {
        let settings = NieNieAudioSettings(
            asmrVolume: 0.95,
            roomAmbienceVolume: 0.0,
            binauralWidth: 1.0,
            earProximityBoost: 0.80,
            mixWithOtherAudio: true,
            muted: false
        )
        let engine = BinauralASMREngine(
            initialStudio: .velvetBooth,
            initialSettings: settings,
            autoStart: false,
            allowHardwareOutput: false
        )
        let leftEvent = TactileImpulseEvent(
            kind: .brassTap,
            intensity: 0.90,
            pan: -1.0,
            pitchOffset: 0.0,
            shardSpawnCount: 4,
            dustBurstCount: 4
        )
        engine.triggerEvent(leftEvent, profile: .crystalIce, hardness: 0.90, wetness: 0.30)
        let rendered = engine.renderOfflineFrames(2048)

        let leftEnergy = rms(rendered.left)
        let rightEnergy = rms(rendered.right)
        XCTAssertTrue(allFinite(rendered.left) && allFinite(rendered.right))
        XCTAssertGreaterThan(leftEnergy, 0.001)
        XCTAssertGreaterThan(leftEnergy, rightEnergy * 1.25, "Expected left RMS (\(leftEnergy)) > right RMS (\(rightEnergy)) at pan = -1.0")
    }

    func testAudio_04_TrueBinauralStereoRightPanProducesHigherRightRMSThanLeft() {
        let settings = NieNieAudioSettings(
            asmrVolume: 0.95,
            roomAmbienceVolume: 0.0,
            binauralWidth: 1.0,
            earProximityBoost: 0.80,
            mixWithOtherAudio: true,
            muted: false
        )
        let engine = BinauralASMREngine(
            initialStudio: .velvetBooth,
            initialSettings: settings,
            autoStart: false,
            allowHardwareOutput: false
        )
        let rightEvent = TactileImpulseEvent(
            kind: .brassTap,
            intensity: 0.90,
            pan: 1.0,
            pitchOffset: 0.0,
            shardSpawnCount: 4,
            dustBurstCount: 4
        )
        engine.triggerEvent(rightEvent, profile: .crystalIce, hardness: 0.90, wetness: 0.30)
        let rendered = engine.renderOfflineFrames(2048)

        let leftEnergy = rms(rendered.left)
        let rightEnergy = rms(rendered.right)
        XCTAssertTrue(allFinite(rendered.left) && allFinite(rendered.right))
        XCTAssertGreaterThan(rightEnergy, 0.001)
        XCTAssertGreaterThan(rightEnergy, leftEnergy * 1.25, "Expected right RMS (\(rightEnergy)) > left RMS (\(leftEnergy)) at pan = +1.0")
    }

    func testAudio_05_CenterPanProducesBalancedNonSilentStereo() {
        let settings = NieNieAudioSettings(
            asmrVolume: 0.90,
            roomAmbienceVolume: 0.0,
            binauralWidth: 0.92,
            earProximityBoost: 0.72,
            mixWithOtherAudio: true,
            muted: false
        )
        let engine = BinauralASMREngine(initialSettings: settings, autoStart: false, allowHardwareOutput: false)
        let centerEvent = TactileImpulseEvent(kind: .cellPop, intensity: 0.85, pan: 0.0, pitchOffset: 0.0, shardSpawnCount: 2, dustBurstCount: 2)
        engine.triggerEvent(centerEvent, profile: .bubblePop, hardness: 0.3, wetness: 0.0)
        let rendered = engine.renderOfflineFrames(2048)

        let leftEnergy = rms(rendered.left)
        let rightEnergy = rms(rendered.right)
        XCTAssertGreaterThan(leftEnergy, 0.001)
        XCTAssertGreaterThan(rightEnergy, 0.001)
        let ratio = max(leftEnergy, rightEnergy) / max(0.00001, min(leftEnergy, rightEnergy))
        XCTAssertLessThan(ratio, 1.45)
    }

    func testAudio_06_MuteSilencesLeftAndRightChannelsCompletely() {
        let engine = BinauralASMREngine(autoStart: false, allowHardwareOutput: false)
        engine.setMuted(true)
        engine.triggerEvent(
            TactileImpulseEvent(kind: .shatter, intensity: 1.0, pan: 0.0, shardSpawnCount: 16, dustBurstCount: 16),
            profile: .sugarGlass,
            hardness: 0.85,
            wetness: 0.2
        )
        let rendered = engine.renderOfflineFrames(2048)
        XCTAssertEqual(maxAbs(rendered.left), 0.0, accuracy: 0.000001)
        XCTAssertEqual(maxAbs(rendered.right), 0.0, accuracy: 0.000001)

        let snapshot = engine.currentSpectrumSnapshot()
        XCTAssertTrue(snapshot.isMuted)
        XCTAssertEqual(snapshot.leftLevel, 0.0, accuracy: 0.000001)
        XCTAssertEqual(snapshot.rightLevel, 0.0, accuracy: 0.000001)
        XCTAssertTrue(snapshot.bands.allSatisfy { $0 == 0.0 })
    }

    func testAudio_07_UnmuteRestoresNonSilentOutput() {
        let engine = BinauralASMREngine(autoStart: false, allowHardwareOutput: false)
        engine.setMuted(true)
        _ = engine.renderOfflineFrames(512)
        engine.setMuted(false)
        engine.triggerEvent(
            TactileImpulseEvent(kind: .majorCrack, intensity: 0.9, pan: -0.3, shardSpawnCount: 8, dustBurstCount: 8),
            profile: .frozenFruit,
            hardness: 0.74,
            wetness: 0.72
        )
        let rendered = engine.renderOfflineFrames(2048)
        XCTAssertGreaterThan(rms(rendered.left), 0.0005)
        XCTAssertFalse(engine.currentSpectrumSnapshot().isMuted)
    }

    func testAudio_08_ContinuousFrictionRendersFiniteNonSilentStereoOutput() {
        let settings = NieNieAudioSettings(
            asmrVolume: 0.95,
            roomAmbienceVolume: 0.0,
            binauralWidth: 1.0,
            earProximityBoost: 0.75,
            mixWithOtherAudio: true,
            muted: false
        )
        let engine = BinauralASMREngine(initialSettings: settings, autoStart: false, allowHardwareOutput: false)
        engine.updateContinuousFriction(
            active: true,
            velocity: 0.85,
            pan: -0.8,
            profile: .soapCarving,
            tool: .carvingBlade
        )
        let activeRender = engine.renderOfflineFrames(2048)
        XCTAssertTrue(allFinite(activeRender.left) && allFinite(activeRender.right))
        XCTAssertGreaterThan(rms(activeRender.left), 0.0005)
        XCTAssertGreaterThan(rms(activeRender.left), rms(activeRender.right))

        engine.stopContinuousFriction()
        _ = engine.renderOfflineFrames(4096)
        let cooled = engine.renderOfflineFrames(2048)
        XCTAssertLessThan(rms(cooled.left), rms(activeRender.left))
    }

    func testAudio_09_CurrentSpectrumSnapshotReturns24FiniteUnitBands() {
        let engine = BinauralASMREngine(autoStart: false, allowHardwareOutput: false)
        engine.triggerEvent(
            TactileImpulseEvent(kind: .shatter, intensity: 0.95, pan: 0.4, shardSpawnCount: 16, dustBurstCount: 12),
            profile: .crystalIce,
            hardness: 0.92,
            wetness: 0.45
        )
        _ = engine.renderOfflineFrames(2048)
        let snapshot = engine.currentSpectrumSnapshot()

        XCTAssertEqual(snapshot.bands.count, 24)
        for band in snapshot.bands {
            XCTAssertTrue(band.isFinite)
            XCTAssertTrue((0.0...1.0).contains(band))
        }
        XCTAssertTrue(snapshot.leftLevel.isFinite && (0.0...1.0).contains(snapshot.leftLevel))
        XCTAssertTrue(snapshot.rightLevel.isFinite && (0.0...1.0).contains(snapshot.rightLevel))
        XCTAssertTrue(snapshot.peakFrequencyHz.isFinite && snapshot.peakFrequencyHz >= 0.0)
        XCTAssertTrue(snapshot.activePan.isFinite && (-1.0...1.0).contains(snapshot.activePan))
    }

    func testAudio_10_AllNineImpulseEventKindsRenderFiniteNonSilentAudio() {
        for kind in TactileImpulseEvent.Kind.allCases {
            let settings = NieNieAudioSettings(
                asmrVolume: 0.95,
                roomAmbienceVolume: 0.0,
                binauralWidth: 0.9,
                earProximityBoost: 0.7,
                mixWithOtherAudio: true,
                muted: false
            )
            let engine = BinauralASMREngine(initialSettings: settings, autoStart: false, allowHardwareOutput: false)
            let evt = TactileImpulseEvent(kind: kind, intensity: 0.85, pan: 0.0, shardSpawnCount: 6, dustBurstCount: 6)
            engine.triggerEvent(evt, profile: .frozenFruit, hardness: 0.7, wetness: 0.5)
            let out = engine.renderOfflineFrames(2048)
            XCTAssertTrue(allFinite(out.left) && allFinite(out.right))
            XCTAssertGreaterThan(rms(out.left) + rms(out.right), 0.0002, "Event kind \(kind.rawValue) was silent")
        }
    }

    func testAudio_11_AllFourStudioEnvironmentsRenderAmbienceCleanly() {
        for studio in StudioEnvironment.allCases {
            let settings = NieNieAudioSettings(
                asmrVolume: 0.0,
                roomAmbienceVolume: 0.85,
                binauralWidth: 0.9,
                earProximityBoost: 0.5,
                mixWithOtherAudio: true,
                muted: false
            )
            let engine = BinauralASMREngine(initialStudio: studio, initialSettings: settings, autoStart: false, allowHardwareOutput: false)
            engine.setStudio(studio)
            XCTAssertEqual(engine.currentStudio, studio)
            let out = engine.renderOfflineFrames(2048)
            XCTAssertTrue(allFinite(out.left) && allFinite(out.right))
            XCTAssertGreaterThan(rms(out.left) + rms(out.right), 0.00001)
        }
    }

    func testAudio_12_UnlockChimeRendersFiniteNonSilentStereoAudio() {
        let settings = NieNieAudioSettings(asmrVolume: 0.95, roomAmbienceVolume: 0.0, muted: false)
        let engine = BinauralASMREngine(initialSettings: settings, autoStart: false, allowHardwareOutput: false)
        engine.triggerUnlockChime()
        let out = engine.renderOfflineFrames(2048)
        XCTAssertTrue(allFinite(out.left) && allFinite(out.right))
        XCTAssertGreaterThan(rms(out.left), 0.0005)
        XCTAssertGreaterThan(rms(out.right), 0.0005)
    }

    func testAudio_13_SettingsSanitizationClampsOutOfRangeAndNaN() {
        let engine = BinauralASMREngine(autoStart: false, allowHardwareOutput: false)
        engine.setASMRVolume(.nan)
        engine.setRoomAmbienceVolume(.infinity)
        engine.setBinauralWidth(4.5)
        engine.setEarProximityBoost(-2.0)
        engine.setMixWithOthers(false)

        XCTAssertEqual(engine.asmrVolume, 0.90, accuracy: 0.0001)
        XCTAssertEqual(engine.roomAmbienceVolume, 0.35, accuracy: 0.0001)
        XCTAssertEqual(engine.binauralWidth, 1.0, accuracy: 0.0001)
        XCTAssertEqual(engine.earProximityBoost, 0.0, accuracy: 0.0001)
        XCTAssertFalse(engine.mixWithOthers)
    }

    func testAudio_14_ZeroFrameOfflineRenderReturnsEmptyBuffers() {
        let engine = BinauralASMREngine(autoStart: false, allowHardwareOutput: false)
        let zero = engine.renderOfflineFrames(0)
        XCTAssertTrue(zero.left.isEmpty)
        XCTAssertTrue(zero.right.isEmpty)
        let neg = engine.renderOfflineFrames(-10)
        XCTAssertTrue(neg.left.isEmpty)
        XCTAssertTrue(neg.right.isEmpty)
    }

    func testAudio_15_PauseResumeStopLifecycleSafeOffline() {
        let engine = BinauralASMREngine(autoStart: false, allowHardwareOutput: false)
        engine.pauseForBackground()
        engine.resumeIfNeeded()
        engine.stop()
        XCTAssertFalse(engine.isRunning)
    }

    func testPBR_16_Eco30GeneratesValid256x256TextureSet() {
        ProceduralASMRTextures.clearCache()
        let set = ProceduralASMRTextures.textureSet(for: .midnightSlate, quality: GraphicsQualityTier.eco30.qualityIndex)
        XCTAssertEqual(set.resolution, 256)
        XCTAssertEqual(set.diffuse.cgImage?.width, 256)
        XCTAssertEqual(set.diffuse.cgImage?.height, 256)
        XCTAssertEqual(set.normal.cgImage?.width, 256)
        XCTAssertEqual(set.roughness.cgImage?.width, 256)
    }

    func testPBR_17_Balanced60GeneratesValid512x512TextureSet() {
        ProceduralASMRTextures.clearCache()
        let set = ProceduralASMRTextures.textureSet(for: .carraraMarble, quality: GraphicsQualityTier.balanced60.qualityIndex)
        XCTAssertEqual(set.resolution, 512)
        XCTAssertEqual(set.diffuse.cgImage?.width, 512)
        XCTAssertEqual(set.diffuse.cgImage?.height, 512)
        XCTAssertEqual(set.normal.cgImage?.width, 512)
        XCTAssertEqual(set.roughness.cgImage?.width, 512)
    }

    func testPBR_18_AllFourStudioSurfaceMaterialsSynthesizeValidPBR() {
        ProceduralASMRTextures.clearCache()
        for studio in StudioEnvironment.allCases {
            let mat = ProceduralASMRTextures.makeStudioSurfaceMaterial(for: studio, quality: 0)
            XCTAssertEqual(mat.lightingModel, .physicallyBased)
            XCTAssertNotNil(mat.diffuse.contents as? UIImage)
            XCTAssertNotNil(mat.normal.contents as? UIImage)
            XCTAssertNotNil(mat.roughness.contents as? UIImage)
        }
    }

    func testPBR_19_AllSixToolMaterialsSynthesizeValidPBR() {
        ProceduralASMRTextures.clearCache()
        for tool in TactileTool.allCases {
            let mat = ProceduralASMRTextures.makeToolMaterial(for: tool, quality: 0)
            XCTAssertEqual(mat.lightingModel, .physicallyBased)
            XCTAssertNotNil(mat.diffuse.contents as? UIImage)
            XCTAssertNotNil(mat.normal.contents as? UIImage)
            XCTAssertNotNil(mat.roughness.contents as? UIImage)
        }
    }

    func testPBR_20_SpecimenCrackBuckets0Through4CacheFiveDistinctSets() {
        ProceduralASMRTextures.clearCache()
        let grape = NieNieCatalog.defaultSpecimen
        let intensities = [0.0, 0.22, 0.48, 0.72, 0.94]

        for intensity in intensities {
            let mat = ProceduralASMRTextures.makeSpecimenMaterial(for: grape, crackIntensity: intensity, quality: 0)
            XCTAssertEqual(mat.lightingModel, .physicallyBased)
            XCTAssertTrue((0.08...0.32).contains(mat.normal.intensity))
        }
        XCTAssertEqual(ProceduralASMRTextures.cachedTextureSetCount(), 5)
    }

    func testPBR_21_CrackBucketQuantizationAlignedWithSessionState() {
        XCTAssertEqual(ProceduralASMRTextures.crackBucket(for: 0.0), 0)
        XCTAssertEqual(ProceduralASMRTextures.crackBucket(for: 0.16), 1)
        XCTAssertEqual(ProceduralASMRTextures.crackBucket(for: 0.40), 2)
        XCTAssertEqual(ProceduralASMRTextures.crackBucket(for: 0.65), 3)
        XCTAssertEqual(ProceduralASMRTextures.crackBucket(for: 0.88), 4)
        XCTAssertEqual(ProceduralASMRTextures.crackBucket(for: .nan), 0)
    }

    func testPBR_22_NormalIntensityStrictlyBounded008To032() {
        ProceduralASMRTextures.clearCache()
        let presets: [ASMRMaterialPreset] = [
            .midnightSlate, .kyotoHinoki, .carraraMarble, .velvetBooth,
            .damascusSteel, .antiqueBrass, .oiledWalnut,
            .frostedFruit(), .crystalIce(), .sugarGlaze(), .artisanSoap(), .floralFoam()
        ]
        for preset in presets {
            let set = ProceduralASMRTextures.textureSet(for: preset, quality: 0)
            XCTAssertGreaterThanOrEqual(set.normalIntensity, 0.08)
            XCTAssertLessThanOrEqual(set.normalIntensity, 0.32)
        }
    }

    func testPBR_23_LRUCacheRemainsBoundedAtMost16EntriesAndUnder42MB() {
        ProceduralASMRTextures.clearCache()
        // Generate 20 distinct 512x512 specimen texture sets to exercise LRU eviction cleanly.
        for specimen in NieNieCatalog.specimens.prefix(20) {
            _ = ProceduralASMRTextures.makeSpecimenMaterial(for: specimen, crackIntensity: 0.30, quality: 1)
            XCTAssertLessThanOrEqual(ProceduralASMRTextures.cachedTextureSetCount(), 16)
            XCTAssertLessThan(ProceduralASMRTextures.estimatedCacheMemoryMB(), 42.0)
        }
        XCTAssertEqual(ProceduralASMRTextures.cachedTextureSetCount(), 16)
        XCTAssertLessThan(ProceduralASMRTextures.estimatedCacheMemoryMB(), 42.0)
    }

    func testPBR_24_ClearCacheResetsCountAndMemoryToZero() {
        _ = ProceduralASMRTextures.textureSet(for: .midnightSlate, quality: 0)
        XCTAssertGreaterThan(ProceduralASMRTextures.cachedTextureSetCount(), 0)
        ProceduralASMRTextures.clearCache()
        XCTAssertEqual(ProceduralASMRTextures.cachedTextureSetCount(), 0)
        XCTAssertEqual(ProceduralASMRTextures.estimatedCacheMemoryMB(), 0.0, accuracy: 0.0001)
    }

    func testPBR_25_All14SurfaceStylesAnd34SpecimenMappingsSynthesizeCleanly() {
        ProceduralASMRTextures.clearCache()
        let mappedStyles = Set(NieNieCatalog.specimens.map { ASMRMaterialPreset.surfaceStyle(for: $0) })
        XCTAssertEqual(mappedStyles, Set(SpecimenSurfaceStyle.allCases))

        for style in SpecimenSurfaceStyle.allCases {
            let preset = ASMRMaterialPreset.specimen(
                baseHex: 0x6AA36B,
                innerHex: 0xC8E0C0,
                wetness: 0.45,
                crackIntensity: 0.42,
                style: style
            )
            let set = ProceduralASMRTextures.textureSet(for: preset, quality: 0)
            XCTAssertEqual(set.resolution, 256)
            XCTAssertNotNil(set.diffuse.cgImage)
        }
        ProceduralASMRTextures.clearCache()
    }

    // =========================================================================
    // MARK: - SECTION D: Persistence, StoreKit Entitlements & Widget Snapshot (22 Tests)
    // =========================================================================

    func testPersistence_01_ColdLoadPerformsZeroDiskWrites() throws {
        let dir = try makeTempDirectory()
        XCTAssertTrue(NieNiePersistence.loadCrushRecords(from: dir).isEmpty)
        XCTAssertEqual(NieNiePersistence.loadPreferences(from: dir), .defaultPreferences)
        XCTAssertEqual(NieNiePersistence.loadAudioSettings(from: dir), .defaultSettings)
        XCTAssertEqual(NieNiePersistence.loadEntitlements(from: dir), .starter)
        XCTAssertEqual(NieNiePersistence.loadAchievements(from: dir).count, 16)
        _ = NieNiePersistence.loadLatestWidgetSnapshot(from: dir)

        let files = try directoryContents(at: dir)
        XCTAssertTrue(files.isEmpty, "Cold persistence reads must never create files on disk")
    }

    func testPersistence_02_CrushRecordsRoundTripSaveAndLoad() throws {
        let dir = try makeTempDirectory()
        let record = makeSampleRecord(specimenID: "crystal_ice_cube", tool: .brassSpoon, studio: .kyotoHinoki, tingleScore: 97, comboPeak: 22)
        XCTAssertTrue(NieNiePersistence.saveCrushRecords([record], to: dir))

        let loaded = NieNiePersistence.loadCrushRecords(from: dir)
        XCTAssertEqual(loaded.count, 1)
        let first = try XCTUnwrap(loaded.first)
        XCTAssertEqual(first.id, record.id)
        XCTAssertEqual(first.specimenID, "crystal_ice_cube")
        XCTAssertEqual(first.tool, .brassSpoon)
        XCTAssertEqual(first.studio, .kyotoHinoki)
        XCTAssertEqual(first.tingleScore, 97)
        XCTAssertEqual(first.comboPeak, 22)
    }

    func testPersistence_03_CrushRecordsEnforce500CapAndNewestFirstOrder() throws {
        let dir = try makeTempDirectory()
        let baseDate = Date(timeIntervalSince1970: 1_750_000_000)
        var records: [CompletedCrushRecord] = []
        records.reserveCapacity(540)
        for i in 0..<540 {
            records.append(
                makeSampleRecord(
                    specimenID: "frozen_grape",
                    tingleScore: 80 + (i % 20),
                    createdAt: baseDate.addingTimeInterval(Double(i) * 10.0)
                )
            )
        }
        XCTAssertTrue(NieNiePersistence.saveCrushRecords(records, to: dir))

        let loaded = NieNiePersistence.loadCrushRecords(from: dir)
        XCTAssertEqual(loaded.count, NieNiePersistence.maxStoredRecords)
        XCTAssertEqual(loaded.count, 500)
        let newest = try XCTUnwrap(loaded.first)
        let oldest = try XCTUnwrap(loaded.last)
        XCTAssertGreaterThan(newest.createdAt, oldest.createdAt)
    }

    func testPersistence_04_CrushRecordsDeduplicateByUUID() throws {
        let dir = try makeTempDirectory()
        let fixedID = UUID()
        let r1 = CompletedCrushRecord(id: fixedID, specimenID: "frozen_grape", toolRawValue: "pinchCrush", studioRawValue: "midnightSlate", tingleScore: 90, comboPeak: 10, crackCount: 4, slicesCompleted: 0, durationSeconds: 8.0)
        let r2 = CompletedCrushRecord(id: fixedID, specimenID: "frozen_grape", toolRawValue: "pinchCrush", studioRawValue: "midnightSlate", tingleScore: 92, comboPeak: 12, crackCount: 5, slicesCompleted: 0, durationSeconds: 9.0)

        XCTAssertTrue(NieNiePersistence.saveCrushRecords([r1, r2], to: dir))
        XCTAssertEqual(NieNiePersistence.loadCrushRecords(from: dir).count, 1)
    }

    func testPersistence_05_TogglePinFavoritePersistsAcrossReload() throws {
        let dir = try makeTempDirectory()
        let record = makeSampleRecord(isPinnedFavorite: false)
        XCTAssertTrue(NieNiePersistence.saveCrushRecords([record], to: dir))

        let pinned = NieNiePersistence.togglePinFavorite(recordID: record.id, in: dir)
        XCTAssertTrue(try XCTUnwrap(pinned.first).isPinnedFavorite)
        XCTAssertTrue(try XCTUnwrap(NieNiePersistence.loadCrushRecords(from: dir).first).isPinnedFavorite)

        let unpinned = NieNiePersistence.togglePinFavorite(recordID: record.id, in: dir)
        XCTAssertFalse(try XCTUnwrap(unpinned.first).isPinnedFavorite)
    }

    func testPersistence_06_DeleteCrushRecordRemovesAndPersists() throws {
        let dir = try makeTempDirectory()
        let r1 = makeSampleRecord(specimenID: "frozen_grape")
        let r2 = makeSampleRecord(specimenID: "raw_honeycomb")
        XCTAssertTrue(NieNiePersistence.saveCrushRecords([r1, r2], to: dir))

        let remaining = NieNiePersistence.deleteCrushRecord(recordID: r1.id, in: dir)
        XCTAssertEqual(remaining.count, 1)
        XCTAssertEqual(remaining.first?.id, r2.id)
        XCTAssertEqual(NieNiePersistence.loadCrushRecords(from: dir).count, 1)
    }

    func testPersistence_07_PreferencesRoundTripAndSanitization() throws {
        let dir = try makeTempDirectory()
        let prefs = NieNiePreferences(
            languageRawValue: NieNieLanguage.zhHans.rawValue,
            themeModeRawValue: NieNieThemeMode.light.rawValue,
            studioRawValue: StudioEnvironment.kyotoHinoki.rawValue,
            qualityTierRawValue: GraphicsQualityTier.studioAA.rawValue,
            hapticsEnabled: false,
            slowMoOnShatter: false,
            showSpectrogram: false,
            selectedSpecimenID: "invalid_specimen_fallback",
            hasCompletedOnboarding: true
        )
        XCTAssertTrue(NieNiePersistence.savePreferences(prefs, to: dir))

        let loaded = NieNiePersistence.loadPreferences(from: dir)
        XCTAssertEqual(loaded.language, .zhHans)
        XCTAssertEqual(loaded.themeMode, .light)
        XCTAssertEqual(loaded.studio, .kyotoHinoki)
        XCTAssertEqual(loaded.qualityTier, .studioAA)
        XCTAssertFalse(loaded.hapticsEnabled)
        XCTAssertFalse(loaded.slowMoOnShatter)
        XCTAssertFalse(loaded.showSpectrogram)
        XCTAssertEqual(loaded.selectedSpecimenID, "frozen_grape")
        XCTAssertTrue(loaded.hasCompletedOnboarding)
    }

    func testPersistence_08_AudioSettingsRoundTripAndClamping() throws {
        let dir = try makeTempDirectory()
        let settings = NieNieAudioSettings(
            asmrVolume: 1.5,
            roomAmbienceVolume: -0.4,
            binauralWidth: 0.78,
            earProximityBoost: 0.64,
            mixWithOtherAudio: false,
            muted: true
        )
        XCTAssertTrue(NieNiePersistence.saveAudioSettings(settings, to: dir))

        let loaded = NieNiePersistence.loadAudioSettings(from: dir)
        XCTAssertEqual(loaded.asmrVolume, 1.0, accuracy: 0.0001)
        XCTAssertEqual(loaded.roomAmbienceVolume, 0.0, accuracy: 0.0001)
        XCTAssertEqual(loaded.binauralWidth, 0.78, accuracy: 0.0001)
        XCTAssertEqual(loaded.earProximityBoost, 0.64, accuracy: 0.0001)
        XCTAssertFalse(loaded.mixWithOtherAudio)
        XCTAssertTrue(loaded.muted)
    }

    func testPersistence_09_GrantPurchasedIndividualProductUnlocksOnlyThatSpecimen() throws {
        let dir = try makeTempDirectory()
        let soap = try XCTUnwrap(NieNieCatalog.specimen(id: "lavender_artisan_soap"))
        let foam = try XCTUnwrap(NieNieCatalog.specimen(id: "floral_dry_foam"))

        let updated = NieNiePersistence.grantPurchasedProduct(
            productID: "com.kzg.nienie.item.lavender_artisan_soap",
            in: dir
        )
        XCTAssertFalse(updated.allAccessVaultUnlocked)
        XCTAssertTrue(NieNieCatalog.isSpecimenUnlocked(soap, entitlements: updated))
        XCTAssertFalse(NieNieCatalog.isSpecimenUnlocked(foam, entitlements: updated))
        XCTAssertEqual(NieNieCatalog.unlockedCount(entitlements: updated), 13)

        let reloaded = NieNiePersistence.loadEntitlements(from: dir)
        XCTAssertEqual(reloaded.unlockedProductIDs, ["com.kzg.nienie.item.lavender_artisan_soap"])
    }

    func testPersistence_10_GrantPurchasedVaultAllUnlocksAll22ProSpecimens() throws {
        let dir = try makeTempDirectory()
        let updated = NieNiePersistence.grantPurchasedProduct(
            productID: NieNieCatalog.allAccessProductID,
            in: dir
        )
        XCTAssertTrue(updated.allAccessVaultUnlocked)
        XCTAssertEqual(NieNieCatalog.unlockedCount(entitlements: updated), 34)
        for proSpecimen in NieNieCatalog.premiumSpecimens {
            XCTAssertTrue(NieNieCatalog.isSpecimenUnlocked(proSpecimen, entitlements: updated))
        }
    }

    func testPersistence_11_GrantInvalidProductIDIgnoredSafely() throws {
        let dir = try makeTempDirectory()
        let updated = NieNiePersistence.grantPurchasedProduct(productID: "com.kzg.nienie.fake.sku", in: dir)
        XCTAssertTrue(updated.unlockedProductIDs.isEmpty)
        XCTAssertFalse(updated.allAccessVaultUnlocked)
        XCTAssertTrue(try directoryContents(at: dir).isEmpty)
    }

    func testPersistence_12_SyncStoreKitEntitlementsReplacesAndUpdatesWidgetSnapshot() throws {
        let dir = try makeTempDirectory()
        let synced = NieNiePersistence.syncStoreKitEntitlements(
            purchasedProductIDs: [
                "com.kzg.nienie.item.gym_chalk_block",
                "com.kzg.nienie.item.invalid_ignored"
            ],
            in: dir
        )
        XCTAssertEqual(synced.unlockedProductIDs, ["com.kzg.nienie.item.gym_chalk_block"])
        XCTAssertFalse(synced.allAccessVaultUnlocked)

        let snap = NieNiePersistence.loadLatestWidgetSnapshot(from: dir)
        XCTAssertEqual(snap.unlockedSpecimensCount, 13)
    }

    func testPersistence_13_ToggleFavoriteSpecimenPersistsAndRejectsInvalidID() throws {
        let dir = try makeTempDirectory()
        let added = NieNiePersistence.toggleFavoriteSpecimen(specimenID: "frozen_grape", in: dir)
        XCTAssertTrue(added.favoriteSpecimenIDs.contains("frozen_grape"))

        let ignored = NieNiePersistence.toggleFavoriteSpecimen(specimenID: "unknown_id", in: dir)
        XCTAssertEqual(ignored.favoriteSpecimenIDs, ["frozen_grape"])

        let removed = NieNiePersistence.toggleFavoriteSpecimen(specimenID: "frozen_grape", in: dir)
        XCTAssertFalse(removed.favoriteSpecimenIDs.contains("frozen_grape"))
    }

    func testPersistence_14_ResetProgressPreservingPurchasesKeepsStoreUnlocksButClearsStats() throws {
        let dir = try makeTempDirectory()
        _ = NieNiePersistence.grantPurchasedProduct(productID: "com.kzg.nienie.item.lavender_artisan_soap", in: dir)
        _ = NieNiePersistence.recordCompletedCrush(makeSampleRecord(tingleScore: 95, comboPeak: 22), slowMoTriggered: true, in: dir)

        NieNiePersistence.resetProgress(preserveStorePurchases: true, in: dir)

        XCTAssertTrue(NieNiePersistence.loadCrushRecords(from: dir).isEmpty)
        let entitlements = NieNiePersistence.loadEntitlements(from: dir)
        XCTAssertEqual(entitlements.totalSpecimensCrushed, 0)
        XCTAssertEqual(entitlements.bestComboEver, 0)
        XCTAssertTrue(entitlements.unlockedProductIDs.contains("com.kzg.nienie.item.lavender_artisan_soap"))
        XCTAssertTrue(NieNiePersistence.loadAchievements(from: dir).allSatisfy { $0.isUnlocked == false })
    }

    func testPersistence_15_ResetProgressWithoutPreservingPurchasesClearsEntitlements() throws {
        let dir = try makeTempDirectory()
        _ = NieNiePersistence.grantPurchasedProduct(productID: NieNieCatalog.allAccessProductID, in: dir)
        NieNiePersistence.resetProgress(preserveStorePurchases: false, in: dir)

        let entitlements = NieNiePersistence.loadEntitlements(from: dir)
        XCTAssertFalse(entitlements.allAccessVaultUnlocked)
        XCTAssertTrue(entitlements.unlockedProductIDs.isEmpty)
    }

    func testPersistence_16_EvaluateAll16AchievementsMilestoneUnlockLogic() {
        var records: [CompletedCrushRecord] = []
        let freeIDs = NieNieCatalog.freeSpecimens.map { $0.id }
        let studios = StudioEnvironment.allCases
        let tools = TactileTool.allCases

        // Cover all 12 free specimens with score >= 88, all 4 studios, all 6 tools, plus 5x knife/carve/pop/frost/sugar.
        for idx in 0..<12 {
            records.append(
                makeSampleRecord(
                    specimenID: freeIDs[idx],
                    tool: tools[idx % tools.count],
                    studio: studios[idx % studios.count],
                    tingleScore: 92,
                    comboPeak: idx == 0 ? 25 : 10
                )
            )
        }
        for _ in 0..<5 {
            records.append(makeSampleRecord(specimenID: "frozen_grape", tool: .hinokiKnife, studio: .midnightSlate, tingleScore: 90, comboPeak: 8))
            records.append(makeSampleRecord(specimenID: "candied_hawthorn", tool: .carvingBlade, studio: .kyotoHinoki, tingleScore: 90, comboPeak: 8))
            records.append(makeSampleRecord(specimenID: "tactile_bubble_wrap", tool: .burstPop, studio: .velvetBooth, tingleScore: 90, comboPeak: 8))
        }

        let entitlements = NieNieVaultEntitlements(
            totalSpecimensCrushed: 105,
            bestComboEver: 25,
            visitedStudioRawValues: Set(StudioEnvironment.allCases.map { $0.rawValue }),
            usedToolRawValues: Set(TactileTool.allCases.map { $0.rawValue }),
            slowMoTriggerCount: 6,
            binauralWideCrushCount: 6
        )

        let eval = NieNiePersistence.evaluateAchievements(
            records: records,
            entitlements: entitlements,
            existing: NieNiePersistence.defaultAchievementProgressList()
        )

        XCTAssertEqual(eval.updated.count, 16)
        XCTAssertEqual(eval.newlyUnlocked.count, 16)
        for progress in eval.updated {
            XCTAssertTrue(progress.isUnlocked, "Expected achievement \(progress.achievement.rawValue) to unlock")
            XCTAssertEqual(progress.progressFraction, 1.0, accuracy: 0.0001)
            XCTAssertNotNil(progress.unlockedAt)
        }
    }

    func testPersistence_17_EvaluateAchievementsNeverRevokesUnlockedMilestones() throws {
        let initial = NieNiePersistence.evaluateAchievements(
            records: [makeSampleRecord()],
            entitlements: NieNieVaultEntitlements(totalSpecimensCrushed: 1),
            existing: NieNiePersistence.defaultAchievementProgressList()
        )
        XCTAssertTrue(initial.newlyUnlocked.contains(.firstCrunch))

        let reevaluated = NieNiePersistence.evaluateAchievements(
            records: [],
            entitlements: .starter,
            existing: initial.updated
        )
        let firstCrunch = try XCTUnwrap(reevaluated.updated.first(where: { $0.achievement == .firstCrunch }))
        XCTAssertTrue(firstCrunch.isUnlocked)
        XCTAssertTrue(reevaluated.newlyUnlocked.isEmpty)
    }

    func testPersistence_18_RecordCompletedCrushAtomicCommitUpdatesAllStores() throws {
        let dir = try makeTempDirectory()
        let record = makeSampleRecord(specimenID: "raw_honeycomb", tool: .hinokiKnife, studio: .kyotoHinoki, tingleScore: 91, comboPeak: 14, slicesCompleted: 8)
        let commit = NieNiePersistence.recordCompletedCrush(
            record,
            slowMoTriggered: true,
            binauralWidthUsed: 0.92,
            in: dir
        )

        XCTAssertTrue(commit.didPersistSuccessfully)
        XCTAssertEqual(commit.records.count, 1)
        XCTAssertEqual(commit.entitlements.totalSpecimensCrushed, 1)
        XCTAssertEqual(commit.entitlements.bestComboEver, 14)
        XCTAssertEqual(commit.entitlements.slowMoTriggerCount, 1)
        XCTAssertEqual(commit.entitlements.binauralWideCrushCount, 1)
        XCTAssertTrue(commit.newlyUnlockedAchievements.contains(.firstCrunch))
        XCTAssertEqual(commit.widgetSnapshot.totalCrushes, 1)
        XCTAssertEqual(commit.widgetSnapshot.lastSpecimenID, "raw_honeycomb")
    }

    func testPersistence_19_RecordCompletedCrushDeduplicatesRepeatedUUID() throws {
        let dir = try makeTempDirectory()
        let record = makeSampleRecord()
        let first = NieNiePersistence.recordCompletedCrush(record, slowMoTriggered: true, in: dir)
        let second = NieNiePersistence.recordCompletedCrush(record, slowMoTriggered: true, in: dir)

        XCTAssertEqual(first.entitlements.totalSpecimensCrushed, 1)
        XCTAssertEqual(second.entitlements.totalSpecimensCrushed, 1)
        XCTAssertEqual(second.entitlements.slowMoTriggerCount, 1)
        XCTAssertEqual(second.records.count, 1)
    }

    func testPersistence_20_WidgetSnapshotStrictlyUnder4096BytesAndRoundTrips() throws {
        let dir = try makeTempDirectory()
        let snapshot = NieNiePersistence.buildWidgetSnapshot(
            records: [makeSampleRecord(specimenID: "crystal_ice_cube", tingleScore: 96)],
            entitlements: NieNieVaultEntitlements(allAccessVaultUnlocked: true, totalSpecimensCrushed: 42, bestComboEver: 24),
            achievements: NieNiePersistence.defaultAchievementProgressList(),
            preferences: NieNiePreferences(studioRawValue: StudioEnvironment.velvetBooth.rawValue)
        )

        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        let encoded = try encoder.encode(snapshot)
        XCTAssertLessThan(encoded.count, NieNiePersistence.maxWidgetSnapshotBytes)
        XCTAssertLessThan(encoded.count, 4096)

        XCTAssertTrue(NieNiePersistence.writeWidgetSnapshot(snapshot, to: dir))
        let loaded = NieNiePersistence.loadLatestWidgetSnapshot(from: dir)
        XCTAssertEqual(loaded.totalCrushes, 42)
        XCTAssertEqual(loaded.bestCombo, 24)
        XCTAssertEqual(loaded.unlockedSpecimensCount, 34)
        XCTAssertEqual(loaded.preferredStudio, .velvetBooth)
    }

    func testPersistence_21_WidgetSnapshotColdFallbackPerformsZeroDiskWrites() throws {
        let dir = try makeTempDirectory()
        let snap = NieNiePersistence.loadLatestWidgetSnapshot(from: dir)
        XCTAssertEqual(snap.totalCrushes, 0)
        XCTAssertEqual(snap.unlockedSpecimensCount, 12)
        XCTAssertEqual(snap.totalSpecimensCount, 34)
        XCTAssertTrue(try directoryContents(at: dir).isEmpty)
    }

    func testPersistence_22_CalculateCrushStreakDaysConsecutiveGapAndEmpty() throws {
        XCTAssertEqual(NieNiePersistence.calculateCrushStreakDays(records: []), 0)

        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date()).addingTimeInterval(3600)
        let yesterday = try XCTUnwrap(calendar.date(byAdding: .day, value: -1, to: today))
        let twoDaysAgo = try XCTUnwrap(calendar.date(byAdding: .day, value: -2, to: today))
        let fiveDaysAgo = try XCTUnwrap(calendar.date(byAdding: .day, value: -5, to: today))

        let records = [
            makeSampleRecord(createdAt: today),
            makeSampleRecord(createdAt: yesterday),
            makeSampleRecord(createdAt: twoDaysAgo),
            makeSampleRecord(createdAt: fiveDaysAgo)
        ]
        XCTAssertEqual(NieNiePersistence.calculateCrushStreakDays(records: records, now: today), 3)

        let staleOnly = [makeSampleRecord(createdAt: fiveDaysAgo)]
        XCTAssertEqual(NieNiePersistence.calculateCrushStreakDays(records: staleOnly, now: today), 0)
    }

    // =========================================================================
    // MARK: - SECTION E: ViewModel, StoreKit, Haptics, WCAG AA & Card Renderer (49 Tests)
    // =========================================================================

    @MainActor
    func testViewModel_01_FreshInitPerformsZeroDiskWritesAndZeroHardwareAudio() throws {
        let dir = try makeTempDirectory()
        let vm = NieNieViewModel(storageDirectory: dir, enableHardwareAudio: false, isUITesting: false)

        XCTAssertFalse(vm.isAudioRunning)
        XCTAssertFalse(vm.audioEngine.isRunning)
        XCTAssertEqual(vm.totalCrushes, 0)
        XCTAssertTrue(try directoryContents(at: dir).isEmpty, "Fresh ViewModel init must not write to disk")
    }

    @MainActor
    func testViewModel_02_DefaultStateStartsWithFrozenGrapeAndMidnightSlate() throws {
        let dir = try makeTempDirectory()
        let vm = NieNieViewModel(storageDirectory: dir, enableHardwareAudio: false)

        XCTAssertEqual(vm.selectedSpecimen.id, "frozen_grape")
        XCTAssertEqual(vm.activeTool, .pinchCrush)
        XCTAssertEqual(vm.studio, .midnightSlate)
        XCTAssertEqual(vm.freeCount, 12)
        XCTAssertEqual(vm.premiumCount, 22)
        XCTAssertEqual(vm.unlockedCount, 12)
        XCTAssertTrue(vm.isCurrentSpecimenUnlocked)
        XCTAssertFalse(vm.isInTrialPreview)
    }

    @MainActor
    func testViewModel_03_PinchCrushFlowViaCanvasGestureRecordsCompletedCrush() throws {
        let dir = try makeTempDirectory()
        let vm = NieNieViewModel(storageDirectory: dir, enableHardwareAudio: false)

        vm.handleCanvasGesture(.began(x: 0.0, y: 0.0))
        for _ in 0..<14 {
            vm.handleCanvasGesture(.pinch(scaleDelta: 0.16, x: -0.2, y: 0.0))
            if vm.session.isDestroyed { break }
        }
        vm.handleCanvasGesture(.ended)

        XCTAssertTrue(vm.session.isDestroyed)
        XCTAssertEqual(vm.totalCrushes, 1)
        XCTAssertEqual(vm.crushRecords.count, 1)
        XCTAssertNotNil(vm.latestRecord)
        XCTAssertGreaterThan(vm.burstCounter, 0)
    }

    @MainActor
    func testViewModel_04_TriggerPrimaryActionAdvancesAndShattersSpecimen() throws {
        let dir = try makeTempDirectory()
        let vm = NieNieViewModel(storageDirectory: dir, enableHardwareAudio: false)

        for _ in 0..<12 {
            vm.triggerPrimaryAction()
            if vm.session.isDestroyed { break }
        }

        XCTAssertTrue(vm.session.isDestroyed)
        XCTAssertEqual(vm.totalCrushes, 1)
        XCTAssertNotNil(vm.latestRecord)
    }

    @MainActor
    func testViewModel_05_KnifeSliceFlowOnHoneycombCompletesAndPersists() throws {
        let dir = try makeTempDirectory()
        let vm = NieNieViewModel(storageDirectory: dir, enableHardwareAudio: false)
        let honeycomb = try XCTUnwrap(NieNieCatalog.specimen(id: "raw_honeycomb"))

        vm.selectSpecimen(honeycomb)
        XCTAssertEqual(vm.selectedSpecimen.id, "raw_honeycomb")
        XCTAssertEqual(vm.activeTool, .hinokiKnife)

        for _ in 0..<(honeycomb.defaultSliceCount + 2) {
            vm.triggerPrimaryAction()
            if vm.session.isDestroyed { break }
        }

        XCTAssertTrue(vm.session.isDestroyed)
        XCTAssertEqual(vm.session.slicesCompleted, honeycomb.defaultSliceCount)
        XCTAssertEqual(vm.latestRecord?.specimenID, "raw_honeycomb")
    }

    @MainActor
    func testViewModel_06_CarvingFlowOnUnlockedLavenderSoapCompletes() throws {
        let dir = try makeTempDirectory()
        let vm = NieNieViewModel(storageDirectory: dir, enableHardwareAudio: false)
        let soap = try XCTUnwrap(NieNieCatalog.specimen(id: "lavender_artisan_soap"))

        vm.grantLocalTestEntitlement(productID: "com.kzg.nienie.item.lavender_artisan_soap")
        vm.selectSpecimen(soap)
        XCTAssertEqual(vm.selectedSpecimen.id, "lavender_artisan_soap")
        XCTAssertEqual(vm.activeTool, .carvingBlade)

        for _ in 0..<(soap.targetCarvingCurls + 4) {
            vm.triggerPrimaryAction()
            if vm.session.isDestroyed { break }
        }

        XCTAssertTrue(vm.session.isDestroyed)
        XCTAssertEqual(vm.session.shavingsCurled, soap.targetCarvingCurls)
    }

    @MainActor
    func testViewModel_07_BubbleWrapPopFlowCompletesAll25Cells() throws {
        let dir = try makeTempDirectory()
        let vm = NieNieViewModel(storageDirectory: dir, enableHardwareAudio: false)
        let bubble = try XCTUnwrap(NieNieCatalog.specimen(id: "tactile_bubble_wrap"))

        vm.selectSpecimen(bubble)
        XCTAssertEqual(vm.activeTool, .burstPop)

        for _ in 0..<30 {
            vm.triggerPrimaryAction()
            if vm.session.isDestroyed { break }
        }

        XCTAssertTrue(vm.session.isDestroyed)
        XCTAssertEqual(vm.session.cellsPopped, 25)
    }

    @MainActor
    func testViewModel_08_BrassTapAndWalnutRollerFlowsCompleteCleanly() throws {
        let dir = try makeTempDirectory()
        let vm = NieNieViewModel(storageDirectory: dir, enableHardwareAudio: false)
        let brulee = try XCTUnwrap(NieNieCatalog.specimen(id: "creme_brulee_crust"))

        vm.selectSpecimen(brulee)
        XCTAssertEqual(vm.activeTool, .brassSpoon)
        for _ in 0..<12 {
            vm.triggerPrimaryAction()
            if vm.session.isDestroyed { break }
        }
        XCTAssertTrue(vm.session.isDestroyed)

        let salt = try XCTUnwrap(NieNieCatalog.specimen(id: "flaky_sea_salt"))
        vm.selectSpecimen(salt)
        XCTAssertEqual(vm.activeTool, .walnutRoller)
        for _ in 0..<12 {
            vm.triggerPrimaryAction()
            if vm.session.isDestroyed { break }
        }
        XCTAssertTrue(vm.session.isDestroyed)
        XCTAssertEqual(vm.totalCrushes, 2)
    }

    @MainActor
    func testViewModel_09_SelectingLockedProSpecimenRoutesToVaultPaywall() throws {
        let dir = try makeTempDirectory()
        let vm = NieNieViewModel(storageDirectory: dir, enableHardwareAudio: false)
        vm.setSheetHostMounted(true)

        let soap = try XCTUnwrap(NieNieCatalog.specimen(id: "lavender_artisan_soap"))
        vm.selectSpecimen(soap)

        XCTAssertEqual(vm.selectedSpecimen.id, "frozen_grape")
        XCTAssertEqual(vm.activeSheet, .vaultPaywall)
        XCTAssertEqual(vm.paywallTargetSpecimen?.id, "lavender_artisan_soap")
    }

    @MainActor
    func testViewModel_10_FiveSecondTrialPreviewAllowsLiveTactileInteraction() throws {
        let dir = try makeTempDirectory()
        let vm = NieNieViewModel(storageDirectory: dir, enableHardwareAudio: false)
        let soap = try XCTUnwrap(NieNieCatalog.specimen(id: "lavender_artisan_soap"))

        vm.startTrialPreview(for: soap)
        XCTAssertEqual(vm.selectedSpecimen.id, "lavender_artisan_soap")
        XCTAssertTrue(vm.isInTrialPreview)
        XCTAssertEqual(vm.trialSecondsRemaining ?? 0.0, 5.0, accuracy: 0.05)

        vm.triggerPrimaryAction()
        XCTAssertGreaterThan(vm.session.fractureProgress, 0.0)
    }

    @MainActor
    func testViewModel_11_FiveSecondTrialPreviewExpiresCleanlyToVaultPaywall() throws {
        let dir = try makeTempDirectory()
        let vm = NieNieViewModel(storageDirectory: dir, enableHardwareAudio: false)
        vm.setSheetHostMounted(true)
        let soap = try XCTUnwrap(NieNieCatalog.specimen(id: "lavender_artisan_soap"))

        vm.startTrialPreview(for: soap)
        // Step 5.2 seconds across 26 x 0.2s ticks
        for _ in 0..<26 {
            vm.stepSimulationTick(dt: 0.20)
        }

        XCTAssertTrue(vm.session.isTrialExpired)
        XCTAssertEqual(vm.activeSheet, .vaultPaywall)
        XCTAssertEqual(vm.paywallTargetSpecimen?.id, "lavender_artisan_soap")
    }

    @MainActor
    func testViewModel_12_GrantLocalTestEntitlementUnlocksSingleProSpecimenOnly() throws {
        let dir = try makeTempDirectory()
        let vm = NieNieViewModel(storageDirectory: dir, enableHardwareAudio: false)
        let soap = try XCTUnwrap(NieNieCatalog.specimen(id: "lavender_artisan_soap"))
        let chalk = try XCTUnwrap(NieNieCatalog.specimen(id: "gym_chalk_block"))

        XCTAssertFalse(vm.isSpecimenUnlocked(soap))
        vm.grantLocalTestEntitlement(productID: "com.kzg.nienie.item.lavender_artisan_soap")

        XCTAssertTrue(vm.isSpecimenUnlocked(soap))
        XCTAssertFalse(vm.isSpecimenUnlocked(chalk))
        XCTAssertEqual(vm.unlockedCount, 13)
    }

    @MainActor
    func testViewModel_13_GrantLocalTestEntitlementVaultAllUnlocksAll34Specimens() throws {
        let dir = try makeTempDirectory()
        let vm = NieNieViewModel(storageDirectory: dir, enableHardwareAudio: false)

        vm.grantLocalTestEntitlement(productID: NieNieCatalog.allAccessProductID)
        XCTAssertEqual(vm.unlockedCount, 34)
        for specimen in NieNieCatalog.specimens {
            XCTAssertTrue(vm.isSpecimenUnlocked(specimen))
        }
    }

    @MainActor
    func testViewModel_14_ResetCurrentSpecimenRestoresFreshState() throws {
        let dir = try makeTempDirectory()
        let vm = NieNieViewModel(storageDirectory: dir, enableHardwareAudio: false)
        vm.triggerPrimaryAction()
        XCTAssertGreaterThan(vm.session.stressFraction, 0.0)

        vm.resetCurrentSpecimen()
        XCTAssertEqual(vm.session.stressFraction, 0.0, accuracy: 0.0001)
        XCTAssertEqual(vm.session.fractureProgress, 0.0, accuracy: 0.0001)
        XCTAssertFalse(vm.session.isDestroyed)
    }

    @MainActor
    func testViewModel_15_SelectToolAndSelectStudioUpdateAndPersist() throws {
        let dir = try makeTempDirectory()
        let vm = NieNieViewModel(storageDirectory: dir, enableHardwareAudio: false)

        vm.selectTool(.brassSpoon)
        XCTAssertEqual(vm.activeTool, .brassSpoon)

        vm.selectStudio(.kyotoHinoki)
        XCTAssertEqual(vm.studio, .kyotoHinoki)
        XCTAssertEqual(vm.audioEngine.currentStudio, .kyotoHinoki)
        XCTAssertEqual(NieNiePersistence.loadPreferences(from: dir).studio, .kyotoHinoki)
    }

    @MainActor
    func testViewModel_16_SingleSheetRouterQueuesWhileUnmountedAndPresentsOnMount() throws {
        let dir = try makeTempDirectory()
        let vm = NieNieViewModel(storageDirectory: dir, enableHardwareAudio: false)

        // Unmounted host queues sheet without mutating activeSheet prematurely.
        vm.presentSheet(.specimenVault)
        XCTAssertNil(vm.activeSheet)

        vm.setSheetHostMounted(true)
        XCTAssertEqual(vm.activeSheet, .specimenVault)
    }

    @MainActor
    func testViewModel_17_SingleSheetRouterRespects120msPostDismissSettle() async throws {
        let dir = try makeTempDirectory()
        let vm = NieNieViewModel(storageDirectory: dir, enableHardwareAudio: false)
        vm.setSheetHostMounted(true)

        vm.presentSheet(.studioPicker)
        XCTAssertEqual(vm.activeSheet, .studioPicker)

        vm.dismissSheet()
        vm.handleSheetDidDismiss()
        XCTAssertNil(vm.activeSheet)

        // Immediately requesting another sheet queues cleanly until 120ms settle completes.
        vm.presentSheet(.historyJar)
        XCTAssertNil(vm.activeSheet)
        try await Task.sleep(nanoseconds: 240_000_000)
        XCTAssertEqual(vm.activeSheet, .historyJar)
    }

    @MainActor
    func testViewModel_18_PresentPaywallSetsTargetAndRoutesCleanly() throws {
        let dir = try makeTempDirectory()
        let vm = NieNieViewModel(storageDirectory: dir, enableHardwareAudio: false)
        vm.setSheetHostMounted(true)
        let foam = try XCTUnwrap(NieNieCatalog.specimen(id: "floral_dry_foam"))

        vm.presentPaywall(for: foam)
        XCTAssertEqual(vm.activeSheet, .vaultPaywall)
        XCTAssertEqual(vm.paywallTargetSpecimen?.id, "floral_dry_foam")

        vm.dismissSheet()
        XCTAssertNil(vm.activeSheet)
    }

    @MainActor
    func testViewModel_19_DeepLinkSpecimenRouteLoadsFreeSpecimen() throws {
        let dir = try makeTempDirectory()
        let vm = NieNieViewModel(storageDirectory: dir, enableHardwareAudio: false)
        vm.setSheetHostMounted(true)

        let url = try XCTUnwrap(URL(string: "nienie://specimen/crystal_ice_cube"))
        vm.handleDeepLink(url)
        XCTAssertEqual(vm.selectedSpecimen.id, "crystal_ice_cube")
    }

    @MainActor
    func testViewModel_20_DeepLinkLockedProSpecimenOpensPaywall() throws {
        let dir = try makeTempDirectory()
        let vm = NieNieViewModel(storageDirectory: dir, enableHardwareAudio: false)
        vm.setSheetHostMounted(true)

        let url = try XCTUnwrap(URL(string: "nienie://specimen/lavender_artisan_soap"))
        vm.handleDeepLink(url)
        XCTAssertEqual(vm.activeSheet, .vaultPaywall)
        XCTAssertEqual(vm.paywallTargetSpecimen?.id, "lavender_artisan_soap")
    }

    @MainActor
    func testViewModel_21_DeepLinkSheetRoutesVaultStudioSettingsAchievements() throws {
        let routes: [(String, ActiveNieNieSheet)] = [
            ("nienie://vault", .specimenVault),
            ("nienie://studio", .studioPicker),
            ("nienie://settings", .audioGraphicsSettings),
            ("nienie://achievements", .achievements),
            ("nienie://jar", .historyJar),
            ("nienie://changelog", .changelog)
        ]

        for (rawURL, expectedSheet) in routes {
            let dir = try makeTempDirectory()
            let vm = NieNieViewModel(storageDirectory: dir, enableHardwareAudio: false)
            vm.setSheetHostMounted(true)
            let url = try XCTUnwrap(URL(string: rawURL))
            vm.handleDeepLink(url)
            XCTAssertEqual(vm.activeSheet, expectedSheet, "Failed routing deep link \(rawURL)")
        }
    }

    @MainActor
    func testViewModel_22_LaunchArgumentsConfigureSpecimenToolStudioThemeLangMidProgress() throws {
        let dir = try makeTempDirectory()
        let vm = NieNieViewModel(storageDirectory: dir, enableHardwareAudio: false, isUITesting: true)
        vm.setSheetHostMounted(true)

        vm.handleLaunchArguments([
            "--uitest-no-audio",
            "--uitest-specimen=raw_honeycomb",
            "--uitest-tool=hinokiKnife",
            "--uitest-progress=mid",
            "--uitest-studio=kyotoHinoki",
            "--uitest-lang=en",
            "--uitest-theme=light"
        ])

        XCTAssertEqual(vm.selectedSpecimen.id, "raw_honeycomb")
        XCTAssertEqual(vm.activeTool, .hinokiKnife)
        XCTAssertEqual(vm.studio, .kyotoHinoki)
        XCTAssertEqual(vm.language, .en)
        XCTAssertEqual(vm.themeMode, .light)
        XCTAssertGreaterThan(vm.session.fractureProgress, 0.20)
        XCTAssertFalse(vm.session.isDestroyed)
    }

    @MainActor
    func testViewModel_23_LaunchArgumentsSeedHistoryAndUnlockAllInMemoryOnly() throws {
        let dir = try makeTempDirectory()
        let vm = NieNieViewModel(storageDirectory: dir, enableHardwareAudio: false, isUITesting: true)

        vm.handleLaunchArguments([
            "--uitest-seed-history",
            "--uitest-unlock-all",
            "--uitest-specimen=lavender_artisan_soap",
            "--uitest-tool=carvingBlade",
            "--uitest-progress=shattered"
        ])

        XCTAssertEqual(vm.selectedSpecimen.id, "lavender_artisan_soap")
        XCTAssertEqual(vm.unlockedCount, 34)
        XCTAssertGreaterThanOrEqual(vm.crushRecords.count, 6)
        XCTAssertTrue(vm.session.isDestroyed)
        // Must remain in-memory only during UI testing!
        XCTAssertTrue(try directoryContents(at: dir).isEmpty)
    }

    @MainActor
    func testViewModel_24_LaunchArgumentsSheetRoutingCoversSheets() throws {
        let pairs: [(String, ActiveNieNieSheet)] = [
            ("vault", .specimenVault),
            ("studio", .studioPicker),
            ("settings", .audioGraphicsSettings),
            ("summary", .crushSummary),
            ("export", .exportCard),
            ("jar", .historyJar),
            ("achievements", .achievements),
            ("paywall", .vaultPaywall),
            ("changelog", .changelog)
        ]

        for (flag, expectedSheet) in pairs {
            let dir = try makeTempDirectory()
            let vm = NieNieViewModel(storageDirectory: dir, enableHardwareAudio: false, isUITesting: true)
            vm.setSheetHostMounted(true)
            vm.handleLaunchArguments(["--uitest-seed-history", "--uitest-sheet=\(flag)"])
            XCTAssertEqual(vm.activeSheet, expectedSheet, "Failed routing --uitest-sheet=\(flag)")
        }
    }

    @MainActor
    func testViewModel_25_KeyboardPrimaryActionAndResetSpecimen() throws {
        let dir = try makeTempDirectory()
        let vm = NieNieViewModel(storageDirectory: dir, enableHardwareAudio: false)

        vm.handleKeyboardPrimaryAction()
        XCTAssertGreaterThan(vm.session.stressFraction, 0.0)

        vm.handleKeyboardResetSpecimen()
        XCTAssertEqual(vm.session.stressFraction, 0.0, accuracy: 0.0001)
    }

    @MainActor
    func testViewModel_26_KeyboardCycleToolCyclesSupportedTools() throws {
        let dir = try makeTempDirectory()
        let vm = NieNieViewModel(storageDirectory: dir, enableHardwareAudio: false)
        let supported = vm.selectedSpecimen.supportedTools
        XCTAssertGreaterThanOrEqual(supported.count, 3)

        let first = vm.activeTool
        vm.handleKeyboardCycleTool()
        let second = vm.activeTool
        XCTAssertNotEqual(first, second)
        XCTAssertTrue(supported.contains(second))

        for _ in 0..<(supported.count - 1) {
            vm.handleKeyboardCycleTool()
        }
        XCTAssertEqual(vm.activeTool, first)
    }

    @MainActor
    func testViewModel_27_KeyboardSelectStudioValidAndOutOfBounds() throws {
        let dir = try makeTempDirectory()
        let vm = NieNieViewModel(storageDirectory: dir, enableHardwareAudio: false)

        vm.handleKeyboardSelectStudio(index: 1)
        XCTAssertEqual(vm.studio, StudioEnvironment.allCases[1])
        vm.handleKeyboardSelectStudio(index: 3)
        XCTAssertEqual(vm.studio, StudioEnvironment.allCases[3])

        // Out-of-bounds indices must not crash or corrupt current studio.
        vm.handleKeyboardSelectStudio(index: -1)
        XCTAssertEqual(vm.studio, StudioEnvironment.allCases[3])
        vm.handleKeyboardSelectStudio(index: 99)
        XCTAssertEqual(vm.studio, StudioEnvironment.allCases[3])
    }

    @MainActor
    func testViewModel_28_SettingsMutationsPersistAcrossPreferencesAndAudio() throws {
        let dir = try makeTempDirectory()
        let vm = NieNieViewModel(storageDirectory: dir, enableHardwareAudio: false)

        vm.setQualityTier(.eco30)
        vm.setLanguage(.zhHans)
        vm.setThemeMode(.light)
        vm.setASMRVolume(0.75)
        vm.setRoomAmbienceVolume(0.25)
        vm.setBinauralWidth(0.85)
        vm.setEarProximityBoost(0.60)
        vm.setMixWithOtherAudio(false)
        vm.setAudioMuted(true)
        vm.setHapticsEnabled(false)
        vm.setSlowMoOnShatter(false)
        vm.setShowSpectrogram(false)

        XCTAssertEqual(vm.qualityTier, .eco30)
        XCTAssertEqual(vm.language, .zhHans)
        XCTAssertEqual(vm.themeMode, .light)
        XCTAssertEqual(vm.audioSettings.asmrVolume, 0.75, accuracy: 0.001)
        XCTAssertEqual(vm.audioSettings.roomAmbienceVolume, 0.25, accuracy: 0.001)
        XCTAssertEqual(vm.audioSettings.binauralWidth, 0.85, accuracy: 0.001)
        XCTAssertEqual(vm.audioSettings.earProximityBoost, 0.60, accuracy: 0.001)
        XCTAssertFalse(vm.audioSettings.mixWithOtherAudio)
        XCTAssertTrue(vm.audioSettings.muted)
        XCTAssertFalse(vm.hapticsEnabled)
        XCTAssertFalse(vm.slowMoOnShatter)
        XCTAssertFalse(vm.showSpectrogram)

        // Restore global haptics flag cleanly.
        vm.setHapticsEnabled(true)
    }

    @MainActor
    func testViewModel_29_ToggleFavoritePinDeleteAndInspectRecord() throws {
        let dir = try makeTempDirectory()
        let vm = NieNieViewModel(storageDirectory: dir, enableHardwareAudio: false)
        vm.setSheetHostMounted(true)

        vm.toggleFavoriteSpecimen("frozen_grape")
        XCTAssertTrue(vm.entitlements.favoriteSpecimenIDs.contains("frozen_grape"))

        for _ in 0..<12 {
            vm.triggerPrimaryAction()
            if vm.session.isDestroyed { break }
        }
        let rec = try XCTUnwrap(vm.latestRecord)

        vm.togglePinRecord(id: rec.id)
        XCTAssertTrue(try XCTUnwrap(vm.crushRecords.first(where: { $0.id == rec.id })).isPinnedFavorite)

        vm.inspectRecord(rec)
        XCTAssertEqual(vm.latestRecord?.id, rec.id)

        vm.deleteRecord(id: rec.id)
        XCTAssertTrue(vm.crushRecords.isEmpty)
    }

    @MainActor
    func testViewModel_30_ResetAllProgressPreservesPurchasedEntitlements() throws {
        let dir = try makeTempDirectory()
        let vm = NieNieViewModel(storageDirectory: dir, enableHardwareAudio: false)

        vm.grantLocalTestEntitlement(productID: "com.kzg.nienie.item.lavender_artisan_soap")
        for _ in 0..<12 {
            vm.triggerPrimaryAction()
            if vm.session.isDestroyed { break }
        }
        XCTAssertEqual(vm.totalCrushes, 1)

        vm.resetAllProgress(preservePurchases: true)
        XCTAssertEqual(vm.totalCrushes, 0)
        XCTAssertTrue(vm.crushRecords.isEmpty)
        let soap = try XCTUnwrap(NieNieCatalog.specimen(id: "lavender_artisan_soap"))
        XCTAssertTrue(vm.isSpecimenUnlocked(soap))
    }

    @MainActor
    func testViewModel_31_MakeSceneSnapshotReflectsSessionAndJarHexes() throws {
        let dir = try makeTempDirectory()
        let vm = NieNieViewModel(storageDirectory: dir, enableHardwareAudio: false)

        for _ in 0..<12 {
            vm.triggerPrimaryAction()
            if vm.session.isDestroyed { break }
        }

        let snap = vm.makeSceneSnapshot(isDarkTheme: true)
        XCTAssertEqual(snap.specimen.id, "frozen_grape")
        XCTAssertEqual(snap.studio, .midnightSlate)
        XCTAssertTrue(snap.isDarkTheme)
        XCTAssertTrue(snap.isDestroyed)
        XCTAssertEqual(snap.completedJarCount, 1)
        XCTAssertFalse(snap.jarSpecimenHexes.isEmpty)
    }

    @MainActor
    func testViewModel_32_HandleScenePhaseBackgroundPausesAndActiveResumes() throws {
        let dir = try makeTempDirectory()
        let vm = NieNieViewModel(storageDirectory: dir, enableHardwareAudio: false)

        vm.handleScenePhase(.background)
        XCTAssertTrue(vm.isScenePaused)

        vm.handleScenePhase(.active)
        XCTAssertFalse(vm.isScenePaused)
    }

    @MainActor
    func testViewModel_33_PreviewBinauralPulseAndDismissToastAndExports() throws {
        let dir = try makeTempDirectory()
        let vm = NieNieViewModel(storageDirectory: dir, enableHardwareAudio: false)
        vm.previewBinauralPulse()
        vm.toastBanner = "Unlocked"
        vm.dismissToast()
        XCTAssertNil(vm.toastBanner)

        XCTAssertEqual(vm.formattedAllAccessPrice(), "$4.99")
        let soap = try XCTUnwrap(NieNieCatalog.specimen(id: "lavender_artisan_soap"))
        XCTAssertEqual(vm.formattedPrice(for: soap), "$0.99")

        let journalMD = vm.exportJournalMarkdown()
        XCTAssertFalse(journalMD.isEmpty)
        let sessionMD = vm.exportSessionMarkdown()
        XCTAssertFalse(sessionMD.isEmpty)
    }

    @MainActor
    func testStoreManager_34_InitZeroNetworkAndFallbackFormattedPricesAndUnknownSKU() async {
        let manager = NieNieStoreManager()
        XCTAssertTrue(manager.productsByID.isEmpty)
        XCTAssertFalse(manager.isLoadingProducts)
        XCTAssertFalse(manager.isPurchasing)
        XCTAssertNil(manager.lastErrorMessage)

        XCTAssertEqual(manager.formattedPrice(for: "com.kzg.nienie.item.lavender_artisan_soap", fallbackUSD: 0.99), "$0.99")
        XCTAssertEqual(manager.formattedPrice(for: NieNieCatalog.allAccessProductID, fallbackUSD: 4.99), "$4.99")

        let outcome = await manager.purchase(productID: "com.kzg.nienie.unknown.product")
        if case .failed = outcome {
            XCTAssertNotNil(manager.lastErrorMessage)
        } else {
            XCTFail("Expected unknown SKU purchase to return .failed")
        }
        manager.stopTransactionListener()
    }

    @MainActor
    func testHaptics_35_SimulatorSafeAllTenFeedbackMethodsAndToggle() {
        let engine = NieNieHapticsEngine.shared
        let original = engine.isEnabled
        defer { engine.isEnabled = original }

        engine.isEnabled = true
        engine.warmUpIfSupported()
        engine.playStressTick(intensity: 0.45)
        engine.playStressTick(intensity: .nan)
        engine.playCrackSnap(hardness: 0.85)
        engine.playShatterBurst(intensity: 0.95)
        engine.playKnifeSliceGrain(resistance: 0.65)
        engine.playCarveCurlTick()
        engine.playBrassTap(hardness: 0.90)
        engine.playRollerRumbleTick(intensity: 0.60)
        engine.playBubblePop(pitchNorm: 0.55)
        engine.playUnlockChime()
        engine.playSelection()
        engine.pauseForBackground()

        engine.isEnabled = false
        engine.playSelection()
        XCTAssertFalse(engine.isEnabled)
    }

    func testWCAG_36_StudioObsidianDarkPrimaryAndSecondaryInksMeetAAAndAAA() {
        let p = NieNiePalette.studioObsidian
        let primaryCanvas = wcagContrastRatio(foreground: p.inkPrimary, background: p.canvas, canvasFallback: p.canvas, isDark: true)
        let primaryCard = wcagContrastRatio(foreground: p.inkPrimary, background: p.card, canvasFallback: p.canvas, isDark: true)
        let primaryElevated = wcagContrastRatio(foreground: p.inkPrimary, background: p.surfaceElevated, canvasFallback: p.canvas, isDark: true)
        let secondaryCanvas = wcagContrastRatio(foreground: p.inkSecondary, background: p.canvas, canvasFallback: p.canvas, isDark: true)
        let secondaryCard = wcagContrastRatio(foreground: p.inkSecondary, background: p.card, canvasFallback: p.canvas, isDark: true)
        let mutedCanvas = wcagContrastRatio(foreground: p.inkMuted, background: p.canvas, canvasFallback: p.canvas, isDark: true)
        let mutedCard = wcagContrastRatio(foreground: p.inkMuted, background: p.card, canvasFallback: p.canvas, isDark: true)

        XCTAssertGreaterThanOrEqual(primaryCanvas, 7.0)
        XCTAssertGreaterThanOrEqual(primaryCard, 7.0)
        XCTAssertGreaterThanOrEqual(primaryElevated, 7.0)
        XCTAssertGreaterThanOrEqual(secondaryCanvas, 4.5)
        XCTAssertGreaterThanOrEqual(secondaryCard, 4.5)
        XCTAssertGreaterThanOrEqual(mutedCanvas, 4.5)
        XCTAssertGreaterThanOrEqual(mutedCard, 4.5)
    }

    func testWCAG_37_StudioObsidianDarkSemanticTextAccentsMeetAA() {
        let p = NieNiePalette.studioObsidian
        let goldCard = wcagContrastRatio(foreground: p.accentGoldText, background: p.card, canvasFallback: p.canvas, isDark: true)
        let cyanCard = wcagContrastRatio(foreground: p.frostCyanText, background: p.card, canvasFallback: p.canvas, isDark: true)
        let jadeCard = wcagContrastRatio(foreground: p.mintJadeText, background: p.card, canvasFallback: p.canvas, isDark: true)
        let rubyCard = wcagContrastRatio(foreground: p.rubyCoral, background: p.card, canvasFallback: p.canvas, isDark: true)
        let goldCTA = wcagContrastRatio(foreground: p.accentGoldInk, background: p.accentGold, canvasFallback: p.canvas, isDark: true)

        XCTAssertGreaterThanOrEqual(goldCard, 4.5)
        XCTAssertGreaterThanOrEqual(cyanCard, 4.5)
        XCTAssertGreaterThanOrEqual(jadeCard, 4.5)
        XCTAssertGreaterThanOrEqual(rubyCard, 4.5)
        XCTAssertGreaterThanOrEqual(goldCTA, 4.5)
    }

    func testWCAG_38_CarraraAtelierLightPrimaryAndSecondaryInksMeetAAAndAAA() {
        let p = NieNiePalette.carraraAtelier
        let primaryCanvas = wcagContrastRatio(foreground: p.inkPrimary, background: p.canvas, canvasFallback: p.canvas, isDark: false)
        let primaryCard = wcagContrastRatio(foreground: p.inkPrimary, background: p.card, canvasFallback: p.canvas, isDark: false)
        let primaryElevated = wcagContrastRatio(foreground: p.inkPrimary, background: p.surfaceElevated, canvasFallback: p.canvas, isDark: false)
        let secondaryCanvas = wcagContrastRatio(foreground: p.inkSecondary, background: p.canvas, canvasFallback: p.canvas, isDark: false)
        let secondaryCard = wcagContrastRatio(foreground: p.inkSecondary, background: p.card, canvasFallback: p.canvas, isDark: false)
        let mutedCanvas = wcagContrastRatio(foreground: p.inkMuted, background: p.canvas, canvasFallback: p.canvas, isDark: false)
        let mutedCard = wcagContrastRatio(foreground: p.inkMuted, background: p.card, canvasFallback: p.canvas, isDark: false)

        XCTAssertGreaterThanOrEqual(primaryCanvas, 7.0)
        XCTAssertGreaterThanOrEqual(primaryCard, 7.0)
        XCTAssertGreaterThanOrEqual(primaryElevated, 7.0)
        XCTAssertGreaterThanOrEqual(secondaryCanvas, 4.5)
        XCTAssertGreaterThanOrEqual(secondaryCard, 4.5)
        XCTAssertGreaterThanOrEqual(mutedCanvas, 4.5)
        XCTAssertGreaterThanOrEqual(mutedCard, 4.5)
    }

    func testWCAG_39_CarraraAtelierLightSemanticTextAccentsMeetAA() {
        let p = NieNiePalette.carraraAtelier
        let goldCard = wcagContrastRatio(foreground: p.accentGoldText, background: p.card, canvasFallback: p.canvas, isDark: false)
        let cyanCard = wcagContrastRatio(foreground: p.frostCyanText, background: p.card, canvasFallback: p.canvas, isDark: false)
        let jadeCard = wcagContrastRatio(foreground: p.mintJadeText, background: p.card, canvasFallback: p.canvas, isDark: false)
        let rubyCard = wcagContrastRatio(foreground: p.rubyCoral, background: p.card, canvasFallback: p.canvas, isDark: false)
        let goldCTA = wcagContrastRatio(foreground: p.accentGoldInk, background: p.accentGold, canvasFallback: p.canvas, isDark: false)

        XCTAssertGreaterThanOrEqual(goldCard, 4.5)
        XCTAssertGreaterThanOrEqual(cyanCard, 4.5)
        XCTAssertGreaterThanOrEqual(jadeCard, 4.5)
        XCTAssertGreaterThanOrEqual(rubyCard, 4.5)
        XCTAssertGreaterThanOrEqual(goldCTA, 3.0)
    }

    func testWCAG_40_MeterWellInksMeetAAAContrastInBothThemes() {
        for palette in [NieNiePalette.studioObsidian, NieNiePalette.carraraAtelier] {
            let hero = wcagContrastRatio(
                foreground: palette.meterInk,
                background: palette.meterWellSurface,
                canvasFallback: palette.canvas,
                isDark: palette.isDark
            )
            let muted = wcagContrastRatio(
                foreground: palette.meterMuted,
                background: palette.meterWellSurface,
                canvasFallback: palette.canvas,
                isDark: palette.isDark
            )
            XCTAssertGreaterThanOrEqual(hero, 7.0)
            XCTAssertGreaterThanOrEqual(muted, 4.5)
        }
    }

    @MainActor
    func testCardRenderer_41_DarkZHProducesValid1080x1350PNG() throws {
        let record = makeSampleRecord(specimenID: "frozen_grape", tool: .pinchCrush, studio: .midnightSlate, tingleScore: 96, comboPeak: 21)
        let data = try XCTUnwrap(
            NieNieCardRenderer.renderSessionCardPNG(
                record: record,
                specimen: NieNieCatalog.defaultSpecimen,
                language: .zhHans,
                isDarkTheme: true
            )
        )
        XCTAssertGreaterThan(data.count, 5000)
        let dims = try XCTUnwrap(parsePNGDimensions(data))
        XCTAssertEqual(dims.width, 1080)
        XCTAssertEqual(dims.height, 1350)
    }

    @MainActor
    func testCardRenderer_42_DarkENProducesValid1080x1350PNG() throws {
        let ice = try XCTUnwrap(NieNieCatalog.specimen(id: "crystal_ice_cube"))
        let record = makeSampleRecord(specimenID: ice.id, tool: .brassSpoon, studio: .velvetBooth, tingleScore: 94, comboPeak: 15)
        let data = try XCTUnwrap(
            NieNieCardRenderer.renderSessionCardPNG(
                record: record,
                specimen: ice,
                language: .en,
                isDarkTheme: true
            )
        )
        let dims = try XCTUnwrap(parsePNGDimensions(data))
        XCTAssertEqual(dims.width, 1080)
        XCTAssertEqual(dims.height, 1350)
    }

    @MainActor
    func testCardRenderer_43_LightZHProducesValid1080x1350PNG() throws {
        let soap = try XCTUnwrap(NieNieCatalog.specimen(id: "lavender_artisan_soap"))
        let record = makeSampleRecord(specimenID: soap.id, tool: .carvingBlade, studio: .patisserieMarble, tingleScore: 92, comboPeak: 14)
        let data = try XCTUnwrap(
            NieNieCardRenderer.renderSessionCardPNG(
                record: record,
                specimen: soap,
                language: .zhHans,
                isDarkTheme: false
            )
        )
        let dims = try XCTUnwrap(parsePNGDimensions(data))
        XCTAssertEqual(dims.width, 1080)
        XCTAssertEqual(dims.height, 1350)
    }

    @MainActor
    func testCardRenderer_44_LightENProducesValid1080x1350PNG() throws {
        let honeycomb = try XCTUnwrap(NieNieCatalog.specimen(id: "raw_honeycomb"))
        let record = makeSampleRecord(specimenID: honeycomb.id, tool: .hinokiKnife, studio: .kyotoHinoki, tingleScore: 95, comboPeak: 16, slicesCompleted: 8)
        let data = try XCTUnwrap(
            NieNieCardRenderer.renderSessionCardPNG(
                record: record,
                specimen: honeycomb,
                language: .en,
                isDarkTheme: false
            )
        )
        let dims = try XCTUnwrap(parsePNGDimensions(data))
        XCTAssertEqual(dims.width, 1080)
        XCTAssertEqual(dims.height, 1350)
    }

    @MainActor
    func testCardRenderer_45_RenderSessionCardImageMatchesExactPixelSizeAndTransferable() throws {
        let foam = try XCTUnwrap(NieNieCatalog.specimen(id: "floral_dry_foam"))
        let record = makeSampleRecord(specimenID: foam.id, tool: .pinchCrush, studio: .midnightSlate, tingleScore: 98)
        let image = try XCTUnwrap(
            NieNieCardRenderer.renderSessionCardImage(
                record: record,
                specimen: foam,
                language: .en,
                isDarkTheme: true
            )
        )
        let cg = try XCTUnwrap(image.cgImage)
        XCTAssertEqual(cg.width, 1080)
        XCTAssertEqual(cg.height, 1350)

        let png = try XCTUnwrap(
            NieNieCardRenderer.renderSessionCardPNG(
                record: record,
                specimen: foam,
                language: .en,
                isDarkTheme: true
            )
        )
        let item = NieNieMonographPNGItem(data: png, filename: "nienie_monograph.png")
        XCTAssertEqual(item.filename, "nienie_monograph.png")
        XCTAssertEqual(item.data.count, png.count)
    }

    func testCardRenderer_46_RenderSingleSessionMarkdownContainsFrontmatterAndMetrics() throws {
        let grape = NieNieCatalog.defaultSpecimen
        let record = makeSampleRecord(specimenID: grape.id, tool: .pinchCrush, studio: .midnightSlate, tingleScore: 93, comboPeak: 19)

        let zhMD = NieNieCardRenderer.renderSingleSessionMarkdown(record: record, specimen: grape, language: .zhHans)
        let enMD = NieNieCardRenderer.renderSingleSessionMarkdown(record: record, specimen: grape, language: .en)

        XCTAssertTrue(zhMD.contains("---"))
        XCTAssertTrue(zhMD.contains(grape.nameZH))
        XCTAssertTrue(zhMD.contains("93"))

        XCTAssertTrue(enMD.contains("---"))
        XCTAssertTrue(enMD.contains(grape.nameEN))
        XCTAssertTrue(enMD.contains("93"))
    }

    func testCardRenderer_47_RenderJournalMarkdownHandlesPopulatedAndEmptyLists() {
        let emptyZH = NieNieCardRenderer.renderJournalMarkdown(records: [], language: .zhHans)
        let emptyEN = NieNieCardRenderer.renderJournalMarkdown(records: [], language: .en)
        XCTAssertFalse(emptyZH.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        XCTAssertFalse(emptyEN.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)

        let populated = NieNieCardRenderer.renderJournalMarkdown(
            records: [
                makeSampleRecord(specimenID: "frozen_grape", tingleScore: 95),
                makeSampleRecord(specimenID: "raw_honeycomb", tool: .hinokiKnife, studio: .kyotoHinoki, tingleScore: 91)
            ],
            language: .en
        )
        XCTAssertTrue(populated.contains("Frosted Emerald Grape"))
        XCTAssertTrue(populated.contains("Raw Golden Honeycomb"))
        XCTAssertTrue(populated.contains("95"))
    }

    func testLocalization_48_AllNamespacesReturnNonEmptyZHAndENStrings() {
        for lang in [NieNieLanguage.zhHans, NieNieLanguage.en] {
            XCTAssertFalse(NieNieL10n.Brand.appTitle(lang).isEmpty)
            XCTAssertFalse(NieNieL10n.Vault.title(lang).isEmpty)
            XCTAssertFalse(NieNieL10n.IAP.vaultPassTitle(lang).isEmpty)
            XCTAssertFalse(NieNieL10n.Acoustics.sectionTitle(lang).isEmpty)
            XCTAssertFalse(NieNieL10n.Settings.title(lang).isEmpty)
            XCTAssertFalse(NieNieL10n.Achievements.title(lang).isEmpty)
            XCTAssertFalse(NieNieL10n.Export.title(lang).isEmpty)
            XCTAssertFalse(NieNieL10n.Changelog.title(lang).isEmpty)
            for tool in TactileTool.allCases {
                XCTAssertFalse(NieNieL10n.Tools.toolTitle(for: tool.rawValue, lang).isEmpty)
            }
            for family in SpecimenFamily.allCases {
                XCTAssertFalse(NieNieL10n.Families.familyTitle(for: family.rawValue, lang).isEmpty)
            }
            for studio in StudioEnvironment.allCases {
                XCTAssertFalse(NieNieL10n.Studios.studioTitle(for: studio.rawValue, lang).isEmpty)
            }
            for achievement in NieNieAchievement.allCases {
                XCTAssertFalse(NieNieL10n.Achievements.title(for: achievement.rawValue, lang).isEmpty)
            }
        }
        XCTAssertEqual(NieNieLanguage.zhHans.toggled, .en)
        XCTAssertEqual(NieNieLanguage.en.toggled, .zhHans)
    }

    func testTheme_49_ResolvedPaletteMatchesLightDarkAndSystemColorSchemes() {
        XCTAssertEqual(NieNiePalette.resolved(mode: .dark, systemScheme: .light), .studioObsidian)
        XCTAssertEqual(NieNiePalette.resolved(mode: .light, systemScheme: .dark), .carraraAtelier)
        XCTAssertEqual(NieNiePalette.resolved(mode: .system, systemScheme: .dark), .studioObsidian)
        XCTAssertEqual(NieNiePalette.resolved(mode: .system, systemScheme: .light), .carraraAtelier)
        XCTAssertEqual(NieNieThemeMode.dark.preferredColorScheme, .dark)
        XCTAssertEqual(NieNieThemeMode.light.preferredColorScheme, .light)
        XCTAssertNil(NieNieThemeMode.system.preferredColorScheme)
    }

    @MainActor
    func testSceneController_50_AppliesAllFourStudiosAndAllSixToolRigs() {
        let controller = NieNieSceneController()
        let tools = TactileTool.allCases
        for (idx, studio) in StudioEnvironment.allCases.enumerated() {
            let tool = tools[idx % tools.count]
            let snapshot = NieNieSceneStateSnapshot(
                specimen: NieNieCatalog.defaultSpecimen,
                activeTool: tool,
                studio: studio,
                qualityTier: .eco30,
                isDarkTheme: idx % 2 == 0,
                stressFraction: 0.35,
                fractureProgress: 0.35,
                crackCount: 2,
                slicesCompleted: 0,
                shavingsCurled: 0,
                cellsPopped: 0,
                totalCells: 1,
                poppedMask: [false],
                isDestroyed: false,
                fingerX: 0.1,
                fingerY: -0.1,
                isInteracting: true,
                slowMoFactor: 1.0,
                burstCounter: idx,
                lastImpulseKindRaw: TactileImpulseEvent.Kind.microCrack.rawValue,
                lastImpulseIntensity: 0.65,
                completedJarCount: idx,
                jarSpecimenHexes: [0x5C9E62, 0xD4922A]
            )
            controller.apply(snapshot: snapshot)
            XCTAssertEqual(controller.currentSnapshot?.studio, studio)
            XCTAssertEqual(controller.currentSnapshot?.activeTool, tool)
        }
        controller.stopDisplayLink()
    }

    @MainActor
    func testSceneController_51_SpawnsDebrisOnShatterAndStepsPhysicsCleanly() throws {
        let controller = NieNieSceneController()
        let bubble = try XCTUnwrap(NieNieCatalog.specimen(id: "tactile_bubble_wrap"))
        let mid = NieNieSceneStateSnapshot(
            specimen: bubble,
            activeTool: .burstPop,
            studio: .velvetBooth,
            qualityTier: .eco30,
            isDarkTheme: true,
            stressFraction: 0.40,
            fractureProgress: 0.40,
            crackCount: 0,
            slicesCompleted: 0,
            shavingsCurled: 0,
            cellsPopped: 5,
            totalCells: 25,
            poppedMask: Array(repeating: true, count: 5) + Array(repeating: false, count: 20),
            isDestroyed: false,
            fingerX: -0.2,
            fingerY: 0.2,
            isInteracting: true,
            slowMoFactor: 1.0,
            burstCounter: 1,
            lastImpulseKindRaw: TactileImpulseEvent.Kind.cellPop.rawValue,
            lastImpulseIntensity: 0.75,
            completedJarCount: 2,
            jarSpecimenHexes: [0x5C9E62, 0xB8E2F2]
        )
        controller.apply(snapshot: mid)

        var shattered = mid
        shattered.isDestroyed = true
        shattered.stressFraction = 1.0
        shattered.fractureProgress = 1.0
        shattered.cellsPopped = 25
        shattered.poppedMask = Array(repeating: true, count: 25)
        shattered.slowMoFactor = 0.35
        shattered.burstCounter = 2
        shattered.lastImpulseKindRaw = TactileImpulseEvent.Kind.shatter.rawValue
        shattered.lastImpulseIntensity = 0.96
        controller.apply(snapshot: shattered)

        XCTAssertGreaterThan(controller.activeDebrisCount, 0)
        for _ in 0..<10 {
            controller.stepSimulation(dt: 1.0 / 60.0)
        }
        controller.stopDisplayLink()
    }

    @MainActor
    func testSceneController_52_CameraOrbitResetAndPausedGovernance() {
        let controller = NieNieSceneController()
        controller.orbitCamera(deltaYaw: 0.35, deltaPitch: 0.15)
        controller.stepSimulation(dt: 0.05)
        controller.resetCamera(animated: false)
        controller.applyPausedState(true)
        XCTAssertTrue(controller.isPaused)
        controller.applyPausedState(false)
        XCTAssertFalse(controller.isPaused)
        controller.detach()
    }

    // =========================================================================
    // MARK: - SECTION F: Wave 3 (R033-R092, v1.92) Photorealism, Binaural EQ,
    //                  Bilingual Vault Search & Endless Combo Flow (50 Tests)
    // =========================================================================

    func testWave3_01_All34ShortNamesENStrictlyAtMost12CharsZeroEllipsis() {
        let names = NieNieCatalog.specimens.map { $0.shortNameEN }
        XCTAssertEqual(Set(names).count, 34, "Every specimen shortNameEN must remain unique")
        for specimen in NieNieCatalog.specimens {
            let short = specimen.shortNameEN
            XCTAssertFalse(short.isEmpty, "\(specimen.id) shortNameEN must not be empty")
            XCTAssertLessThanOrEqual(
                short.count,
                12,
                "\(specimen.id) shortNameEN '\(short)' exceeds strict 12-char Wave 3 top-pill cap"
            )
            XCTAssertFalse(short.contains("..."), "\(specimen.id) shortNameEN must not contain ellipsis")
            XCTAssertFalse(short.contains("…"), "\(specimen.id) shortNameEN must not contain ellipsis character")
        }
    }

    func testWave3_02_All34ShortNamesZHStrictlyAtMost5CharsZeroEllipsis() {
        let names = NieNieCatalog.specimens.map { $0.shortNameZH }
        XCTAssertEqual(Set(names).count, 34, "Every specimen shortNameZH must remain unique")
        for specimen in NieNieCatalog.specimens {
            let short = specimen.shortNameZH
            XCTAssertFalse(short.isEmpty, "\(specimen.id) shortNameZH must not be empty")
            XCTAssertLessThanOrEqual(
                short.count,
                5,
                "\(specimen.id) shortNameZH '\(short)' exceeds strict 5-char Wave 3 top-pill cap"
            )
            XCTAssertFalse(short.contains("..."), "\(specimen.id) shortNameZH must not contain ellipsis")
            XCTAssertFalse(short.contains("…"), "\(specimen.id) shortNameZH must not contain ellipsis character")
        }
    }

    func testWave3_03_FlagshipSpecimensShortNamesFitCompactTopPill() throws {
        let flagshipIDs = [
            "frozen_grape",
            "crystal_ice_cube",
            "raw_honeycomb",
            "lavender_artisan_soap",
            "tactile_bubble_wrap",
            "floral_dry_foam"
        ]
        for id in flagshipIDs {
            let specimen = try XCTUnwrap(NieNieCatalog.specimen(id: id))
            XCTAssertLessThanOrEqual(specimen.shortNameEN.count, 12, "\(id) shortNameEN '\(specimen.shortNameEN)' > 12")
            XCTAssertLessThanOrEqual(specimen.shortNameZH.count, 5, "\(id) shortNameZH '\(specimen.shortNameZH)' > 5")
        }
        let honeycomb = try XCTUnwrap(NieNieCatalog.specimen(id: "raw_honeycomb"))
        XCTAssertEqual(honeycomb.shortNameEN, "Honeycomb")
    }

    func testWave3_04_DefaultChangelogIncludes192Through100NewestFirst() throws {
        let log = NieNieCatalog.defaultChangelog()
        let versions = log.map { $0.version }
        XCTAssertEqual(versions, ["2.92", "2.60", "2.28", "1.92", "1.72", "1.52", "1.32", "1.00"])
        XCTAssertEqual(try XCTUnwrap(log.first).version, "2.92")
        XCTAssertEqual(try XCTUnwrap(log.last).version, "1.00")
    }

    func testWave3_05_DefaultChangelogAllFiveEntriesHaveCompleteBilingualCopy() {
        let log = NieNieCatalog.defaultChangelog()
        XCTAssertGreaterThanOrEqual(log.count, 5)
        for entry in log {
            XCTAssertFalse(entry.version.isEmpty)
            XCTAssertEqual(entry.releaseDateISO.count, 10, "Expected YYYY-MM-DD date for \(entry.version)")
            XCTAssertFalse(entry.headlineZH.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            XCTAssertFalse(entry.headlineEN.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            XCTAssertGreaterThanOrEqual(entry.highlightsZH.count, 3)
            XCTAssertGreaterThanOrEqual(entry.highlightsEN.count, 3)
            XCTAssertTrue(entry.highlightsZH.allSatisfy { $0.trimmingCharacters(in: .whitespaces).isEmpty == false })
            XCTAssertTrue(entry.highlightsEN.allSatisfy { $0.trimmingCharacters(in: .whitespaces).isEmpty == false })
        }
    }

    func testWave3_06_SearchSpecimensEmptyAndWhitespaceQueriesReturnAll34() {
        let canonicalIDs = NieNieCatalog.specimens.map { $0.id }
        let emptyResult = NieNieCatalog.searchSpecimens(query: "")
        let whitespaceResult = NieNieCatalog.searchSpecimens(query: "   \t\n  ")
        XCTAssertEqual(emptyResult.map { $0.id }, canonicalIDs)
        XCTAssertEqual(whitespaceResult.map { $0.id }, canonicalIDs)
    }

    func testWave3_07_SearchSpecimensChineseQueryGrapeMatchesFrozenGrape() {
        let matches = NieNieCatalog.searchSpecimens(query: "葡萄")
        XCTAssertFalse(matches.isEmpty)
        XCTAssertTrue(matches.contains(where: { $0.id == "frozen_grape" }))
    }

    func testWave3_08_SearchSpecimensChineseQueryIceMatchesCrystalAndFrostSpecimens() {
        let matches = NieNieCatalog.searchSpecimens(query: "冰")
        XCTAssertGreaterThanOrEqual(matches.count, 4)
        XCTAssertTrue(matches.contains(where: { $0.id == "crystal_ice_cube" }))
        XCTAssertTrue(matches.contains(where: { $0.id == "frozen_grape" }))
    }

    func testWave3_09_SearchSpecimensChineseQuerySoapMatchesLavenderArtisanSoap() {
        let soapMatches = NieNieCatalog.searchSpecimens(query: "肥皂")
        XCTAssertTrue(soapMatches.contains(where: { $0.id == "lavender_artisan_soap" }))

        let fragrantMatches = NieNieCatalog.searchSpecimens(query: "香皂")
        XCTAssertTrue(fragrantMatches.contains(where: { $0.id == "lavender_artisan_soap" }))
    }

    func testWave3_10_SearchSpecimensChineseQueryHoneycombMatchesRawHoneycomb() {
        let matches = NieNieCatalog.searchSpecimens(query: "蜂巢")
        XCTAssertFalse(matches.isEmpty)
        XCTAssertTrue(matches.contains(where: { $0.id == "raw_honeycomb" }))
    }

    func testWave3_11_SearchSpecimensEnglishQueriesGrapeChalkSoapFoam() {
        XCTAssertTrue(NieNieCatalog.searchSpecimens(query: "grape").contains(where: { $0.id == "frozen_grape" }))
        XCTAssertTrue(NieNieCatalog.searchSpecimens(query: "chalk").contains(where: { $0.id == "gym_chalk_block" }))
        XCTAssertTrue(NieNieCatalog.searchSpecimens(query: "soap").contains(where: { $0.id == "lavender_artisan_soap" }))
        XCTAssertTrue(NieNieCatalog.searchSpecimens(query: "foam").contains(where: { $0.id == "floral_dry_foam" }))
    }

    func testWave3_12_SearchSpecimensIsCaseAndDiacriticInsensitive() {
        let upper = NieNieCatalog.searchSpecimens(query: "GRAPE").map { $0.id }
        let lower = NieNieCatalog.searchSpecimens(query: "grape").map { $0.id }
        XCTAssertEqual(upper, lower)
        XCTAssertTrue(upper.contains("frozen_grape"))

        let brulee = NieNieCatalog.searchSpecimens(query: "CREME BRULEE")
        XCTAssertTrue(brulee.contains(where: { $0.id == "creme_brulee_crust" }))

        let lavender = NieNieCatalog.searchSpecimens(query: "LaVeNdEr")
        XCTAssertTrue(lavender.contains(where: { $0.id == "lavender_artisan_soap" }))
    }

    func testWave3_13_SearchSpecimensFreeOnly12ProOnly22AndMutualExclusion() {
        let freeMatches = NieNieCatalog.searchSpecimens(query: "", freeOnly: true)
        XCTAssertEqual(freeMatches.count, 12)
        XCTAssertTrue(freeMatches.allSatisfy { $0.isFree })

        let proMatches = NieNieCatalog.searchSpecimens(query: "", proOnly: true)
        XCTAssertEqual(proMatches.count, 22)
        XCTAssertTrue(proMatches.allSatisfy { $0.isFree == false })

        let impossible = NieNieCatalog.searchSpecimens(query: "", freeOnly: true, proOnly: true)
        XCTAssertTrue(impossible.isEmpty)
    }

    func testWave3_14_SearchSpecimensFamilyFilterMatchesExactFamilyMembers() {
        var totalAcrossFamilies = 0
        for family in SpecimenFamily.allCases {
            let filtered = NieNieCatalog.searchSpecimens(query: "", family: family)
            let expected = NieNieCatalog.specimens(in: family)
            XCTAssertEqual(filtered.map { $0.id }, expected.map { $0.id })
            XCTAssertTrue(filtered.allSatisfy { $0.family == family })
            totalAcrossFamilies += filtered.count
        }
        XCTAssertEqual(totalAcrossFamilies, 34)
    }

    func testWave3_15_SearchSpecimensCombinedQueryFamilyAndFreeProFilters() {
        let proFoam = NieNieCatalog.searchSpecimens(query: "foam", family: .foamSlime, proOnly: true)
        XCTAssertTrue(proFoam.contains(where: { $0.id == "floral_dry_foam" }))
        XCTAssertTrue(proFoam.allSatisfy { $0.family == .foamSlime && $0.isFree == false })

        let freeFoam = NieNieCatalog.searchSpecimens(query: "floral", family: .foamSlime, freeOnly: true)
        XCTAssertTrue(freeFoam.isEmpty)

        let freeGrape = NieNieCatalog.searchSpecimens(query: "grape", family: .frostIce, freeOnly: true)
        XCTAssertTrue(freeGrape.contains(where: { $0.id == "frozen_grape" }))
    }

    func testWave3_16_SearchSpecimensNoMatchQueriesReturnEmptyArray() {
        XCTAssertTrue(NieNieCatalog.searchSpecimens(query: "zzzz_nonexistent_asmr_specimen_999").isEmpty)
        XCTAssertTrue(NieNieCatalog.searchSpecimens(query: "不存在的神秘标本").isEmpty)
    }

    func testWave3_17_BinauralEQPresetAllFourCasesHaveCompleteBilingualMetadata() throws {
        let presets = BinauralEQPreset.allCases
        XCTAssertEqual(presets, [.standardMacro, .ultraCloseWhisper, .subZeroCrisp, .deepRelaxBass])
        XCTAssertEqual(Set(presets.map { $0.id }).count, 4)

        let encoder = JSONEncoder()
        let decoder = JSONDecoder()
        for preset in presets {
            XCTAssertFalse(preset.titleEN.isEmpty)
            XCTAssertFalse(preset.titleZH.isEmpty)
            XCTAssertFalse(preset.subtitleEN.isEmpty)
            XCTAssertFalse(preset.subtitleZH.isEmpty)
            XCTAssertFalse(preset.systemImage.isEmpty)
            XCTAssertEqual(preset.title(isChinese: true), preset.titleZH)
            XCTAssertEqual(preset.title(isChinese: false), preset.titleEN)
            XCTAssertEqual(preset.subtitle(isChinese: true), preset.subtitleZH)
            XCTAssertEqual(preset.subtitle(isChinese: false), preset.subtitleEN)

            let encoded = try encoder.encode(preset)
            let decoded = try decoder.decode(BinauralEQPreset.self, from: encoded)
            XCTAssertEqual(decoded, preset)
        }
    }

    func testWave3_18_BinauralEngineDefaultEQPresetAndSetEQPresetCyclesAllFour() {
        let engine = BinauralASMREngine(autoStart: false, allowHardwareOutput: false)
        XCTAssertEqual(engine.currentEQPreset, .standardMacro)

        for preset in BinauralEQPreset.allCases {
            engine.setEQPreset(preset)
            XCTAssertEqual(engine.currentEQPreset, preset)
        }
    }

    func testWave3_19_OfflineSynthesisFiniteNonSilentAcrossAllFourEQPresets() {
        for preset in BinauralEQPreset.allCases {
            let settings = NieNieAudioSettings(
                asmrVolume: 0.95,
                roomAmbienceVolume: 0.0,
                binauralWidth: 0.92,
                earProximityBoost: 0.72,
                mixWithOtherAudio: true,
                muted: false
            )
            let engine = BinauralASMREngine(
                initialStudio: .midnightSlate,
                initialSettings: settings,
                autoStart: false,
                allowHardwareOutput: false
            )
            engine.setEQPreset(preset)
            XCTAssertEqual(engine.currentEQPreset, preset)

            let impulse = TactileImpulseEvent(
                kind: .shatter,
                intensity: 0.92,
                pan: 0.0,
                pitchOffset: 0.0,
                shardSpawnCount: 16,
                dustBurstCount: 12
            )
            engine.triggerEvent(impulse, profile: .crystalIce, hardness: 0.92, wetness: 0.45)
            let rendered = engine.renderOfflineFrames(2048)

            XCTAssertEqual(rendered.left.count, 2048)
            XCTAssertEqual(rendered.right.count, 2048)
            XCTAssertTrue(allFinite(rendered.left), "Non-finite left sample in EQ \(preset.rawValue)")
            XCTAssertTrue(allFinite(rendered.right), "Non-finite right sample in EQ \(preset.rawValue)")
            XCTAssertGreaterThan(rms(rendered.left), 0.0005, "Silent left channel in EQ \(preset.rawValue)")
            XCTAssertGreaterThan(rms(rendered.right), 0.0005, "Silent right channel in EQ \(preset.rawValue)")
            XCTAssertLessThanOrEqual(maxAbs(rendered.left), 1.0)
            XCTAssertLessThanOrEqual(maxAbs(rendered.right), 1.0)
        }
    }

    func testWave3_20_UltraCloseWhisperEQPreservesStrongStereoSeparation() {
        let settings = NieNieAudioSettings(
            asmrVolume: 0.95,
            roomAmbienceVolume: 0.0,
            binauralWidth: 1.0,
            earProximityBoost: 0.80,
            mixWithOtherAudio: true,
            muted: false
        )

        let leftEngine = BinauralASMREngine(initialSettings: settings, autoStart: false, allowHardwareOutput: false)
        leftEngine.setEQPreset(.ultraCloseWhisper)
        leftEngine.triggerEvent(
            TactileImpulseEvent(kind: .brassTap, intensity: 0.90, pan: -1.0, shardSpawnCount: 4, dustBurstCount: 4),
            profile: .sugarGlass,
            hardness: 0.85,
            wetness: 0.35
        )
        let leftOut = leftEngine.renderOfflineFrames(2048)
        XCTAssertTrue(allFinite(leftOut.left) && allFinite(leftOut.right))
        XCTAssertGreaterThan(rms(leftOut.left), rms(leftOut.right) * 1.25)

        let rightEngine = BinauralASMREngine(initialSettings: settings, autoStart: false, allowHardwareOutput: false)
        rightEngine.setEQPreset(.ultraCloseWhisper)
        rightEngine.triggerEvent(
            TactileImpulseEvent(kind: .brassTap, intensity: 0.90, pan: 1.0, shardSpawnCount: 4, dustBurstCount: 4),
            profile: .sugarGlass,
            hardness: 0.85,
            wetness: 0.35
        )
        let rightOut = rightEngine.renderOfflineFrames(2048)
        XCTAssertTrue(allFinite(rightOut.left) && allFinite(rightOut.right))
        XCTAssertGreaterThan(rms(rightOut.right), rms(rightOut.left) * 1.25)
    }

    func testWave3_21_SubZeroCrispAndDeepRelaxBassEQProduceDistinctShapedWaveforms() {
        let settings = NieNieAudioSettings(
            asmrVolume: 0.95,
            roomAmbienceVolume: 0.0,
            binauralWidth: 0.90,
            earProximityBoost: 0.70,
            mixWithOtherAudio: true,
            muted: false
        )
        let event = TactileImpulseEvent(kind: .majorCrack, intensity: 0.90, pan: 0.0, shardSpawnCount: 8, dustBurstCount: 8)

        let crispEngine = BinauralASMREngine(initialSettings: settings, autoStart: false, allowHardwareOutput: false)
        crispEngine.setEQPreset(.subZeroCrisp)
        crispEngine.triggerEvent(event, profile: .crystalIce, hardness: 0.92, wetness: 0.45)
        let crispOut = crispEngine.renderOfflineFrames(2048)

        let bassEngine = BinauralASMREngine(initialSettings: settings, autoStart: false, allowHardwareOutput: false)
        bassEngine.setEQPreset(.deepRelaxBass)
        bassEngine.triggerEvent(event, profile: .crystalIce, hardness: 0.92, wetness: 0.45)
        let bassOut = bassEngine.renderOfflineFrames(2048)

        XCTAssertTrue(allFinite(crispOut.left) && allFinite(bassOut.left))
        XCTAssertGreaterThan(rms(crispOut.left), 0.0005)
        XCTAssertGreaterThan(rms(bassOut.left), 0.0005)

        var maxDelta: Float = 0.0
        for idx in 0..<2048 {
            let delta = abs(crispOut.left[idx] - bassOut.left[idx])
            if delta > maxDelta {
                maxDelta = delta
            }
        }
        XCTAssertGreaterThan(maxDelta, 0.001, "Sub-Zero Crisp and Deep Velvet EQ curves must shape the waveform differently")
    }

    func testWave3_22_TriggerDemoSpectrogramPulsePopulatesNonZeroLRAnd24BandsOffline() {
        let engine = BinauralASMREngine(autoStart: false, allowHardwareOutput: false)
        engine.triggerDemoSpectrogramPulse(profile: .frozenFruit, pan: -0.25)
        let snapshot = engine.currentSpectrumSnapshot()

        XCTAssertFalse(snapshot.isMuted)
        XCTAssertEqual(snapshot.bands.count, 24)
        XCTAssertGreaterThan(snapshot.leftLevel, 0.001)
        XCTAssertGreaterThan(snapshot.rightLevel, 0.001)
        XCTAssertTrue(snapshot.bands.allSatisfy { $0.isFinite && (0.0...1.0).contains($0) })
        XCTAssertTrue(snapshot.bands.contains(where: { $0 > 0.001 }))
        XCTAssertGreaterThan(snapshot.peakFrequencyHz, 0.0)
    }

    func testWave3_23_TriggerDemoSpectrogramPulseRespectsLeftRightPanBias() {
        let settings = NieNieAudioSettings(
            asmrVolume: 0.95,
            roomAmbienceVolume: 0.0,
            binauralWidth: 1.0,
            earProximityBoost: 0.75,
            mixWithOtherAudio: true,
            muted: false
        )
        let leftEngine = BinauralASMREngine(initialSettings: settings, autoStart: false, allowHardwareOutput: false)
        leftEngine.triggerDemoSpectrogramPulse(profile: .crystalIce, pan: -0.92)
        let leftSnap = leftEngine.currentSpectrumSnapshot()
        XCTAssertGreaterThan(leftSnap.leftLevel, leftSnap.rightLevel)

        let rightEngine = BinauralASMREngine(initialSettings: settings, autoStart: false, allowHardwareOutput: false)
        rightEngine.triggerDemoSpectrogramPulse(profile: .crystalIce, pan: 0.92)
        let rightSnap = rightEngine.currentSpectrumSnapshot()
        XCTAssertGreaterThan(rightSnap.rightLevel, rightSnap.leftLevel)
    }

    func testWave3_24_TriggerDemoSpectrogramPulseAll12ProfilesProduceValidSpectrum() {
        for profile in AcousticProfile.allCases {
            let engine = BinauralASMREngine(autoStart: false, allowHardwareOutput: false)
            engine.triggerDemoSpectrogramPulse(profile: profile, pan: 0.15)
            let snap = engine.currentSpectrumSnapshot()
            XCTAssertEqual(snap.bands.count, 24)
            XCTAssertTrue(snap.bands.allSatisfy { $0.isFinite && (0.0...1.0).contains($0) })
            XCTAssertGreaterThan(snap.leftLevel + snap.rightLevel, 0.001, "Demo pulse silent for \(profile.rawValue)")
            XCTAssertTrue(snap.bands.contains(where: { $0 > 0.001 }), "Demo bands flat for \(profile.rawValue)")
        }
    }

    func testWave3_25_TriggerDemoSpectrogramPulseRespectsMutedState() {
        let engine = BinauralASMREngine(autoStart: false, allowHardwareOutput: false)
        engine.setMuted(true)
        engine.triggerDemoSpectrogramPulse(profile: .sugarGlass, pan: 0.0)
        let snap = engine.currentSpectrumSnapshot()

        XCTAssertTrue(snap.isMuted)
        XCTAssertEqual(snap.leftLevel, 0.0, accuracy: 0.000001)
        XCTAssertEqual(snap.rightLevel, 0.0, accuracy: 0.000001)
        XCTAssertTrue(snap.bands.allSatisfy { $0 == 0.0 })
    }

    func testWave3_26_FreshContinuationStateCarriesComboAndResetsFractureMetrics() throws {
        let honeycomb = try XCTUnwrap(NieNieCatalog.specimen(id: "raw_honeycomb"))
        let next = TactilePhysicsEngine.freshContinuationState(
            for: honeycomb,
            tool: .hinokiKnife,
            carryingCombo: 27
        )

        XCTAssertEqual(next.specimenID, "raw_honeycomb")
        XCTAssertEqual(next.activeTool, .hinokiKnife)
        XCTAssertEqual(next.comboCount, 27)
        XCTAssertEqual(next.stressFraction, 0.0, accuracy: 0.0001)
        XCTAssertEqual(next.fractureProgress, 0.0, accuracy: 0.0001)
        XCTAssertEqual(next.crackCount, 0)
        XCTAssertEqual(next.slicesCompleted, 0)
        XCTAssertEqual(next.shavingsCurled, 0)
        XCTAssertEqual(next.cellsPopped, 0)
        XCTAssertFalse(next.isDestroyed)
        XCTAssertEqual(next.slowMoRemainingSeconds, 0.0, accuracy: 0.0001)
        XCTAssertEqual(next.tingleScore, 0)
        XCTAssertEqual(next.poppedMask.count, honeycomb.popCellCount)
        XCTAssertTrue(next.poppedMask.allSatisfy { $0 == false })
    }

    func testWave3_27_FreshContinuationStateClampsNegativeComboToZero() {
        let grape = NieNieCatalog.defaultSpecimen
        let negSmall = TactilePhysicsEngine.freshContinuationState(for: grape, tool: .pinchCrush, carryingCombo: -42)
        let negMin = TactilePhysicsEngine.freshContinuationState(for: grape, tool: .pinchCrush, carryingCombo: Int.min)
        XCTAssertEqual(negSmall.comboCount, 0)
        XCTAssertEqual(negMin.comboCount, 0)
    }

    func testWave3_28_FreshContinuationStateClampsExcessiveComboTo999() {
        let grape = NieNieCatalog.defaultSpecimen
        let exactCap = TactilePhysicsEngine.freshContinuationState(for: grape, tool: .pinchCrush, carryingCombo: 999)
        let overCap = TactilePhysicsEngine.freshContinuationState(for: grape, tool: .pinchCrush, carryingCombo: 1500)
        let maxInt = TactilePhysicsEngine.freshContinuationState(for: grape, tool: .pinchCrush, carryingCombo: Int.max)
        XCTAssertEqual(exactCap.comboCount, 999)
        XCTAssertEqual(overCap.comboCount, 999)
        XCTAssertEqual(maxInt.comboCount, 999)
    }

    func testWave3_29_FreshContinuationStateChainsCombosAcrossConsecutiveCrushes() {
        let grape = NieNieCatalog.defaultSpecimen
        var first = TactileSessionState.fresh(for: grape, tool: .pinchCrush)
        for _ in 0..<20 {
            let res = TactilePhysicsEngine.applyPinchForce(state: first, pressureDelta: 0.18, fingerX: 0.0, fingerY: 0.0, specimen: grape)
            first = res.state
            if first.isDestroyed { break }
        }
        XCTAssertTrue(first.isDestroyed)
        let comboAfterFirst = first.comboCount
        XCTAssertGreaterThan(comboAfterFirst, 0)

        var second = TactilePhysicsEngine.freshContinuationState(
            for: grape,
            tool: .pinchCrush,
            carryingCombo: comboAfterFirst
        )
        XCTAssertEqual(second.comboCount, comboAfterFirst)
        XCTAssertFalse(second.isDestroyed)

        for _ in 0..<20 {
            let res = TactilePhysicsEngine.applyPinchForce(state: second, pressureDelta: 0.18, fingerX: 0.2, fingerY: 0.0, specimen: grape)
            second = res.state
            if second.isDestroyed { break }
        }
        XCTAssertTrue(second.isDestroyed)
        XCTAssertGreaterThan(second.comboCount, comboAfterFirst)
    }

    func testWave3_30_FreshContinuationStateResetsBubbleWrap25CellsWhileKeepingCombo() throws {
        let bubble = try XCTUnwrap(NieNieCatalog.specimen(id: "tactile_bubble_wrap"))
        let continued = TactilePhysicsEngine.freshContinuationState(
            for: bubble,
            tool: .burstPop,
            carryingCombo: 35
        )
        XCTAssertEqual(continued.comboCount, 35)
        XCTAssertEqual(continued.totalCells, 25)
        XCTAssertEqual(continued.cellsPopped, 0)
        XCTAssertEqual(continued.poppedMask.count, 25)
        XCTAssertTrue(continued.poppedMask.allSatisfy { $0 == false })
        XCTAssertFalse(continued.isDestroyed)
    }

    func testWave3_31_MakeSpecimenInnerMaterialAll34SpecimensValidPBRAndBoundedLRU() {
        ProceduralASMRTextures.clearCache()
        for specimen in NieNieCatalog.specimens {
            let mat = ProceduralASMRTextures.makeSpecimenInnerMaterial(for: specimen, quality: 0)
            XCTAssertEqual(mat.lightingModel, .physicallyBased, "Inner material for \(specimen.id) must be PBR")
            XCTAssertNotNil(mat.diffuse.contents as? UIImage, "Missing inner diffuse for \(specimen.id)")
            XCTAssertNotNil(mat.normal.contents as? UIImage, "Missing inner normal for \(specimen.id)")
            XCTAssertNotNil(mat.roughness.contents as? UIImage, "Missing inner roughness for \(specimen.id)")
            XCTAssertTrue((0.08...0.32).contains(mat.normal.intensity), "Inner normal intensity out of bounds for \(specimen.id)")
            XCTAssertEqual(mat.emission.intensity, 0.0, accuracy: 0.0001)
            XCTAssertLessThanOrEqual(ProceduralASMRTextures.cachedTextureSetCount(), 16)
            XCTAssertLessThan(ProceduralASMRTextures.estimatedCacheMemoryMB(), 42.0)
        }
        XCTAssertLessThanOrEqual(ProceduralASMRTextures.cachedTextureSetCount(), 16)
        XCTAssertLessThan(ProceduralASMRTextures.estimatedCacheMemoryMB(), 42.0)
        ProceduralASMRTextures.clearCache()
    }

    func testWave3_32_MakeSpecimenInnerMaterialQuality1StaysStrictlyUnder16And42MB() {
        ProceduralASMRTextures.clearCache()
        for specimen in NieNieCatalog.specimens.prefix(20) {
            let mat = ProceduralASMRTextures.makeSpecimenInnerMaterial(for: specimen, quality: 1)
            XCTAssertEqual(mat.lightingModel, .physicallyBased)
            XCTAssertLessThanOrEqual(ProceduralASMRTextures.cachedTextureSetCount(), 16)
            XCTAssertLessThan(ProceduralASMRTextures.estimatedCacheMemoryMB(), 42.0)
        }
        XCTAssertEqual(ProceduralASMRTextures.cachedTextureSetCount(), 16)
        XCTAssertLessThan(ProceduralASMRTextures.estimatedCacheMemoryMB(), 42.0)
        ProceduralASMRTextures.clearCache()
    }

    func testWave3_33_MakeSpecimenInnerMaterialCachesDeterministicallyOnRepeatCall() {
        ProceduralASMRTextures.clearCache()
        let grape = NieNieCatalog.defaultSpecimen
        _ = ProceduralASMRTextures.makeSpecimenInnerMaterial(for: grape, quality: 0)
        XCTAssertEqual(ProceduralASMRTextures.cachedTextureSetCount(), 1)
        _ = ProceduralASMRTextures.makeSpecimenInnerMaterial(for: grape, quality: 0)
        XCTAssertEqual(ProceduralASMRTextures.cachedTextureSetCount(), 1)
        ProceduralASMRTextures.clearCache()
    }

    func testWave3_34_CrystalIceAndBubbleWrapExposeTranslucentOpticalProperties() throws {
        ProceduralASMRTextures.clearCache()
        let ice = try XCTUnwrap(NieNieCatalog.specimen(id: "crystal_ice_cube"))
        let iceMat = ProceduralASMRTextures.makeSpecimenMaterial(for: ice, crackIntensity: 0.55, quality: 0)
        XCTAssertLessThan(iceMat.transparency, 0.60)
        XCTAssertFalse(iceMat.writesToDepthBuffer)
        XCTAssertGreaterThanOrEqual(iceMat.fresnelExponent, 2.5)
        XCTAssertEqual(iceMat.emission.intensity, 0.0, accuracy: 0.0001)

        let bubble = try XCTUnwrap(NieNieCatalog.specimen(id: "tactile_bubble_wrap"))
        let bubbleMat = ProceduralASMRTextures.makeSpecimenMaterial(for: bubble, crackIntensity: 0.0, quality: 0)
        XCTAssertLessThan(bubbleMat.transparency, 0.85)

        let grapeMat = ProceduralASMRTextures.makeSpecimenMaterial(for: NieNieCatalog.defaultSpecimen, crackIntensity: 0.35, quality: 0)
        XCTAssertEqual(grapeMat.emission.intensity, 0.0, accuracy: 0.0001)
        ProceduralASMRTextures.clearCache()
    }

    func testWave3_35_StudioSurfaceMaterialsAllFourGroundedAndBoundedLRU() {
        ProceduralASMRTextures.clearCache()
        for studio in StudioEnvironment.allCases {
            let mat = ProceduralASMRTextures.makeStudioSurfaceMaterial(for: studio, quality: 1)
            XCTAssertEqual(mat.lightingModel, .physicallyBased)
            XCTAssertNotNil(mat.diffuse.contents as? UIImage)
            XCTAssertNotNil(mat.normal.contents as? UIImage)
            XCTAssertNotNil(mat.roughness.contents as? UIImage)
            XCTAssertTrue((0.08...0.32).contains(mat.normal.intensity))
        }
        XCTAssertEqual(ProceduralASMRTextures.cachedTextureSetCount(), 4)
        XCTAssertLessThan(ProceduralASMRTextures.estimatedCacheMemoryMB(), 42.0)
        ProceduralASMRTextures.clearCache()
    }

    @MainActor
    func testWave3_36_ViewModelSetEQPresetUpdatesStateAudioEngineAndLiveSpectrum() throws {
        let dir = try makeTempDirectory()
        let vm = NieNieViewModel(storageDirectory: dir, enableHardwareAudio: false)
        XCTAssertEqual(vm.eqPreset, .standardMacro)
        XCTAssertEqual(vm.audioEngine.currentEQPreset, .standardMacro)

        for preset in BinauralEQPreset.allCases {
            vm.setEQPreset(preset)
            XCTAssertEqual(vm.eqPreset, preset)
            XCTAssertEqual(vm.audioEngine.currentEQPreset, preset)
            XCTAssertEqual(vm.spectrum.bands.count, 24)
            let hasEnergy = vm.spectrum.leftLevel > 0.001
                || vm.spectrum.rightLevel > 0.001
                || vm.spectrum.bands.contains(where: { $0 > 0.001 })
            XCTAssertTrue(hasEnergy, "Expected live spectrum pulse on EQ preset switch to \(preset.rawValue)")
        }
    }

    @MainActor
    func testWave3_37_ViewModelSetEndlessFlowEnabledTogglesCleanly() throws {
        let dir = try makeTempDirectory()
        let vm = NieNieViewModel(storageDirectory: dir, enableHardwareAudio: false)
        XCTAssertFalse(vm.endlessFlowEnabled)

        vm.setEndlessFlowEnabled(true)
        XCTAssertTrue(vm.endlessFlowEnabled)

        vm.setEndlessFlowEnabled(false)
        XCTAssertFalse(vm.endlessFlowEnabled)
    }

    @MainActor
    func testWave3_38_ViewModelResetWithComboCarryPreservesComboAndUnbreaksSpecimen() throws {
        let dir = try makeTempDirectory()
        let vm = NieNieViewModel(storageDirectory: dir, enableHardwareAudio: false)

        for _ in 0..<14 {
            vm.triggerPrimaryAction()
            if vm.session.isDestroyed { break }
        }
        XCTAssertTrue(vm.session.isDestroyed)
        let carried = vm.session.comboCount
        XCTAssertGreaterThan(carried, 0)

        vm.resetWithComboCarry()
        XCTAssertFalse(vm.session.isDestroyed)
        XCTAssertEqual(vm.session.stressFraction, 0.0, accuracy: 0.0001)
        XCTAssertEqual(vm.session.fractureProgress, 0.0, accuracy: 0.0001)
        XCTAssertEqual(vm.session.crackCount, 0)
        XCTAssertEqual(vm.session.comboCount, carried)
    }

    @MainActor
    func testWave3_39_ViewModelEndlessFlowTriggerPrimaryActionRespawnsWithComboCarry() throws {
        let dir = try makeTempDirectory()
        let vm = NieNieViewModel(storageDirectory: dir, enableHardwareAudio: false)
        vm.setEndlessFlowEnabled(true)

        for _ in 0..<14 {
            vm.triggerPrimaryAction()
            if vm.session.isDestroyed { break }
        }
        XCTAssertTrue(vm.session.isDestroyed)
        XCTAssertEqual(vm.totalCrushes, 1)
        let comboBeforeRespawn = vm.session.comboCount
        XCTAssertGreaterThan(comboBeforeRespawn, 0)

        // Pressing primary action while destroyed in Endless Flow seamlessly respawns carrying combo.
        vm.triggerPrimaryAction()
        XCTAssertFalse(vm.session.isDestroyed)
        XCTAssertEqual(vm.session.comboCount, comboBeforeRespawn)
        XCTAssertEqual(vm.session.stressFraction, 0.0, accuracy: 0.0001)
    }

    @MainActor
    func testWave3_40_ViewModelOpeningSettingsPopulatesLiveNonZeroSpectrogram() throws {
        let dir = try makeTempDirectory()
        let vm = NieNieViewModel(storageDirectory: dir, enableHardwareAudio: false)
        vm.setSheetHostMounted(true)

        XCTAssertEqual(vm.spectrum.leftLevel, 0.0, accuracy: 0.0001)
        XCTAssertEqual(vm.spectrum.rightLevel, 0.0, accuracy: 0.0001)

        vm.presentSheet(.audioGraphicsSettings)
        XCTAssertEqual(vm.activeSheet, .audioGraphicsSettings)
        XCTAssertEqual(vm.spectrum.bands.count, 24)
        XCTAssertGreaterThan(vm.spectrum.leftLevel, 0.001)
        XCTAssertGreaterThan(vm.spectrum.rightLevel, 0.001)
        XCTAssertTrue(vm.spectrum.bands.contains(where: { $0 > 0.001 }))
        XCTAssertFalse(vm.isAudioRunning)
    }

    @MainActor
    func testWave3_41_ViewModelOpeningSettingsWhileMutedKeepsSpectrogramSilent() throws {
        let dir = try makeTempDirectory()
        let vm = NieNieViewModel(storageDirectory: dir, enableHardwareAudio: false)
        vm.setAudioMuted(true)
        vm.setSheetHostMounted(true)

        vm.presentSheet(.audioGraphicsSettings)
        XCTAssertEqual(vm.activeSheet, .audioGraphicsSettings)
        XCTAssertTrue(vm.spectrum.isMuted)
        XCTAssertEqual(vm.spectrum.leftLevel, 0.0, accuracy: 0.0001)
        XCTAssertEqual(vm.spectrum.rightLevel, 0.0, accuracy: 0.0001)
    }

    @MainActor
    func testWave3_42_ViewModelLaunchArgsVaultFilterProAndEQSubZeroCrisp() throws {
        let dir = try makeTempDirectory()
        let vm = NieNieViewModel(storageDirectory: dir, enableHardwareAudio: false, isUITesting: true)
        vm.setSheetHostMounted(true)

        vm.handleLaunchArguments([
            "--uitest-no-audio",
            "--uitest-sheet=vault",
            "--uitest-vault-filter=pro",
            "--uitest-eq=subZeroCrisp",
            "--uitest-endless",
            "--uitest-lang=zh",
            "--uitest-theme=dark"
        ])

        XCTAssertEqual(vm.initialVaultFilterRaw, "pro")
        XCTAssertEqual(vm.eqPreset, .subZeroCrisp)
        XCTAssertEqual(vm.audioEngine.currentEQPreset, .subZeroCrisp)
        XCTAssertTrue(vm.endlessFlowEnabled)
        XCTAssertEqual(vm.activeSheet, .specimenVault)
        XCTAssertTrue(try directoryContents(at: dir).isEmpty)
    }

    @MainActor
    func testWave3_43_ViewModelLaunchArgsEQAllFourPresetsCaseInsensitiveAndSafeFallback() throws {
        let cases: [(String, BinauralEQPreset)] = [
            ("standardMacro", .standardMacro),
            ("ultraCloseWhisper", .ultraCloseWhisper),
            ("subZeroCrisp", .subZeroCrisp),
            ("deepRelaxBass", .deepRelaxBass),
            ("subzerocrisp", .subZeroCrisp)
        ]

        for (rawArg, expected) in cases {
            let dir = try makeTempDirectory()
            let vm = NieNieViewModel(storageDirectory: dir, enableHardwareAudio: false, isUITesting: true)
            vm.handleLaunchArguments(["--uitest-eq=\(rawArg)"])
            XCTAssertEqual(vm.eqPreset, expected, "Failed parsing --uitest-eq=\(rawArg)")
            XCTAssertEqual(vm.audioEngine.currentEQPreset, expected)
        }

        let dir = try makeTempDirectory()
        let vm = NieNieViewModel(storageDirectory: dir, enableHardwareAudio: false, isUITesting: true)
        vm.handleLaunchArguments(["--uitest-eq=invalid_preset_name"])
        XCTAssertEqual(vm.eqPreset, .standardMacro)
    }

    @MainActor
    func testWave3_44_ViewModelLaunchArgsVaultFilterSupportsAllFreeProAndFamilies() throws {
        for raw in ["all", "free", "pro", "frostice"] {
            let dir = try makeTempDirectory()
            let vm = NieNieViewModel(storageDirectory: dir, enableHardwareAudio: false, isUITesting: true)
            vm.handleLaunchArguments(["--uitest-vault-filter=\(raw)"])
            XCTAssertEqual(vm.initialVaultFilterRaw, raw)
        }

        let dir = try makeTempDirectory()
        let vm = NieNieViewModel(storageDirectory: dir, enableHardwareAudio: false, isUITesting: true)
        vm.handleLaunchArguments(["--uitest-vault-filter=unknown_filter"])
        XCTAssertEqual(vm.initialVaultFilterRaw, "all")
    }

    @MainActor
    func testWave3_45_ViewModelLaunchArgsFloralFoamWalnutRollerMidProgress() throws {
        let dir = try makeTempDirectory()
        let vm = NieNieViewModel(storageDirectory: dir, enableHardwareAudio: false, isUITesting: true)
        vm.handleLaunchArguments([
            "--uitest-no-audio",
            "--uitest-specimen=floral_dry_foam",
            "--uitest-tool=walnutRoller",
            "--uitest-progress=mid",
            "--uitest-studio=midnightSlate",
            "--uitest-lang=zh",
            "--uitest-theme=dark",
            "--uitest-unlock-all"
        ])

        XCTAssertEqual(vm.selectedSpecimen.id, "floral_dry_foam")
        XCTAssertEqual(vm.activeTool, .walnutRoller)
        XCTAssertEqual(vm.studio, .midnightSlate)
        XCTAssertEqual(vm.language, .zhHans)
        XCTAssertEqual(vm.themeMode, .dark)
        XCTAssertEqual(vm.unlockedCount, 34)
        XCTAssertGreaterThan(vm.session.fractureProgress, 0.20)
        XCTAssertFalse(vm.session.isDestroyed)
        XCTAssertTrue(try directoryContents(at: dir).isEmpty)
    }

    @MainActor
    func testWave3_46_ViewModelVaultSearchQueryDefaultsEmptyAndPairsWithCatalogSearch() throws {
        let dir = try makeTempDirectory()
        let vm = NieNieViewModel(storageDirectory: dir, enableHardwareAudio: false)
        XCTAssertEqual(vm.vaultSearchQuery, "")

        vm.vaultSearchQuery = "肥皂"
        let soapHits = NieNieCatalog.searchSpecimens(query: vm.vaultSearchQuery, proOnly: true)
        XCTAssertTrue(soapHits.contains(where: { $0.id == "lavender_artisan_soap" }))

        vm.vaultSearchQuery = ""
        XCTAssertEqual(NieNieCatalog.searchSpecimens(query: vm.vaultSearchQuery).count, 34)
    }

    @MainActor
    func testWave3_47_StoreKitTransactionListenerAcceptsMainActorSendableCallback() {
        let manager = NieNieStoreManager()
        manager.startTransactionListener { @MainActor productID in
            _ = productID
        }
        manager.stopTransactionListener()
        XCTAssertFalse(manager.isPurchasing)
    }

    func testWave3_48_LocalizationWave3EQEndlessSearchAndDNACopyNonEmptyBilingual() {
        for lang in [NieNieLanguage.zhHans, NieNieLanguage.en] {
            XCTAssertFalse(NieNieL10n.HUD.endlessShort(lang).isEmpty)
            XCTAssertFalse(NieNieL10n.HUD.endlessAutoRefillToast(18, lang).isEmpty)
            XCTAssertFalse(NieNieL10n.Vault.searchPlaceholder(lang).isEmpty)
            XCTAssertFalse(NieNieL10n.Vault.clearSearch(lang).isEmpty)
            XCTAssertFalse(NieNieL10n.Vault.searchResultCount(12, lang).isEmpty)
            XCTAssertFalse(NieNieL10n.Vault.noSearchResults(lang).isEmpty)
            XCTAssertFalse(NieNieL10n.Vault.materialDNA(lang).isEmpty)
            XCTAssertFalse(NieNieL10n.Vault.tryFiveSeconds(lang).isEmpty)
            XCTAssertFalse(NieNieL10n.Acoustics.eqSectionTitle(lang).isEmpty)
            XCTAssertFalse(NieNieL10n.Settings.endlessFlowToggle(lang).isEmpty)
            XCTAssertFalse(NieNieL10n.Settings.endlessFlowDetail(lang).isEmpty)

            for preset in BinauralEQPreset.allCases {
                XCTAssertFalse(NieNieL10n.Acoustics.eqPresetTitle(for: preset.rawValue, lang).isEmpty)
                XCTAssertFalse(NieNieL10n.Acoustics.eqPresetSubtitle(for: preset.rawValue, lang).isEmpty)
            }
        }
    }

    @MainActor
    func testWave3_49_SceneControllerFloralFoamRollerAndPhotorealHeroesApplyCleanly() throws {
        let controller = NieNieSceneController()
        let pairs: [(String, TactileTool, StudioEnvironment, Bool)] = [
            ("floral_dry_foam", .walnutRoller, .midnightSlate, true),
            ("crystal_ice_cube", .brassSpoon, .midnightSlate, true),
            ("lavender_artisan_soap", .carvingBlade, .patisserieMarble, false),
            ("raw_honeycomb", .hinokiKnife, .kyotoHinoki, false)
        ]

        for (idx, item) in pairs.enumerated() {
            let specimen = try XCTUnwrap(NieNieCatalog.specimen(id: item.0))
            let snap = NieNieSceneStateSnapshot(
                specimen: specimen,
                activeTool: item.1,
                studio: item.2,
                qualityTier: .eco30,
                isDarkTheme: item.3,
                stressFraction: 0.45,
                fractureProgress: 0.45,
                crackCount: 2,
                slicesCompleted: item.1 == .hinokiKnife ? 3 : 0,
                shavingsCurled: item.1 == .carvingBlade ? 4 : 0,
                cellsPopped: 0,
                totalCells: specimen.popCellCount,
                poppedMask: Array(repeating: false, count: specimen.popCellCount),
                isDestroyed: false,
                fingerX: 0.0,
                fingerY: 0.0,
                isInteracting: true,
                slowMoFactor: 1.0,
                burstCounter: idx + 1,
                lastImpulseKindRaw: TactileImpulseEvent.Kind.rollerCrush.rawValue,
                lastImpulseIntensity: 0.72,
                completedJarCount: idx,
                jarSpecimenHexes: [specimen.primaryHex]
            )
            controller.apply(snapshot: snap)
            XCTAssertEqual(controller.currentSnapshot?.specimen.id, item.0)
            XCTAssertEqual(controller.currentSnapshot?.activeTool, item.1)
            XCTAssertEqual(controller.activeHeroNodeName(), "hero_\(item.0)")
            controller.stepSimulation(dt: 1.0 / 60.0)
        }
        controller.detach()
    }

    @MainActor
    func testWave3_50_SceneControllerShatterSpawnsFacetedDebrisAcrossGrapeIceAndFoam() throws {
        XCTAssertEqual(NieNieSceneController.facetedShardVertexCountForTesting(), 36)

        let controller = NieNieSceneController()
        for (idx, specID) in ["frozen_grape", "crystal_ice_cube", "floral_dry_foam"].enumerated() {
            let specimen = try XCTUnwrap(NieNieCatalog.specimen(id: specID))
            let shattered = NieNieSceneStateSnapshot(
                specimen: specimen,
                activeTool: specimen.primaryTool,
                studio: .midnightSlate,
                qualityTier: .eco30,
                isDarkTheme: true,
                stressFraction: 1.0,
                fractureProgress: 1.0,
                crackCount: 5,
                slicesCompleted: 0,
                shavingsCurled: 0,
                cellsPopped: 0,
                totalCells: specimen.popCellCount,
                poppedMask: Array(repeating: false, count: specimen.popCellCount),
                isDestroyed: true,
                fingerX: 0.15,
                fingerY: 0.0,
                isInteracting: false,
                slowMoFactor: 0.35,
                burstCounter: idx + 10,
                lastImpulseKindRaw: TactileImpulseEvent.Kind.shatter.rawValue,
                lastImpulseIntensity: 0.96,
                completedJarCount: idx + 1,
                jarSpecimenHexes: [specimen.primaryHex]
            )
            controller.apply(snapshot: shattered)
            XCTAssertEqual(controller.activeHeroNodeName(), "hero_\(specID)")
            XCTAssertGreaterThan(controller.activeDebrisCount, 0, "Expected shattered debris for \(specID)")
            controller.stepSimulation(dt: 1.0 / 60.0)
        }
        controller.detach()
    }

    // =========================================================================
    // MARK: - SECTION G: Wave 4 (R093-R192, v2.92) Curated ASMR Playlists,
    //                  Visual Audit Guards, Monograph 2.0, Red-Team Fuzzing
    //                  & Swift 6 Concurrency Stress (41 Tests)
    // =========================================================================

    func testWave4_01_PlaylistPresetsHaveExactFourCasesInCanonicalOrderAndCodable() throws {
        let all = ASMRPlaylistPreset.allCases
        XCTAssertEqual(all, [.frostChill, .sweetHoney, .deepSleep, .bladeMaster])
        XCTAssertEqual(all.count, 4)
        XCTAssertEqual(Set(all.map { $0.id }).count, 4)

        let encoder = JSONEncoder()
        let decoder = JSONDecoder()
        for preset in all {
            let encoded = try encoder.encode(preset)
            let decoded = try decoder.decode(ASMRPlaylistPreset.self, from: encoded)
            XCTAssertEqual(decoded, preset)
        }
    }

    func testWave4_02_EveryPlaylistHasFiveValidUniqueSpecimenIDs() {
        for preset in ASMRPlaylistPreset.allCases {
            XCTAssertEqual(preset.specimenIDs.count, 5, "Playlist \(preset.rawValue) must contain 5 specimens")
            XCTAssertEqual(Set(preset.specimenIDs).count, 5, "Playlist \(preset.rawValue) has duplicate specimen IDs")
            let resolved = preset.resolvedSpecimens()
            XCTAssertEqual(resolved.count, 5, "Playlist \(preset.rawValue) contains unresolved specimen ID")
            XCTAssertEqual(resolved.map { $0.id }, preset.specimenIDs)
        }
    }

    func testWave4_03_FirstSpecimenInEveryPlaylistIsAlwaysFree() throws {
        let expectedFirstIDs: [(ASMRPlaylistPreset, String)] = [
            (.frostChill, "frozen_grape"),
            (.sweetHoney, "raw_honeycomb"),
            (.deepSleep, "velvet_pressed_powder"),
            (.bladeMaster, "raw_honeycomb")
        ]

        for (preset, expectedFirstID) in expectedFirstIDs {
            let resolved = preset.resolvedSpecimens()
            let first = try XCTUnwrap(resolved.first)
            XCTAssertEqual(first.id, expectedFirstID)
            XCTAssertTrue(first.isFree, "First specimen '\(first.id)' in \(preset.rawValue) must be Free")
            XCTAssertNil(first.iapProductID)
            XCTAssertEqual(first.priceUSD, 0.0, accuracy: 0.0001)
        }
    }

    func testWave4_04_PlaylistsHaveDistinctAccentHexAndSymbolName() {
        let all = ASMRPlaylistPreset.allCases
        let hexes = all.map { $0.accentHex }
        let symbols = all.map { $0.symbolName }

        XCTAssertEqual(Set(hexes).count, 4, "Every playlist must have a distinct accentHex")
        XCTAssertTrue(hexes.allSatisfy { $0 > 0 })
        XCTAssertEqual(Set(symbols).count, 4, "Every playlist must have a distinct SF Symbol")
        XCTAssertTrue(symbols.allSatisfy { $0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false })
    }

    func testWave4_05_PlaylistsHaveNonEmptyBilingualTitlesAndSubtitles() {
        for preset in ASMRPlaylistPreset.allCases {
            XCTAssertFalse(preset.titleZH.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            XCTAssertFalse(preset.titleEN.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            XCTAssertFalse(preset.subtitleZH.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            XCTAssertFalse(preset.subtitleEN.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)

            XCTAssertEqual(preset.title(.zhHans), preset.titleZH)
            XCTAssertEqual(preset.title(.en), preset.titleEN)
            XCTAssertEqual(preset.subtitle(.zhHans), preset.subtitleZH)
            XCTAssertEqual(preset.subtitle(.en), preset.subtitleEN)
            XCTAssertEqual(preset.title(isChinese: true), preset.titleZH)
            XCTAssertEqual(preset.title(isChinese: false), preset.titleEN)
            XCTAssertEqual(preset.subtitle(isChinese: true), preset.subtitleZH)
            XCTAssertEqual(preset.subtitle(isChinese: false), preset.subtitleEN)
        }
    }

    func testWave4_06_PlaylistPreferredEQRawValueMapsToValidBinauralEQPreset() throws {
        var coveredEQ = Set<BinauralEQPreset>()
        for preset in ASMRPlaylistPreset.allCases {
            let eq = try XCTUnwrap(
                BinauralEQPreset(rawValue: preset.preferredEQRawValue),
                "Playlist \(preset.rawValue) preferredEQRawValue '\(preset.preferredEQRawValue)' is invalid"
            )
            coveredEQ.insert(eq)
        }
        XCTAssertEqual(coveredEQ, Set(BinauralEQPreset.allCases))
        XCTAssertEqual(BinauralEQPreset(rawValue: ASMRPlaylistPreset.frostChill.preferredEQRawValue), .subZeroCrisp)
        XCTAssertEqual(BinauralEQPreset(rawValue: ASMRPlaylistPreset.sweetHoney.preferredEQRawValue), .standardMacro)
        XCTAssertEqual(BinauralEQPreset(rawValue: ASMRPlaylistPreset.deepSleep.preferredEQRawValue), .deepRelaxBass)
        XCTAssertEqual(BinauralEQPreset(rawValue: ASMRPlaylistPreset.bladeMaster.preferredEQRawValue), .ultraCloseWhisper)
    }

    func testWave4_07_PlaylistDeepLinkURLHasNieNieSchemeAndPlaylistHost() {
        for preset in ASMRPlaylistPreset.allCases {
            let url = preset.deepLinkURL
            XCTAssertEqual(url.scheme, "nienie")
            XCTAssertEqual(url.host, "playlist")
            let pathSegments = url.pathComponents.filter { $0 != "/" && $0.isEmpty == false }
            XCTAssertEqual(pathSegments, [preset.rawValue])
            XCTAssertEqual(url.absoluteString, "nienie://playlist/\(preset.rawValue)")
        }
    }

    func testWave4_08_CatalogPlaylistLookupRoundTripsAndRejectsInvalid() {
        for preset in ASMRPlaylistPreset.allCases {
            XCTAssertEqual(NieNieCatalog.playlist(for: preset.rawValue), preset)
            XCTAssertEqual(NieNieCatalog.playlist(for: "  \(preset.rawValue.uppercased())  "), preset)
            XCTAssertEqual(NieNieCatalog.playlist(for: preset.rawValue.lowercased()), preset)
        }
        XCTAssertNil(NieNieCatalog.playlist(for: ""))
        XCTAssertNil(NieNieCatalog.playlist(for: "   \n\t  "))
        XCTAssertNil(NieNieCatalog.playlist(for: "nonexistent_playlist"))
        XCTAssertNil(NieNieCatalog.playlist(for: "frost_chill"))
    }

    func testWave4_09_DailyFeaturedPlaylistDeterministicAndCyclesAllFour() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try XCTUnwrap(TimeZone(secondsFromGMT: 0))

        // Determinism on same UTC date
        let anchor = try makeUTCDate(year: 2026, month: 12, day: 27)
        let firstCall = NieNieCatalog.dailyFeaturedPlaylist(on: anchor)
        let secondCall = NieNieCatalog.dailyFeaturedPlaylist(on: anchor)
        XCTAssertEqual(firstCall, secondCall)

        // Cycles all 4 playlists across 4 consecutive days crossing year boundary (Dec 30 -> Jan 2)
        let yearEndStart = try makeUTCDate(year: 2026, month: 12, day: 30)
        var seen = Set<ASMRPlaylistPreset>()
        for offset in 0..<4 {
            let day = try XCTUnwrap(calendar.date(byAdding: .day, value: offset, to: yearEndStart))
            seen.insert(NieNieCatalog.dailyFeaturedPlaylist(on: day))
        }
        XCTAssertEqual(seen, Set(ASMRPlaylistPreset.allCases))

        // Repeats every 4 days deterministically
        let plus4 = try XCTUnwrap(calendar.date(byAdding: .day, value: 4, to: anchor))
        let plus8 = try XCTUnwrap(calendar.date(byAdding: .day, value: 8, to: anchor))
        XCTAssertEqual(NieNieCatalog.dailyFeaturedPlaylist(on: plus4), firstCall)
        XCTAssertEqual(NieNieCatalog.dailyFeaturedPlaylist(on: plus8), firstCall)
    }

    func testWave4_10_DefaultChangelogHasEightNewestFirstEntriesFrom292To100() throws {
        let log = NieNieCatalog.defaultChangelog()
        XCTAssertEqual(log.count, 8)
        XCTAssertEqual(
            log.map { $0.version },
            ["2.92", "2.60", "2.28", "1.92", "1.72", "1.52", "1.32", "1.00"]
        )
        XCTAssertEqual(try XCTUnwrap(log.first).version, "2.92")
        XCTAssertEqual(try XCTUnwrap(log.last).version, "1.00")

        for entry in log {
            XCTAssertEqual(entry.releaseDateISO.count, 10)
            XCTAssertFalse(entry.headlineZH.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            XCTAssertFalse(entry.headlineEN.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            XCTAssertGreaterThanOrEqual(entry.highlightsZH.count, 3)
            XCTAssertGreaterThanOrEqual(entry.highlightsEN.count, 3)
        }
    }

    @MainActor
    func testWave4_11_ViewModelStartPlaylistFrostChillConfiguresStateEQAndEndlessFlow() throws {
        let dir = try makeTempDirectory()
        let vm = NieNieViewModel(storageDirectory: dir, enableHardwareAudio: false)
        XCTAssertNil(vm.activePlaylist)
        XCTAssertEqual(vm.playlistCursorIndex, 0)

        vm.startPlaylist(.frostChill)
        XCTAssertEqual(vm.activePlaylist, .frostChill)
        XCTAssertEqual(vm.playlistCursorIndex, 0)
        XCTAssertTrue(vm.endlessFlowEnabled)
        XCTAssertEqual(vm.eqPreset, .subZeroCrisp)
        XCTAssertEqual(vm.audioEngine.currentEQPreset, .subZeroCrisp)
        XCTAssertEqual(vm.selectedSpecimen.id, "frozen_grape")
        XCTAssertEqual(vm.activeTool, vm.selectedSpecimen.primaryTool)
    }

    @MainActor
    func testWave4_12_ViewModelAdvancePlaylistNextCyclesUnlockedSpecimensCarryingCombo() throws {
        let dir = try makeTempDirectory()
        let vm = NieNieViewModel(storageDirectory: dir, enableHardwareAudio: false)

        vm.startPlaylist(.frostChill)
        XCTAssertEqual(vm.selectedSpecimen.id, "frozen_grape")

        // Build combo on frozen_grape without triggering shatter auto-advance
        for _ in 0..<2 {
            vm.triggerPrimaryAction()
        }
        XCTAssertEqual(vm.selectedSpecimen.id, "frozen_grape")
        let comboBeforeAdvance = vm.session.comboCount
        XCTAssertGreaterThan(comboBeforeAdvance, 0)

        // Advance #1 -> crystal_ice_cube (free, index 1) carrying combo
        vm.advancePlaylistNext()
        XCTAssertEqual(vm.selectedSpecimen.id, "crystal_ice_cube")
        XCTAssertEqual(vm.playlistCursorIndex, 1)
        XCTAssertEqual(vm.session.comboCount, comboBeforeAdvance)
        XCTAssertFalse(vm.session.isDestroyed)
        XCTAssertEqual(vm.session.fractureProgress, 0.0, accuracy: 0.0001)

        // Advance #2 -> candied_hawthorn (free, index 2) carrying combo
        vm.advancePlaylistNext()
        XCTAssertEqual(vm.selectedSpecimen.id, "candied_hawthorn")
        XCTAssertEqual(vm.playlistCursorIndex, 2)
        XCTAssertEqual(vm.session.comboCount, comboBeforeAdvance)

        // Advance #3 -> wraps circularly back to frozen_grape (skipping locked Pro items 3 & 4)
        vm.advancePlaylistNext()
        XCTAssertEqual(vm.selectedSpecimen.id, "frozen_grape")
        XCTAssertEqual(vm.playlistCursorIndex, 0)
        XCTAssertEqual(vm.session.comboCount, comboBeforeAdvance)
    }

    @MainActor
    func testWave4_13_ViewModelAdvancePlaylistNextVisitsAllFiveWhenVaultUnlocked() throws {
        let dir = try makeTempDirectory()
        let vm = NieNieViewModel(storageDirectory: dir, enableHardwareAudio: false, isUITesting: true)
        vm.handleLaunchArguments(["--uitest-no-audio", "--uitest-unlock-all"])
        XCTAssertEqual(vm.unlockedCount, 34)

        vm.startPlaylist(.frostChill)
        var visited: [String] = [vm.selectedSpecimen.id]
        for _ in 0..<4 {
            vm.advancePlaylistNext()
            visited.append(vm.selectedSpecimen.id)
        }
        XCTAssertEqual(visited, ASMRPlaylistPreset.frostChill.specimenIDs)

        // Wraps cleanly back to index 0
        vm.advancePlaylistNext()
        XCTAssertEqual(vm.selectedSpecimen.id, "frozen_grape")
        XCTAssertEqual(vm.playlistCursorIndex, 0)
    }

    @MainActor
    func testWave4_14_ViewModelStopPlaylistClearsActivePlaylistAndMakesAdvanceSafeNoOp() throws {
        let dir = try makeTempDirectory()
        let vm = NieNieViewModel(storageDirectory: dir, enableHardwareAudio: false)

        vm.startPlaylist(.sweetHoney)
        vm.advancePlaylistNext()
        let specimenBeforeStop = vm.selectedSpecimen.id
        XCTAssertEqual(vm.activePlaylist, .sweetHoney)

        vm.stopPlaylist()
        XCTAssertNil(vm.activePlaylist)
        XCTAssertEqual(vm.playlistCursorIndex, 0)

        // Calling advancePlaylistNext when stopped does not mutate selected specimen
        vm.advancePlaylistNext()
        XCTAssertNil(vm.activePlaylist)
        XCTAssertEqual(vm.selectedSpecimen.id, specimenBeforeStop)
    }

    @MainActor
    func testWave4_15_ViewModelDeepLinkPlaylistSweetHoneyStartsMix() throws {
        let dir = try makeTempDirectory()
        let vm = NieNieViewModel(storageDirectory: dir, enableHardwareAudio: false)
        vm.setSheetHostMounted(true)

        let url = try XCTUnwrap(URL(string: "nienie://playlist/sweetHoney"))
        vm.handleDeepLink(url)

        XCTAssertEqual(vm.activePlaylist, .sweetHoney)
        XCTAssertTrue(vm.endlessFlowEnabled)
        XCTAssertEqual(vm.eqPreset, .standardMacro)
        XCTAssertEqual(vm.selectedSpecimen.id, "raw_honeycomb")
    }

    @MainActor
    func testWave4_16_ViewModelDeepLinkPlaylistBladeMasterStartsMix() throws {
        let dir = try makeTempDirectory()
        let vm = NieNieViewModel(storageDirectory: dir, enableHardwareAudio: false)
        vm.setSheetHostMounted(true)

        let url = try XCTUnwrap(URL(string: "nienie://playlist/bladeMaster"))
        vm.handleDeepLink(url)

        XCTAssertEqual(vm.activePlaylist, .bladeMaster)
        XCTAssertTrue(vm.endlessFlowEnabled)
        XCTAssertEqual(vm.eqPreset, .ultraCloseWhisper)
        XCTAssertEqual(vm.selectedSpecimen.id, "raw_honeycomb")
    }

    @MainActor
    func testWave4_17_ViewModelInvalidPlaylistDeepLinkOpensVaultSafely() throws {
        let dir = try makeTempDirectory()
        let vm = NieNieViewModel(storageDirectory: dir, enableHardwareAudio: false)
        vm.setSheetHostMounted(true)

        let invalidURL = try XCTUnwrap(URL(string: "nienie://playlist/invalid_mix_slug"))
        vm.handleDeepLink(invalidURL)

        XCTAssertNil(vm.activePlaylist)
        XCTAssertEqual(vm.activeSheet, .specimenVault)
    }

    @MainActor
    func testWave4_18_ViewModelLaunchArgPlaylistDeepSleepInitializesMix() throws {
        let dir = try makeTempDirectory()
        let vm = NieNieViewModel(storageDirectory: dir, enableHardwareAudio: false, isUITesting: true)
        vm.handleLaunchArguments([
            "--uitest-no-audio",
            "--uitest-playlist=deepSleep"
        ])

        XCTAssertEqual(vm.activePlaylist, .deepSleep)
        XCTAssertTrue(vm.endlessFlowEnabled)
        XCTAssertEqual(vm.eqPreset, .deepRelaxBass)
        XCTAssertEqual(vm.audioEngine.currentEQPreset, .deepRelaxBass)
        XCTAssertEqual(vm.selectedSpecimen.id, "velvet_pressed_powder")
        XCTAssertTrue(try directoryContents(at: dir).isEmpty)
    }

    @MainActor
    func testWave4_19_ViewModelManualUnrelatedSpecimenSelectionClearsActivePlaylist() throws {
        let dir = try makeTempDirectory()
        let vm = NieNieViewModel(storageDirectory: dir, enableHardwareAudio: false)

        vm.startPlaylist(.frostChill)
        XCTAssertEqual(vm.activePlaylist, .frostChill)

        // Selecting a specimen that IS inside .frostChill updates cursor and keeps playlist active
        let ice = try XCTUnwrap(NieNieCatalog.specimen(id: "crystal_ice_cube"))
        vm.selectSpecimen(ice)
        XCTAssertEqual(vm.activePlaylist, .frostChill)
        XCTAssertEqual(vm.playlistCursorIndex, 1)
        XCTAssertEqual(vm.selectedSpecimen.id, "crystal_ice_cube")

        // Selecting an unrelated free specimen clears activePlaylist cleanly
        let bubble = try XCTUnwrap(NieNieCatalog.specimen(id: "tactile_bubble_wrap"))
        vm.selectSpecimen(bubble)
        XCTAssertNil(vm.activePlaylist)
        XCTAssertEqual(vm.playlistCursorIndex, 0)
        XCTAssertEqual(vm.selectedSpecimen.id, "tactile_bubble_wrap")
    }

    @MainActor
    func testWave4_20_ViewModelPlaylistAdvancementNeverUnlocksLockedProSpecimens() throws {
        let dir = try makeTempDirectory()
        let vm = NieNieViewModel(storageDirectory: dir, enableHardwareAudio: false)
        XCTAssertEqual(vm.unlockedCount, 12)
        XCTAssertFalse(vm.entitlements.allAccessVaultUnlocked)

        for preset in ASMRPlaylistPreset.allCases {
            vm.startPlaylist(preset)
            for _ in 0..<8 {
                XCTAssertTrue(
                    vm.selectedSpecimen.isFree,
                    "Playlist \(preset.rawValue) must never select locked Pro specimen '\(vm.selectedSpecimen.id)' without entitlement"
                )
                XCTAssertTrue(vm.isSpecimenUnlocked(vm.selectedSpecimen))
                XCTAssertEqual(vm.unlockedCount, 12)
                XCTAssertFalse(vm.entitlements.allAccessVaultUnlocked)
                XCTAssertTrue(vm.entitlements.unlockedProductIDs.isEmpty)
                vm.advancePlaylistNext()
            }
        }

        // Shattering inside an active playlist & tapping primary action advances strictly to next unlocked item
        vm.startPlaylist(.frostChill)
        let firstID = vm.selectedSpecimen.id
        for _ in 0..<18 {
            vm.triggerPrimaryAction()
            if vm.session.isDestroyed { break }
        }
        XCTAssertTrue(vm.session.isDestroyed)
        vm.triggerPrimaryAction()
        XCTAssertFalse(vm.session.isDestroyed)
        XCTAssertNotEqual(vm.selectedSpecimen.id, firstID)
        XCTAssertTrue(vm.selectedSpecimen.isFree)
        XCTAssertEqual(vm.unlockedCount, 12)
    }

    func testWave4_21_EndlessFlowLocalizationNeverContainsDuplicateUnicodeInfinity() {
        for lang in [NieNieLanguage.zhHans, NieNieLanguage.en] {
            let settingsLabel = NieNieL10n.Settings.endlessFlowToggle(lang)
            let hudShort = NieNieL10n.HUD.endlessShort(lang)
            let hudToast = NieNieL10n.HUD.endlessAutoRefillToast(18, lang)

            XCTAssertFalse(settingsLabel.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            XCTAssertFalse(settingsLabel.contains("∞"), "Settings.endlessFlowToggle must never contain Unicode '∞' alongside SF Symbol infinity")
            XCTAssertFalse(hudShort.contains("∞"), "HUD.endlessShort must never contain Unicode '∞'")
            XCTAssertFalse(hudToast.contains("∞"), "HUD.endlessAutoRefillToast must never contain Unicode '∞'")
        }
    }

    func testWave4_22_PlaylistLocalizationNamespaceNonEmptyInZHAndEN() {
        for lang in [NieNieLanguage.zhHans, NieNieLanguage.en] {
            XCTAssertFalse(NieNieL10n.Playlist.sectionTitle(lang).isEmpty)
            XCTAssertFalse(NieNieL10n.Playlist.activeBadge(lang).isEmpty)
            XCTAssertFalse(NieNieL10n.Playlist.nextTrack(lang).isEmpty)
            XCTAssertFalse(NieNieL10n.Playlist.stopMix(lang).isEmpty)
            XCTAssertFalse(NieNieL10n.Playlist.tracksCount(5, lang).isEmpty)
            XCTAssertTrue(NieNieL10n.Playlist.tracksCount(5, lang).contains("5"))
            XCTAssertTrue(NieNieL10n.Playlist.tracksCount(-3, lang).contains("0"))
        }
        XCTAssertNotEqual(NieNieL10n.Playlist.sectionTitle(.zhHans), NieNieL10n.Playlist.sectionTitle(.en))
    }

    func testWave4_23_MonographLocalizationNamespaceNonEmptyInZHAndEN() {
        for lang in [NieNieLanguage.zhHans, NieNieLanguage.en] {
            XCTAssertFalse(NieNieL10n.Monograph.binauralBalance(lang).isEmpty)
            XCTAssertFalse(NieNieL10n.Monograph.eqProfileLabel(lang).isEmpty)
            XCTAssertFalse(NieNieL10n.Monograph.leftChannel(lang).isEmpty)
            XCTAssertFalse(NieNieL10n.Monograph.rightChannel(lang).isEmpty)
        }
        XCTAssertNotEqual(NieNieL10n.Monograph.binauralBalance(.zhHans), NieNieL10n.Monograph.binauralBalance(.en))
        XCTAssertNotEqual(NieNieL10n.Monograph.eqProfileLabel(.zhHans), NieNieL10n.Monograph.eqProfileLabel(.en))
    }

    func testWave4_24_SceneControllerSatisfactionJarIsTranslucentForTesting() {
        XCTAssertTrue(NieNieSceneController.satisfactionJarIsTranslucentForTesting())
    }

    func testWave4_25_SceneControllerWalnutRollerUsesUnifiedAssemblyForTesting() {
        XCTAssertTrue(NieNieSceneController.walnutRollerUsesUnifiedAssemblyForTesting())
    }

    @MainActor
    func testWave4_26_SceneControllerFacetedShardVertexCountRemains36() {
        XCTAssertEqual(NieNieSceneController.facetedShardVertexCountForTesting(), 36)
    }

    func testWave4_27_MidnightSlateStudioMaterialIsGroundedDarkCharcoalNotSilverWhite() throws {
        ProceduralASMRTextures.clearCache()
        let slate = ProceduralASMRTextures.textureSet(for: .midnightSlate, quality: 0)
        let slateRGB = try XCTUnwrap(averageImageRGB(slate.diffuse))
        let slateLuma = 0.2126 * slateRGB.r + 0.7152 * slateRGB.g + 0.0722 * slateRGB.b
        let slateRoughness = try XCTUnwrap(averageGrayscale(slate.roughness))

        XCTAssertLessThan(slateLuma, 0.28, "Midnight Slate plinth must be rich dark charcoal, not bright silver-white (luma=\(slateLuma))")
        XCTAssertGreaterThan(slateLuma, 0.04, "Midnight Slate plinth must retain textured charcoal detail")
        XCTAssertLessThanOrEqual(slate.metalness, 0.05)
        XCTAssertGreaterThanOrEqual(slateRoughness, 0.62, "Midnight Slate plinth must stay matte honed charcoal")
        XCTAssertTrue((0.08...0.32).contains(slate.normalIntensity))

        let hinoki = ProceduralASMRTextures.textureSet(for: .kyotoHinoki, quality: 0)
        let hinokiRGB = try XCTUnwrap(averageImageRGB(hinoki.diffuse))
        let hinokiLuma = 0.2126 * hinokiRGB.r + 0.7152 * hinokiRGB.g + 0.0722 * hinokiRGB.b
        XCTAssertGreaterThan(hinokiRGB.r, hinokiRGB.g)
        XCTAssertGreaterThan(hinokiRGB.g, hinokiRGB.b)
        XCTAssertLessThan(hinokiLuma, 0.75, "Kyoto Hinoki must stay warm honey-cedar without white blowout")
        ProceduralASMRTextures.clearCache()
    }

    func testWave4_28_JewelSpecimensSugarGlazeAndCrystalMineralZeroEmissionAndBoundedLRU() throws {
        ProceduralASMRTextures.clearCache()
        let jewelIDs = ["candied_hawthorn", "kohakutou_crystal", "rose_quartz_geode"]
        for id in jewelIDs {
            let specimen = try XCTUnwrap(NieNieCatalog.specimen(id: id))
            let outer = ProceduralASMRTextures.makeSpecimenMaterial(for: specimen, crackIntensity: 0.45, quality: 0)
            let inner = ProceduralASMRTextures.makeSpecimenInnerMaterial(for: specimen, quality: 0)

            XCTAssertEqual(outer.lightingModel, .physicallyBased)
            XCTAssertEqual(inner.lightingModel, .physicallyBased)
            XCTAssertEqual(outer.emission.intensity, 0.0, accuracy: 0.0001)
            XCTAssertEqual(inner.emission.intensity, 0.0, accuracy: 0.0001)
            XCTAssertTrue((0.08...0.32).contains(outer.normal.intensity))
            XCTAssertTrue((0.08...0.32).contains(inner.normal.intensity))
            XCTAssertLessThanOrEqual(ProceduralASMRTextures.cachedTextureSetCount(), 16)
            XCTAssertLessThan(ProceduralASMRTextures.estimatedCacheMemoryMB(), 42.0)
        }
        ProceduralASMRTextures.clearCache()
    }

    @MainActor
    func testWave4_29_Monograph20SubZeroCrispLeftPanRendersValid1080x1350PNG() throws {
        let grape = NieNieCatalog.defaultSpecimen
        let record = makeSampleRecord(specimenID: grape.id, tool: .pinchCrush, studio: .midnightSlate, tingleScore: 97, comboPeak: 24)
        let data = try XCTUnwrap(
            NieNieCardRenderer.renderSessionCardPNG(
                record: record,
                specimen: grape,
                language: .zhHans,
                isDarkTheme: true,
                eqPreset: .subZeroCrisp,
                stereoBalance: -0.75
            )
        )
        XCTAssertGreaterThan(data.count, 5000)
        let dims = try XCTUnwrap(parsePNGDimensions(data))
        XCTAssertEqual(dims.width, 1080)
        XCTAssertEqual(dims.height, 1350)
    }

    @MainActor
    func testWave4_30_Monograph20DeepRelaxBassRightPanRendersValid1080x1350PNG() throws {
        let grape = NieNieCatalog.defaultSpecimen
        let record = makeSampleRecord(specimenID: grape.id, tool: .pinchCrush, studio: .midnightSlate, tingleScore: 97, comboPeak: 24)
        let data = try XCTUnwrap(
            NieNieCardRenderer.renderSessionCardPNG(
                record: record,
                specimen: grape,
                language: .en,
                isDarkTheme: true,
                eqPreset: .deepRelaxBass,
                stereoBalance: 0.75
            )
        )
        XCTAssertGreaterThan(data.count, 5000)
        let dims = try XCTUnwrap(parsePNGDimensions(data))
        XCTAssertEqual(dims.width, 1080)
        XCTAssertEqual(dims.height, 1350)
    }

    @MainActor
    func testWave4_31_Monograph20DistinctEQAndStereoBalanceProduceVisuallyDistinctPNGBytes() throws {
        let ice = try XCTUnwrap(NieNieCatalog.specimen(id: "crystal_ice_cube"))
        let fixedDate = try makeUTCDate(year: 2026, month: 12, day: 27)
        let record = makeSampleRecord(
            specimenID: ice.id,
            tool: .brassSpoon,
            studio: .midnightSlate,
            tingleScore: 95,
            comboPeak: 19,
            createdAt: fixedDate
        )

        let crispLeftPNG = try XCTUnwrap(
            NieNieCardRenderer.renderSessionCardPNG(
                record: record,
                specimen: ice,
                language: .en,
                isDarkTheme: true,
                eqPreset: .subZeroCrisp,
                stereoBalance: -0.75
            )
        )
        let bassRightPNG = try XCTUnwrap(
            NieNieCardRenderer.renderSessionCardPNG(
                record: record,
                specimen: ice,
                language: .en,
                isDarkTheme: true,
                eqPreset: .deepRelaxBass,
                stereoBalance: 0.75
            )
        )
        let crispRightPNG = try XCTUnwrap(
            NieNieCardRenderer.renderSessionCardPNG(
                record: record,
                specimen: ice,
                language: .en,
                isDarkTheme: true,
                eqPreset: .subZeroCrisp,
                stereoBalance: 0.75
            )
        )

        XCTAssertNotEqual(crispLeftPNG, bassRightPNG, "Different EQ presets & L/R balances must produce distinct poster PNGs")
        XCTAssertNotEqual(crispLeftPNG, crispRightPNG, "Left (-0.75) vs Right (+0.75) stereo balance must visibly update the rendered poster")
    }

    @MainActor
    func testWave4_32_Monograph20BothLanguagesAndThemesSucceedAcrossAllEQPresets() throws {
        let honeycomb = try XCTUnwrap(NieNieCatalog.specimen(id: "raw_honeycomb"))
        let record = makeSampleRecord(specimenID: honeycomb.id, tool: .hinokiKnife, studio: .kyotoHinoki, tingleScore: 94, comboPeak: 16)
        let configs: [(NieNieLanguage, Bool, BinauralEQPreset, Double)] = [
            (.zhHans, true, .standardMacro, -1.0),
            (.zhHans, false, .ultraCloseWhisper, -0.35),
            (.en, true, .subZeroCrisp, 0.35),
            (.en, false, .deepRelaxBass, 1.0)
        ]

        for (lang, dark, eq, pan) in configs {
            let png = try XCTUnwrap(
                NieNieCardRenderer.renderSessionCardPNG(
                    record: record,
                    specimen: honeycomb,
                    language: lang,
                    isDarkTheme: dark,
                    eqPreset: eq,
                    stereoBalance: pan
                )
            )
            XCTAssertGreaterThan(png.count, 5000)
            let dims = try XCTUnwrap(parsePNGDimensions(png))
            XCTAssertEqual(dims.width, 1080)
            XCTAssertEqual(dims.height, 1350)
        }
    }

    @MainActor
    func testWave4_33_Monograph20ClampsNonFiniteAndExtremeStereoBalanceSafely() throws {
        let grape = NieNieCatalog.defaultSpecimen
        let record = makeSampleRecord(specimenID: grape.id, tingleScore: 91)

        for badPan in [Double.nan, Double.infinity, -Double.infinity, -12.0, 12.0] {
            let png = try XCTUnwrap(
                NieNieCardRenderer.renderSessionCardPNG(
                    record: record,
                    specimen: grape,
                    language: .en,
                    isDarkTheme: true,
                    eqPreset: .ultraCloseWhisper,
                    stereoBalance: badPan
                )
            )
            let dims = try XCTUnwrap(parsePNGDimensions(png))
            XCTAssertEqual(dims.width, 1080)
            XCTAssertEqual(dims.height, 1350)
        }
    }

    func testWave4_34_Monograph20SingleSessionMarkdownIncludesEQProfileNameBilingual() {
        let grape = NieNieCatalog.defaultSpecimen
        let record = makeSampleRecord(specimenID: grape.id, tingleScore: 96, comboPeak: 22)

        let enMD = NieNieCardRenderer.renderSingleSessionMarkdown(
            record: record,
            specimen: grape,
            language: .en,
            eqPreset: .ultraCloseWhisper
        )
        XCTAssertTrue(enMD.contains(BinauralEQPreset.ultraCloseWhisper.titleEN))
        XCTAssertTrue(enMD.contains("eq_preset: \"ultraCloseWhisper\""))
        XCTAssertTrue(enMD.contains(NieNieL10n.Monograph.eqProfileLabel(.en)))

        let zhMD = NieNieCardRenderer.renderSingleSessionMarkdown(
            record: record,
            specimen: grape,
            language: .zhHans,
            eqPreset: .ultraCloseWhisper
        )
        XCTAssertTrue(zhMD.contains(BinauralEQPreset.ultraCloseWhisper.titleZH))
        XCTAssertTrue(zhMD.contains("eq_preset: \"ultraCloseWhisper\""))
        XCTAssertTrue(zhMD.contains(NieNieL10n.Monograph.eqProfileLabel(.zhHans)))
    }

    func testWave4_35_RedTeamPhysicsFuzz500TicksAllSixToolsAndAll34SpecimensZeroNaN() {
        var rng = DeterministicPRNG(seed: 0x4E49_454E_4945_0292)
        let specimens = NieNieCatalog.specimens
        let tools = TactileTool.allCases
        var currentSpecimen = specimens[0]
        var state = TactileSessionState.fresh(for: currentSpecimen, tool: currentSpecimen.primaryTool)

        for tick in 0..<500 {
            if tick % 15 == 0 || state.isDestroyed {
                currentSpecimen = specimens[rng.nextInt(upperBound: specimens.count)]
                let chosenTool = tools[rng.nextInt(upperBound: tools.count)]
                state = TactilePhysicsEngine.freshContinuationState(
                    for: currentSpecimen,
                    tool: chosenTool,
                    carryingCombo: state.comboCount
                )
            }

            let tool = tools[rng.nextInt(upperBound: tools.count)]
            let fingerX = rng.nextSignedUnitDouble()
            let fingerY = rng.nextSignedUnitDouble()
            let delta = 0.05 + rng.nextUnitDouble() * 0.95

            let result: (state: TactileSessionState, events: [TactileImpulseEvent])
            switch tool {
            case .pinchCrush:
                result = TactilePhysicsEngine.applyPinchForce(
                    state: state,
                    pressureDelta: delta * 0.45,
                    fingerX: fingerX,
                    fingerY: fingerY,
                    specimen: currentSpecimen
                )
            case .hinokiKnife:
                result = TactilePhysicsEngine.applyKnifeSlice(
                    state: state,
                    strokeProgressDelta: delta,
                    fingerX: fingerX,
                    fingerY: fingerY,
                    specimen: currentSpecimen
                )
            case .carvingBlade:
                result = TactilePhysicsEngine.applyCarvingStroke(
                    state: state,
                    dragDistance: delta,
                    fingerX: fingerX,
                    fingerY: fingerY,
                    specimen: currentSpecimen
                )
            case .brassSpoon:
                result = TactilePhysicsEngine.applyBrassTap(
                    state: state,
                    impactStrength: delta,
                    fingerX: fingerX,
                    fingerY: fingerY,
                    specimen: currentSpecimen
                )
            case .walnutRoller:
                result = TactilePhysicsEngine.applyRollerSweep(
                    state: state,
                    sweepDelta: delta * 0.50,
                    fingerX: fingerX,
                    fingerY: fingerY,
                    specimen: currentSpecimen
                )
            case .burstPop:
                let cellIndex = rng.nextInt(upperBound: max(1, currentSpecimen.popCellCount + 4)) - 2
                result = TactilePhysicsEngine.applyCellPop(
                    state: state,
                    cellIndex: cellIndex,
                    fingerX: fingerX,
                    fingerY: fingerY,
                    specimen: currentSpecimen
                )
            }

            state = TactilePhysicsEngine.stepFrame(
                state: result.state,
                dt: 0.016 + rng.nextUnitDouble() * 0.05,
                specimen: currentSpecimen
            )

            XCTAssertTrue(state.stressFraction.isFinite && (0.0...1.0).contains(state.stressFraction))
            XCTAssertTrue(state.fractureProgress.isFinite && (0.0...1.0).contains(state.fractureProgress))
            XCTAssertTrue((0...999).contains(state.comboCount))
            XCTAssertTrue((0...100).contains(state.tingleScore))
            XCTAssertEqual(state.poppedMask.count, currentSpecimen.popCellCount)
            XCTAssertTrue((0...currentSpecimen.popCellCount).contains(state.cellsPopped))
            XCTAssertTrue(state.elapsedSeconds.isFinite && state.elapsedSeconds >= 0.0)
            XCTAssertTrue(state.slowMoRemainingSeconds.isFinite && state.slowMoRemainingSeconds >= 0.0)
            XCTAssertTrue(state.lastFingerX.isFinite && (-1.0...1.0).contains(state.lastFingerX))
            XCTAssertTrue(state.lastFingerY.isFinite && (-1.0...1.0).contains(state.lastFingerY))
        }
    }

    func testWave4_36_RedTeamPhysicsExtremeMalformedInputsNeverCorruptBounds() throws {
        let targets = [
            NieNieCatalog.defaultSpecimen,
            try XCTUnwrap(NieNieCatalog.specimen(id: "tactile_bubble_wrap")),
            try XCTUnwrap(NieNieCatalog.specimen(id: "floral_dry_foam"))
        ]
        let extremeValues: [Double] = [.nan, .infinity, -.infinity, -1e9, 1e9, 0.0, .leastNonzeroMagnitude]

        for specimen in targets {
            var state = TactileSessionState.fresh(for: specimen, tool: specimen.primaryTool)
            for value in extremeValues {
                state = TactilePhysicsEngine.applyPinchForce(state: state, pressureDelta: value, fingerX: value, fingerY: value, specimen: specimen).state
                state = TactilePhysicsEngine.applyKnifeSlice(state: state, strokeProgressDelta: value, fingerX: value, fingerY: value, specimen: specimen).state
                state = TactilePhysicsEngine.applyCarvingStroke(state: state, dragDistance: value, fingerX: value, fingerY: value, specimen: specimen).state
                state = TactilePhysicsEngine.applyBrassTap(state: state, impactStrength: value, fingerX: value, fingerY: value, specimen: specimen).state
                state = TactilePhysicsEngine.applyRollerSweep(state: state, sweepDelta: value, fingerX: value, fingerY: value, specimen: specimen).state
                state = TactilePhysicsEngine.applyCellPop(state: state, cellIndex: -999, fingerX: value, fingerY: value, specimen: specimen).state
                state = TactilePhysicsEngine.stepFrame(state: state, dt: value, specimen: specimen)

                XCTAssertTrue(state.stressFraction.isFinite && (0.0...1.0).contains(state.stressFraction))
                XCTAssertTrue(state.fractureProgress.isFinite && (0.0...1.0).contains(state.fractureProgress))
                XCTAssertTrue((0...999).contains(state.comboCount))
                XCTAssertEqual(state.poppedMask.count, specimen.popCellCount)
                XCTAssertTrue((0...specimen.popCellCount).contains(state.cellsPopped))
            }
        }
    }

    func testWave4_37_ConcurrencyStress16WayCatalogSearchAndDailyFeaturedPlaylist() async throws {
        let baseDate = try makeUTCDate(year: 2026, month: 12, day: 27)
        let queries = ["grape", "冰", "soap", "蜂巢", "foam", "chalk", "sugar", ""]

        let allValid = await withTaskGroup(of: Bool.self, returning: Bool.self) { group in
            for worker in 0..<16 {
                let query = queries[worker % queries.count]
                let targetDate = baseDate.addingTimeInterval(Double(worker) * 86_400.0)
                group.addTask {
                    let hits = NieNieCatalog.searchSpecimens(query: query)
                    let playlist = NieNieCatalog.dailyFeaturedPlaylist(on: targetDate)
                    let roundTrip = NieNieCatalog.playlist(for: playlist.rawValue)
                    let featured = NieNieCatalog.dailyFeaturedSpecimen(for: targetDate)
                    return hits.isEmpty == false
                        && roundTrip == playlist
                        && playlist.resolvedSpecimens().count == 5
                        && featured.id.isEmpty == false
                }
            }

            var success = true
            for await outcome in group {
                if outcome == false {
                    success = false
                }
            }
            return success
        }

        XCTAssertTrue(allValid)
    }

    func testWave4_38_ConcurrencyStress16WayBinauralOfflineSynthesisAcrossAllEQAndPanExtremes() async {
        let eqPresets = BinauralEQPreset.allCases
        let pans: [Double] = [-1.0, -0.35, 0.35, 1.0]
        let profiles = AcousticProfile.allCases

        let passedWorkers = await withTaskGroup(of: Bool.self, returning: Int.self) { group in
            for worker in 0..<16 {
                let eq = eqPresets[worker / 4]
                let pan = pans[worker % 4]
                let profile = profiles[worker % profiles.count]

                group.addTask {
                    let settings = NieNieAudioSettings(
                        asmrVolume: 0.95,
                        roomAmbienceVolume: 0.0,
                        binauralWidth: 1.0,
                        earProximityBoost: 0.75,
                        mixWithOtherAudio: true,
                        muted: false
                    )
                    let engine = BinauralASMREngine(
                        initialStudio: .midnightSlate,
                        initialSettings: settings,
                        autoStart: false,
                        allowHardwareOutput: false
                    )
                    engine.setEQPreset(eq)
                    let impulse = TactileImpulseEvent(
                        kind: .brassTap,
                        intensity: 0.92,
                        pan: pan,
                        pitchOffset: 0.0,
                        shardSpawnCount: 8,
                        dustBurstCount: 8
                    )
                    engine.triggerEvent(impulse, profile: profile, hardness: 0.85, wetness: 0.35)
                    let rendered = engine.renderOfflineFrames(1024)

                    let leftEnergy = rms(rendered.left)
                    let rightEnergy = rms(rendered.right)
                    guard rendered.left.count == 1024,
                          rendered.right.count == 1024,
                          allFinite(rendered.left),
                          allFinite(rendered.right),
                          leftEnergy + rightEnergy > 0.0005 else {
                        return false
                    }
                    if pan <= -0.95 {
                        return leftEnergy > rightEnergy
                    }
                    if pan >= 0.95 {
                        return rightEnergy > leftEnergy
                    }
                    return true
                }
            }

            var count = 0
            for await ok in group where ok {
                count += 1
            }
            return count
        }

        XCTAssertEqual(passedWorkers, 16)
    }

    func testWave4_39_ConcurrencyStress16WayPhysicsAndMonograph20Markdown() async {
        let specimens = Array(NieNieCatalog.specimens.prefix(16))
        let eqPresets = BinauralEQPreset.allCases

        let passedWorkers = await withTaskGroup(of: Bool.self, returning: Int.self) { group in
            for idx in 0..<16 {
                let specimen = specimens[idx % specimens.count]
                let eq = eqPresets[idx % eqPresets.count]
                let lang: NieNieLanguage = (idx % 2 == 0) ? .zhHans : .en

                group.addTask {
                    var state = TactileSessionState.fresh(for: specimen, tool: .pinchCrush)
                    for _ in 0..<18 {
                        let step = TactilePhysicsEngine.applyPinchForce(
                            state: state,
                            pressureDelta: 0.16,
                            fingerX: 0.2,
                            fingerY: -0.1,
                            specimen: specimen
                        )
                        state = step.state
                        if state.isDestroyed { break }
                    }
                    let record = makeSampleRecord(
                        specimenID: specimen.id,
                        tool: .pinchCrush,
                        studio: .midnightSlate,
                        tingleScore: max(1, state.tingleScore),
                        comboPeak: max(1, state.comboCount)
                    )
                    let md = NieNieCardRenderer.renderSingleSessionMarkdown(
                        record: record,
                        specimen: specimen,
                        language: lang,
                        eqPreset: eq
                    )
                    return state.stressFraction.isFinite
                        && md.contains(eq.rawValue)
                        && md.contains(specimen.name(isChinese: lang.isChinese))
                }
            }

            var count = 0
            for await ok in group where ok {
                count += 1
            }
            return count
        }

        XCTAssertEqual(passedWorkers, 16)
    }

    func testWave4_40_StoreKit2CatalogInvariantExact22ProItemsPlus1VaultPassEquals23SKUs() throws {
        XCTAssertEqual(NieNieCatalog.specimens.count, 34)
        XCTAssertEqual(NieNieCatalog.freeSpecimens.count, 12)
        XCTAssertEqual(NieNieCatalog.premiumSpecimens.count, 22)

        for free in NieNieCatalog.freeSpecimens {
            XCTAssertTrue(free.isFree)
            XCTAssertNil(free.iapProductID)
            XCTAssertEqual(free.priceUSD, 0.0, accuracy: 0.0001)
        }

        var proSKUs = Set<String>()
        for pro in NieNieCatalog.premiumSpecimens {
            XCTAssertFalse(pro.isFree)
            let productID = try XCTUnwrap(pro.iapProductID)
            XCTAssertEqual(productID, "com.kzg.nienie.item.\(pro.id)")
            XCTAssertEqual(pro.priceUSD, 0.99, accuracy: 0.0001)
            XCTAssertEqual(NieNieCatalog.specimen(forProductID: productID)?.id, pro.id)
            proSKUs.insert(productID)
        }
        XCTAssertEqual(proSKUs.count, 22)

        let vaultSKU = NieNieCatalog.allAccessProductID
        XCTAssertEqual(vaultSKU, "com.kzg.nienie.vault.all")
        XCTAssertEqual(NieNieCatalog.allAccessPriceUSD, 4.99, accuracy: 0.0001)
        XCTAssertFalse(proSKUs.contains(vaultSKU))

        let allSKUs = NieNieCatalog.allIAPProductIDs
        XCTAssertEqual(allSKUs.count, 23)
        XCTAssertEqual(Set(allSKUs).count, 23)
        XCTAssertEqual(Set(allSKUs), proSKUs.union([vaultSKU]))
    }

    @MainActor
    func testWave4_41_WidgetKit20SixFamiliesAndDailyPlaylistDeepLinkContractEndToEnd() throws {
        // Verify WidgetKit 2.0 6-family mini-pip invariant sums to exact 34 specimens
        XCTAssertEqual(SpecimenFamily.allCases.count, 6)
        let familyTotal = SpecimenFamily.allCases.reduce(0) { partial, family in
            XCTAssertGreaterThan(family.accentHex, 0)
            XCTAssertFalse(family.shortTitle(isChinese: true).isEmpty)
            XCTAssertFalse(family.shortTitle(isChinese: false).isEmpty)
            return partial + NieNieCatalog.specimens(in: family).count
        }
        XCTAssertEqual(familyTotal, 34)

        // Verify every daily featured playlist deepLinkURL launches cleanly inside NieNieViewModel
        let baseDate = try makeUTCDate(year: 2026, month: 12, day: 27)
        var routedPlaylists = Set<ASMRPlaylistPreset>()
        for offset in 0..<4 {
            let dir = try makeTempDirectory()
            let vm = NieNieViewModel(storageDirectory: dir, enableHardwareAudio: false)
            let day = baseDate.addingTimeInterval(Double(offset) * 86_400.0)
            let featured = NieNieCatalog.dailyFeaturedPlaylist(on: day)

            vm.handleDeepLink(featured.deepLinkURL)
            XCTAssertEqual(vm.activePlaylist, featured)
            XCTAssertTrue(vm.endlessFlowEnabled)
            XCTAssertEqual(vm.eqPreset.rawValue, featured.preferredEQRawValue)
            XCTAssertTrue(vm.selectedSpecimen.isFree)
            routedPlaylists.insert(featured)
        }
        XCTAssertEqual(routedPlaylists, Set(ASMRPlaylistPreset.allCases))
    }
}
