import Foundation

// MARK: - Specimen Family

public enum SpecimenFamily: String, CaseIterable, Codable, Hashable, Identifiable, Sendable {
    case frostIce
    case sugarGlass
    case mineralChalk
    case botanicalCrisp
    case soapWax
    case foamSlime

    public var id: String { rawValue }

    public var titleEN: String {
        switch self {
        case .frostIce: return "Frost & Ice"
        case .sugarGlass: return "Sugar & Glaze"
        case .mineralChalk: return "Mineral & Chalk"
        case .botanicalCrisp: return "Botanical Crisp"
        case .soapWax: return "Soap & Wax"
        case .foamSlime: return "Foam & Sand"
        }
    }

    public var titleZH: String {
        switch self {
        case .frostIce: return "冰霜冻物"
        case .sugarGlass: return "焦糖脆壳"
        case .mineralChalk: return "矿物粉瓷"
        case .botanicalCrisp: return "植萃酥脆"
        case .soapWax: return "香皂火漆"
        case .foamSlime: return "发泡流沙"
        }
    }

    public var shortTitleEN: String {
        switch self {
        case .frostIce: return "Frost"
        case .sugarGlass: return "Sugar"
        case .mineralChalk: return "Mineral"
        case .botanicalCrisp: return "Botanical"
        case .soapWax: return "Soap"
        case .foamSlime: return "Foam"
        }
    }

    public var shortTitleZH: String {
        switch self {
        case .frostIce: return "冰霜"
        case .sugarGlass: return "糖壳"
        case .mineralChalk: return "矿物"
        case .botanicalCrisp: return "植萃"
        case .soapWax: return "皂蜡"
        case .foamSlime: return "发泡"
        }
    }

    public var systemImage: String {
        switch self {
        case .frostIce: return "snowflake"
        case .sugarGlass: return "sparkles"
        case .mineralChalk: return "mountain.2.fill"
        case .botanicalCrisp: return "leaf.fill"
        case .soapWax: return "drop.fill"
        case .foamSlime: return "circle.hexagongrid.fill"
        }
    }

    public var accentHex: UInt32 {
        switch self {
        case .frostIce: return 0x6EC4D8
        case .sugarGlass: return 0xD89B48
        case .mineralChalk: return 0xC8BDB2
        case .botanicalCrisp: return 0x6AA36B
        case .soapWax: return 0xA984C4
        case .foamSlime: return 0x58B29A
        }
    }

    public func title(isChinese: Bool) -> String {
        isChinese ? titleZH : titleEN
    }

    public func shortTitle(isChinese: Bool) -> String {
        isChinese ? shortTitleZH : shortTitleEN
    }
}

// MARK: - Tactile Tool

public enum TactileTool: String, CaseIterable, Codable, Hashable, Identifiable, Sendable {
    case pinchCrush
    case hinokiKnife
    case carvingBlade
    case brassSpoon
    case walnutRoller
    case burstPop

    public var id: String { rawValue }

    public var titleEN: String {
        switch self {
        case .pinchCrush: return "Pinch & Crush"
        case .hinokiKnife: return "Damascus Slice"
        case .carvingBlade: return "Artisan Carve"
        case .brassSpoon: return "Brass Tap"
        case .walnutRoller: return "Walnut Roller"
        case .burstPop: return "Pop & Burst"
        }
    }

    public var titleZH: String {
        switch self {
        case .pinchCrush: return "双指捏碎"
        case .hinokiKnife: return "薄刃切片"
        case .carvingBlade: return "刻刀卷屑"
        case .brassSpoon: return "黄铜敲裂"
        case .walnutRoller: return "压滚碾碎"
        case .burstPop: return "逐粒爆破"
        }
    }

    public var shortTitleEN: String {
        switch self {
        case .pinchCrush: return "Pinch"
        case .hinokiKnife: return "Slice"
        case .carvingBlade: return "Carve"
        case .brassSpoon: return "Tap"
        case .walnutRoller: return "Roller"
        case .burstPop: return "Pop"
        }
    }

    public var shortTitleZH: String {
        switch self {
        case .pinchCrush: return "捏碎"
        case .hinokiKnife: return "切片"
        case .carvingBlade: return "刻削"
        case .brassSpoon: return "敲裂"
        case .walnutRoller: return "压滚"
        case .burstPop: return "爆破"
        }
    }

    public var actionVerbEN: String {
        switch self {
        case .pinchCrush: return "Squeeze"
        case .hinokiKnife: return "Slice"
        case .carvingBlade: return "Carve"
        case .brassSpoon: return "Tap"
        case .walnutRoller: return "Roll"
        case .burstPop: return "Pop"
        }
    }

    public var actionVerbZH: String {
        switch self {
        case .pinchCrush: return "捏压"
        case .hinokiKnife: return "切下"
        case .carvingBlade: return "削卷"
        case .brassSpoon: return "轻敲"
        case .walnutRoller: return "碾滚"
        case .burstPop: return "按爆"
        }
    }

    public var systemImage: String {
        switch self {
        case .pinchCrush: return "arrow.down.right.and.arrow.up.left"
        case .hinokiKnife: return "scissors"
        case .carvingBlade: return "paintbrush.pointed.fill"
        case .brassSpoon: return "hammer.fill"
        case .walnutRoller: return "cylinder.fill"
        case .burstPop: return "circle.grid.3x3.fill"
        }
    }

    public var gestureHintEN: String {
        switch self {
        case .pinchCrush: return "Hold or pinch inward to build fracture tension until shatter"
        case .hinokiKnife: return "Draw cleanly across the specimen to carve even acoustic slices"
        case .carvingBlade: return "Glide smoothly across the surface to peel translucent curls"
        case .brassSpoon: return "Tap crisp strikes to spread hairline cracks and shatter the shell"
        case .walnutRoller: return "Roll steadily back and forth to sweep waves of dense crackle"
        case .burstPop: return "Tap individual cells left-to-right for stereo binaural pops"
        }
    }

    public var gestureHintZH: String {
        switch self {
        case .pinchCrush: return "按住或双指内捏蓄力，听裂纹蔓延直至瞬间粉碎"
        case .hinokiKnife: return "沿标本利落划过，感受薄刃切落与清脆双耳声响"
        case .carvingBlade: return "贴合表面平顺推刀，削出层层薄脆卷屑与轻沙声"
        case .brassSpoon: return "用黄铜匙背轻敲表面，震出蛛网裂纹并瞬间破壳"
        case .walnutRoller: return "来回匀速滚压标本，触发连绵起伏的颗粒脆响波"
        case .burstPop: return "左右逐粒轻点气泡与果粒，体验立体双耳连环爆破"
        }
    }

    public func title(isChinese: Bool) -> String {
        isChinese ? titleZH : titleEN
    }

    public func shortTitle(isChinese: Bool) -> String {
        isChinese ? shortTitleZH : shortTitleEN
    }

    public func actionVerb(isChinese: Bool) -> String {
        isChinese ? actionVerbZH : actionVerbEN
    }

    public func gestureHint(isChinese: Bool) -> String {
        isChinese ? gestureHintZH : gestureHintEN
    }
}

// MARK: - Acoustic Profile (12 Physical Material Sound Models)

public enum AcousticProfile: String, CaseIterable, Codable, Hashable, Identifiable, Sendable {
    case crystalIce
    case frozenFruit
    case sugarGlass
    case wetHoneycomb
    case powderyChalk
    case crispyBakery
    case soapCarving
    case granularSand
    case crispBotanical
    case airyFoam
    case bubblePop
    case ceramicMineral

    public var id: String { rawValue }

    public var titleEN: String {
        switch self {
        case .crystalIce: return "Crystal Ice"
        case .frozenFruit: return "Frosted Fruit"
        case .sugarGlass: return "Sugar Glass"
        case .wetHoneycomb: return "Wet Honeycomb"
        case .powderyChalk: return "Powdery Chalk"
        case .crispyBakery: return "Crispy Bakery"
        case .soapCarving: return "Soap Carving"
        case .granularSand: return "Granular Sand"
        case .crispBotanical: return "Crisp Botanical"
        case .airyFoam: return "Airy Floral Foam"
        case .bubblePop: return "Polymer Bubble Pop"
        case .ceramicMineral: return "Vitreous Mineral"
        }
    }

    public var titleZH: String {
        switch self {
        case .crystalIce: return "极寒冰晶"
        case .frozenFruit: return "冻果脆汁"
        case .sugarGlass: return "玻璃糖壳"
        case .wetHoneycomb: return "湿润蜂巢"
        case .powderyChalk: return "细腻粉块"
        case .crispyBakery: return "酥皮烘焙"
        case .soapCarving: return "丝滑切皂"
        case .granularSand: return "流沙沙响"
        case .crispBotanical: return "清脆植萃"
        case .airyFoam: return "微孔花泥"
        case .bubblePop: return "弹脆气泡"
        case .ceramicMineral: return "薄瓷矿晶"
        }
    }

    public var dominantFrequencyBandLabel: String {
        switch self {
        case .crystalIce: return "1.8–9.5 kHz"
        case .frozenFruit: return "0.8–11.0 kHz"
        case .sugarGlass: return "3.0–12.0 kHz"
        case .wetHoneycomb: return "0.4–3.8 kHz"
        case .powderyChalk: return "0.2–7.5 kHz"
        case .crispyBakery: return "0.9–6.2 kHz"
        case .soapCarving: return "2.8–9.5 kHz"
        case .granularSand: return "1.6–6.8 kHz"
        case .crispBotanical: return "0.3–4.6 kHz"
        case .airyFoam: return "0.7–8.4 kHz"
        case .bubblePop: return "0.2–4.2 kHz"
        case .ceramicMineral: return "2.4–8.2 kHz"
        }
    }

    public func title(isChinese: Bool) -> String {
        isChinese ? titleZH : titleEN
    }
}

// MARK: - Specimen Geometry Kind (34 Distinct Procedural 3D Forms)

public enum SpecimenGeometryKind: String, CaseIterable, Codable, Hashable, Sendable {
    case frostedGrape
    case crystalCube
    case hawthornSkewer
    case honeycombHex
    case chocolateDome
    case powderCompact
    case cremeBruleeDish
    case baguetteLoaf
    case saltBlock
    case mapleLeaf
    case bubbleSheet
    case sandBrick
    case strawberry
    case berryCluster
    case passionfruit
    case iciclePrism
    case honeyJelly
    case kohakutouJewel
    case macaron
    case croissant
    case cacaoBar
    case mangoSlices
    case chalkBlock
    case porcelainBowl
    case quartzGeode
    case wetClayBrick
    case soapBar
    case cucumber
    case apple
    case lotusPod
    case macadamiaNut
    case waxSeal
    case floamSlime
    case floralFoam
}

// MARK: - Studio Environment (4 Acoustic Soundstages)

public enum StudioEnvironment: String, CaseIterable, Codable, Hashable, Identifiable, Sendable {
    case midnightSlate
    case kyotoHinoki
    case patisserieMarble
    case velvetBooth

    public var id: String { rawValue }

    public var titleEN: String {
        switch self {
        case .midnightSlate: return "Midnight Slate"
        case .kyotoHinoki: return "Kyoto Hinoki"
        case .patisserieMarble: return "Patisserie Marble"
        case .velvetBooth: return "Velvet Booth"
        }
    }

    public var titleZH: String {
        switch self {
        case .midnightSlate: return "暗夜岩板"
        case .kyotoHinoki: return "京都桧木"
        case .patisserieMarble: return "法式大理石"
        case .velvetBooth: return "丝绒录音室"
        }
    }

    public var subtitleEN: String {
        switch self {
        case .midnightSlate: return "Obsidian slate plinth with dramatic key rim light & crisp silence"
        case .kyotoHinoki: return "Warm cypress cutting board with distant Kyoto garden stillness"
        case .patisserieMarble: return "Honed Carrara marble counter with bright atelier acoustics"
        case .velvetBooth: return "Binaural near-field velvet acoustic booth with plush warmth"
        }
    }

    public var subtitleZH: String {
        switch self {
        case .midnightSlate: return "深邃哑光岩板台面，高反差聚光与极致静音底噪"
        case .kyotoHinoki: return "温润日本桧木砧板，伴随极轻远的京都微雨空气感"
        case .patisserieMarble: return "细腻卡拉拉大理石甜点台，通透清亮的高频反射"
        case .velvetBooth: return "近场双耳绒面消声棚，营造耳畔级包裹感与温暖声场"
        }
    }

    public var systemImage: String {
        switch self {
        case .midnightSlate: return "moon.stars.fill"
        case .kyotoHinoki: return "leaf.circle.fill"
        case .patisserieMarble: return "sun.max.fill"
        case .velvetBooth: return "headphones"
        }
    }

    public var backdropHex: UInt32 {
        switch self {
        case .midnightSlate: return 0x0E0D10
        case .kyotoHinoki: return 0x1E1813
        case .patisserieMarble: return 0x262422
        case .velvetBooth: return 0x161018
        }
    }

    public var keyLightKelvin: Double {
        switch self {
        case .midnightSlate: return 5400.0
        case .kyotoHinoki: return 3900.0
        case .patisserieMarble: return 5800.0
        case .velvetBooth: return 3400.0
        }
    }

    public func title(isChinese: Bool) -> String {
        isChinese ? titleZH : titleEN
    }

    public func subtitle(isChinese: Bool) -> String {
        isChinese ? subtitleZH : subtitleEN
    }
}

// MARK: - Graphics Quality Tier (3-Tier Thermal & Frame-Rate Control)

public enum GraphicsQualityTier: String, CaseIterable, Codable, Hashable, Identifiable, Sendable {
    case eco30
    case balanced60
    case studioAA

    public var id: String { rawValue }

    public var preferredFramesPerSecond: Int {
        switch self {
        case .eco30: return 30
        case .balanced60: return 60
        case .studioAA: return 60
        }
    }

    public var antialiasingSampleCount: Int {
        switch self {
        case .eco30: return 1
        case .balanced60: return 2
        case .studioAA: return 4
        }
    }

    public var textureResolution: Int {
        switch self {
        case .eco30: return 256
        case .balanced60: return 512
        case .studioAA: return 512
        }
    }

    public var qualityIndex: Int {
        switch self {
        case .eco30: return 0
        case .balanced60: return 1
        case .studioAA: return 2
        }
    }

    public var titleEN: String {
        switch self {
        case .eco30: return "Eco 30fps"
        case .balanced60: return "Balanced 60fps"
        case .studioAA: return "Studio 4x AA"
        }
    }

    public var titleZH: String {
        switch self {
        case .eco30: return "护温 30 帧"
        case .balanced60: return "均衡 60 帧"
        case .studioAA: return "影棚 4x 抗锯齿"
        }
    }

    public var subtitleEN: String {
        switch self {
        case .eco30: return "Cool thermal footprint & longest battery life for bedtime ASMR"
        case .balanced60: return "Silky 60fps fracture physics with crisp 2x antialiasing"
        case .studioAA: return "Maximum 4x MSAA micro-facet polish & full shard detail"
        }
    }

    public var subtitleZH: String {
        switch self {
        case .eco30: return "极低发热与持久续航，最适合睡前长时间双耳助眠"
        case .balanced60: return "流畅 60 帧碎裂物理与 2x 抗锯齿，兼顾质感与温控"
        case .studioAA: return "最高 4x 抗锯齿与全量冰晶微屑细节，展现影棚级锐度"
        }
    }

    public func title(isChinese: Bool) -> String {
        isChinese ? titleZH : titleEN
    }

    public func subtitle(isChinese: Bool) -> String {
        isChinese ? subtitleZH : subtitleEN
    }
}

// MARK: - Language & Theme Helpers

public enum NieNieLanguage: String, CaseIterable, Codable, Hashable, Identifiable, Sendable {
    case system = "system"
    case zhHans = "zh-Hans"
    case en = "en"

    public var id: String { rawValue }

    public var titleEN: String {
        switch self {
        case .system: return "Follow System"
        case .zhHans: return "简体中文"
        case .en: return "English"
        }
    }

    public var titleZH: String {
        switch self {
        case .system: return "跟随系统"
        case .zhHans: return "简体中文"
        case .en: return "English"
        }
    }

    public func title(isChinese: Bool) -> String {
        isChinese ? titleZH : titleEN
    }
}

public enum NieNieThemeMode: String, CaseIterable, Codable, Hashable, Identifiable, Sendable {
    case system = "system"
    case light = "light"
    case dark = "dark"

    public var id: String { rawValue }

    public var titleEN: String {
        switch self {
        case .system: return "System"
        case .light: return "Light"
        case .dark: return "Dark"
        }
    }

    public var titleZH: String {
        switch self {
        case .system: return "跟随系统"
        case .light: return "浅色"
        case .dark: return "深色"
        }
    }

    public func title(isChinese: Bool) -> String {
        isChinese ? titleZH : titleEN
    }
}

// MARK: - ASMR Specimen

public struct ASMRSpecimen: Codable, Hashable, Identifiable, Sendable {
    public let id: String
    public let nameZH: String
    public let nameEN: String
    public let shortNameZH: String
    public let shortNameEN: String
    public let subtitleZH: String
    public let subtitleEN: String
    public let asmrNotesZH: [String]
    public let asmrNotesEN: [String]
    public let family: SpecimenFamily
    public let geometryKind: SpecimenGeometryKind
    public let acousticProfile: AcousticProfile
    public let primaryTool: TactileTool
    public let supportedTools: [TactileTool]
    public let isFree: Bool
    public let iapProductID: String?
    public let priceUSD: Double
    public let hardness: Double
    public let brittleness: Double
    public let wetness: Double
    public let primaryHex: UInt32
    public let innerHex: UInt32
    public let particleHex: UInt32
    public let popCellCount: Int
    public let defaultSliceCount: Int

    public init(
        id: String,
        nameZH: String,
        nameEN: String,
        shortNameZH: String,
        shortNameEN: String,
        subtitleZH: String,
        subtitleEN: String,
        asmrNotesZH: [String],
        asmrNotesEN: [String],
        family: SpecimenFamily,
        geometryKind: SpecimenGeometryKind,
        acousticProfile: AcousticProfile,
        primaryTool: TactileTool,
        supportedTools: [TactileTool],
        isFree: Bool,
        iapProductID: String?,
        priceUSD: Double,
        hardness: Double,
        brittleness: Double,
        wetness: Double,
        primaryHex: UInt32,
        innerHex: UInt32,
        particleHex: UInt32,
        popCellCount: Int,
        defaultSliceCount: Int
    ) {
        self.id = id
        self.nameZH = nameZH
        self.nameEN = nameEN
        self.shortNameZH = shortNameZH
        self.shortNameEN = shortNameEN
        self.subtitleZH = subtitleZH
        self.subtitleEN = subtitleEN
        self.asmrNotesZH = asmrNotesZH
        self.asmrNotesEN = asmrNotesEN
        self.family = family
        self.geometryKind = geometryKind
        self.acousticProfile = acousticProfile
        self.primaryTool = primaryTool
        var deduplicatedTools: [TactileTool] = []
        if supportedTools.contains(primaryTool) == false {
            deduplicatedTools.append(primaryTool)
        }
        for tool in supportedTools where deduplicatedTools.contains(tool) == false {
            deduplicatedTools.append(tool)
        }
        self.supportedTools = deduplicatedTools
        self.isFree = isFree
        self.iapProductID = isFree ? nil : iapProductID
        self.priceUSD = isFree ? 0.0 : max(0.0, priceUSD.isFinite ? priceUSD : 0.99)
        self.hardness = min(0.98, max(0.15, hardness.isFinite ? hardness : 0.55))
        self.brittleness = min(0.98, max(0.15, brittleness.isFinite ? brittleness : 0.70))
        self.wetness = min(1.0, max(0.0, wetness.isFinite ? wetness : 0.20))
        self.primaryHex = primaryHex
        self.innerHex = innerHex
        self.particleHex = particleHex
        self.popCellCount = min(36, max(1, popCellCount))
        self.defaultSliceCount = min(12, max(4, defaultSliceCount))
    }

    public func name(isChinese: Bool) -> String {
        isChinese ? nameZH : nameEN
    }

    public func shortName(isChinese: Bool) -> String {
        isChinese ? shortNameZH : shortNameEN
    }

    public func subtitle(isChinese: Bool) -> String {
        isChinese ? subtitleZH : subtitleEN
    }

    public func asmrNotes(isChinese: Bool) -> [String] {
        isChinese ? asmrNotesZH : asmrNotesEN
    }

    public var isMultiCell: Bool {
        popCellCount > 1
    }

    public var targetCarvingCurls: Int {
        min(14, max(6, defaultSliceCount + 2))
    }

    public var targetTapStrikes: Int {
        let base = 3.0 + (hardness * 4.2) - (brittleness * 1.4)
        return min(8, max(3, Int(base.rounded())))
    }
}

// MARK: - Tactile Session State

public struct TactileSessionState: Equatable, Codable, Sendable {
    public static let maxPoppedMaskCells: Int = 36

    public var specimenID: String
    public var activeTool: TactileTool
    public var stressFraction: Double
    public var fractureProgress: Double
    public var crackCount: Int
    public var slicesCompleted: Int
    public var shavingsCurled: Int
    public var cellsPopped: Int
    public var totalCells: Int
    public var poppedMask: [Bool]
    public var isDestroyed: Bool
    public var comboCount: Int
    public var tingleScore: Int
    public var peakDecibelNorm: Double
    public var lastFingerX: Double
    public var lastFingerY: Double
    public var elapsedSeconds: Double
    public var slowMoRemainingSeconds: Double
    public var trialSecondsRemaining: Double?

    // Continuous sub-step accumulators for smooth 60fps gesture integration across tools.
    public var sliceStrokeAccumulator: Double
    public var carveDistanceAccumulator: Double
    public var rollerWaveAccumulator: Double
    public var tapDamageAccumulator: Double

    private enum CodingKeys: String, CodingKey {
        case specimenID
        case activeTool
        case stressFraction
        case fractureProgress
        case crackCount
        case slicesCompleted
        case shavingsCurled
        case cellsPopped
        case totalCells
        case poppedMask
        case isDestroyed
        case comboCount
        case tingleScore
        case peakDecibelNorm
        case lastFingerX
        case lastFingerY
        case elapsedSeconds
        case slowMoRemainingSeconds
        case trialSecondsRemaining
        case sliceStrokeAccumulator
        case carveDistanceAccumulator
        case rollerWaveAccumulator
        case tapDamageAccumulator
    }

    public init(
        specimenID: String,
        activeTool: TactileTool,
        stressFraction: Double = 0.0,
        fractureProgress: Double = 0.0,
        crackCount: Int = 0,
        slicesCompleted: Int = 0,
        shavingsCurled: Int = 0,
        cellsPopped: Int = 0,
        totalCells: Int = 1,
        poppedMask: [Bool] = [false],
        isDestroyed: Bool = false,
        comboCount: Int = 0,
        tingleScore: Int = 0,
        peakDecibelNorm: Double = 0.0,
        lastFingerX: Double = 0.0,
        lastFingerY: Double = 0.0,
        elapsedSeconds: Double = 0.0,
        slowMoRemainingSeconds: Double = 0.0,
        trialSecondsRemaining: Double? = nil,
        sliceStrokeAccumulator: Double = 0.0,
        carveDistanceAccumulator: Double = 0.0,
        rollerWaveAccumulator: Double = 0.0,
        tapDamageAccumulator: Double = 0.0
    ) {
        let clampedCells = min(Self.maxPoppedMaskCells, max(1, totalCells))
        var normalizedMask = Array(poppedMask.prefix(clampedCells))
        if normalizedMask.count < clampedCells {
            normalizedMask.append(contentsOf: repeatElement(false, count: clampedCells - normalizedMask.count))
        }

        self.specimenID = specimenID
        self.activeTool = activeTool
        self.stressFraction = min(1.0, max(0.0, stressFraction.isFinite ? stressFraction : 0.0))
        self.fractureProgress = min(1.0, max(0.0, fractureProgress.isFinite ? fractureProgress : 0.0))
        self.crackCount = max(0, crackCount)
        self.slicesCompleted = max(0, slicesCompleted)
        self.shavingsCurled = max(0, shavingsCurled)
        self.totalCells = clampedCells
        self.poppedMask = normalizedMask
        let maskPopped = normalizedMask.filter { $0 }.count
        self.cellsPopped = min(clampedCells, max(0, max(cellsPopped, maskPopped)))
        self.isDestroyed = isDestroyed
        self.comboCount = max(0, comboCount)
        self.tingleScore = min(100, max(0, tingleScore))
        self.peakDecibelNorm = min(1.0, max(0.0, peakDecibelNorm.isFinite ? peakDecibelNorm : 0.0))
        self.lastFingerX = min(1.0, max(-1.0, lastFingerX.isFinite ? lastFingerX : 0.0))
        self.lastFingerY = min(1.0, max(-1.0, lastFingerY.isFinite ? lastFingerY : 0.0))
        self.elapsedSeconds = max(0.0, elapsedSeconds.isFinite ? elapsedSeconds : 0.0)
        self.slowMoRemainingSeconds = max(0.0, slowMoRemainingSeconds.isFinite ? slowMoRemainingSeconds : 0.0)
        if let trial = trialSecondsRemaining, trial.isFinite {
            self.trialSecondsRemaining = max(0.0, trial)
        } else {
            self.trialSecondsRemaining = nil
        }
        self.sliceStrokeAccumulator = max(0.0, sliceStrokeAccumulator.isFinite ? sliceStrokeAccumulator : 0.0)
        self.carveDistanceAccumulator = max(0.0, carveDistanceAccumulator.isFinite ? carveDistanceAccumulator : 0.0)
        self.rollerWaveAccumulator = max(0.0, rollerWaveAccumulator.isFinite ? rollerWaveAccumulator : 0.0)
        self.tapDamageAccumulator = max(0.0, tapDamageAccumulator.isFinite ? tapDamageAccumulator : 0.0)
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let specimenID = try container.decodeIfPresent(String.self, forKey: .specimenID) ?? "frozen_grape"
        let activeTool = try container.decodeIfPresent(TactileTool.self, forKey: .activeTool) ?? .pinchCrush
        let stressFraction = try container.decodeIfPresent(Double.self, forKey: .stressFraction) ?? 0.0
        let fractureProgress = try container.decodeIfPresent(Double.self, forKey: .fractureProgress) ?? 0.0
        let crackCount = try container.decodeIfPresent(Int.self, forKey: .crackCount) ?? 0
        let slicesCompleted = try container.decodeIfPresent(Int.self, forKey: .slicesCompleted) ?? 0
        let shavingsCurled = try container.decodeIfPresent(Int.self, forKey: .shavingsCurled) ?? 0
        let cellsPopped = try container.decodeIfPresent(Int.self, forKey: .cellsPopped) ?? 0
        let totalCells = try container.decodeIfPresent(Int.self, forKey: .totalCells) ?? 1
        let poppedMask = try container.decodeIfPresent([Bool].self, forKey: .poppedMask) ?? [false]
        let isDestroyed = try container.decodeIfPresent(Bool.self, forKey: .isDestroyed) ?? false
        let comboCount = try container.decodeIfPresent(Int.self, forKey: .comboCount) ?? 0
        let tingleScore = try container.decodeIfPresent(Int.self, forKey: .tingleScore) ?? 0
        let peakDecibelNorm = try container.decodeIfPresent(Double.self, forKey: .peakDecibelNorm) ?? 0.0
        let lastFingerX = try container.decodeIfPresent(Double.self, forKey: .lastFingerX) ?? 0.0
        let lastFingerY = try container.decodeIfPresent(Double.self, forKey: .lastFingerY) ?? 0.0
        let elapsedSeconds = try container.decodeIfPresent(Double.self, forKey: .elapsedSeconds) ?? 0.0
        let slowMoRemainingSeconds = try container.decodeIfPresent(Double.self, forKey: .slowMoRemainingSeconds) ?? 0.0
        let trialSecondsRemaining = try container.decodeIfPresent(Double.self, forKey: .trialSecondsRemaining)
        let sliceStrokeAccumulator = try container.decodeIfPresent(Double.self, forKey: .sliceStrokeAccumulator) ?? 0.0
        let carveDistanceAccumulator = try container.decodeIfPresent(Double.self, forKey: .carveDistanceAccumulator) ?? 0.0
        let rollerWaveAccumulator = try container.decodeIfPresent(Double.self, forKey: .rollerWaveAccumulator) ?? 0.0
        let tapDamageAccumulator = try container.decodeIfPresent(Double.self, forKey: .tapDamageAccumulator) ?? 0.0

        self.init(
            specimenID: specimenID,
            activeTool: activeTool,
            stressFraction: stressFraction,
            fractureProgress: fractureProgress,
            crackCount: crackCount,
            slicesCompleted: slicesCompleted,
            shavingsCurled: shavingsCurled,
            cellsPopped: cellsPopped,
            totalCells: totalCells,
            poppedMask: poppedMask,
            isDestroyed: isDestroyed,
            comboCount: comboCount,
            tingleScore: tingleScore,
            peakDecibelNorm: peakDecibelNorm,
            lastFingerX: lastFingerX,
            lastFingerY: lastFingerY,
            elapsedSeconds: elapsedSeconds,
            slowMoRemainingSeconds: slowMoRemainingSeconds,
            trialSecondsRemaining: trialSecondsRemaining,
            sliceStrokeAccumulator: sliceStrokeAccumulator,
            carveDistanceAccumulator: carveDistanceAccumulator,
            rollerWaveAccumulator: rollerWaveAccumulator,
            tapDamageAccumulator: tapDamageAccumulator
        )
    }

    public static func fresh(
        for specimen: ASMRSpecimen,
        tool: TactileTool? = nil,
        trialSecondsRemaining: Double? = nil
    ) -> TactileSessionState {
        let resolvedTool: TactileTool
        if let requested = tool, specimen.supportedTools.contains(requested) {
            resolvedTool = requested
        } else {
            resolvedTool = specimen.primaryTool
        }
        let cellCount = min(Self.maxPoppedMaskCells, max(1, specimen.popCellCount))
        return TactileSessionState(
            specimenID: specimen.id,
            activeTool: resolvedTool,
            totalCells: cellCount,
            poppedMask: Array(repeating: false, count: cellCount),
            trialSecondsRemaining: trialSecondsRemaining
        )
    }

    public var isTrialPreviewActive: Bool {
        trialSecondsRemaining != nil
    }

    public var isTrialExpired: Bool {
        if let remaining = trialSecondsRemaining {
            return remaining <= 0.0
        }
        return false
    }

    public var isSlowMoActive: Bool {
        slowMoRemainingSeconds > 0.001
    }

    /// Quantized 0...4 fracture visual bucket aligned with procedural PBR crack fissure textures.
    public var visualCrackBucket: Int {
        let peak = max(stressFraction, fractureProgress)
        if isDestroyed || peak >= 0.88 { return 4 }
        if peak >= 0.65 { return 3 }
        if peak >= 0.40 { return 2 }
        if peak >= 0.16 { return 1 }
        return 0
    }
}

// MARK: - Tactile Impulse Event

public struct TactileImpulseEvent: Equatable, Hashable, Codable, Sendable {
    public enum Kind: String, CaseIterable, Codable, Hashable, Sendable {
        case stressTick
        case microCrack
        case majorCrack
        case shatter
        case sliceComplete
        case carveCurl
        case brassTap
        case rollerCrush
        case cellPop
    }

    public let kind: Kind
    public let intensity: Double
    public let pan: Double
    public let pitchOffset: Double
    public let shardSpawnCount: Int
    public let dustBurstCount: Int

    public init(
        kind: Kind,
        intensity: Double,
        pan: Double = 0.0,
        pitchOffset: Double = 0.0,
        shardSpawnCount: Int = 0,
        dustBurstCount: Int = 0
    ) {
        self.kind = kind
        self.intensity = min(1.0, max(0.0, intensity.isFinite ? intensity : 0.5))
        self.pan = min(1.0, max(-1.0, pan.isFinite ? pan : 0.0))
        self.pitchOffset = min(1.0, max(-1.0, pitchOffset.isFinite ? pitchOffset : 0.0))
        self.shardSpawnCount = max(0, shardSpawnCount)
        self.dustBurstCount = max(0, dustBurstCount)
    }
}

// MARK: - Completed Crush Record

public struct CompletedCrushRecord: Codable, Hashable, Identifiable, Sendable {
    public let id: UUID
    public let specimenID: String
    public let toolRawValue: String
    public let studioRawValue: String
    public let tingleScore: Int
    public let comboPeak: Int
    public let crackCount: Int
    public let slicesCompleted: Int
    public let durationSeconds: Double
    public let createdAt: Date
    public var isPinnedFavorite: Bool

    public init(
        id: UUID = UUID(),
        specimenID: String,
        toolRawValue: String,
        studioRawValue: String,
        tingleScore: Int,
        comboPeak: Int,
        crackCount: Int,
        slicesCompleted: Int,
        durationSeconds: Double,
        createdAt: Date = Date(),
        isPinnedFavorite: Bool = false
    ) {
        self.id = id
        self.specimenID = specimenID
        self.toolRawValue = toolRawValue
        self.studioRawValue = studioRawValue
        self.tingleScore = min(100, max(0, tingleScore))
        self.comboPeak = max(0, comboPeak)
        self.crackCount = max(0, crackCount)
        self.slicesCompleted = max(0, slicesCompleted)
        self.durationSeconds = max(0.1, durationSeconds.isFinite ? durationSeconds : 1.0)
        self.createdAt = createdAt.timeIntervalSince1970.isFinite ? createdAt : Date()
        self.isPinnedFavorite = isPinnedFavorite
    }

    public var tool: TactileTool {
        TactileTool(rawValue: toolRawValue) ?? .pinchCrush
    }

    public var studio: StudioEnvironment {
        StudioEnvironment(rawValue: studioRawValue) ?? .midnightSlate
    }
}

// MARK: - Audio Settings

public struct NieNieAudioSettings: Codable, Equatable, Hashable, Sendable {
    public var asmrVolume: Double
    public var roomAmbienceVolume: Double
    public var binauralWidth: Double
    public var earProximityBoost: Double
    public var mixWithOtherAudio: Bool
    public var muted: Bool

    private enum CodingKeys: String, CodingKey {
        case asmrVolume
        case roomAmbienceVolume
        case binauralWidth
        case earProximityBoost
        case mixWithOtherAudio
        case muted
    }

    public init(
        asmrVolume: Double = 0.90,
        roomAmbienceVolume: Double = 0.35,
        binauralWidth: Double = 0.92,
        earProximityBoost: Double = 0.72,
        mixWithOtherAudio: Bool = true,
        muted: Bool = false
    ) {
        self.asmrVolume = min(1.0, max(0.0, asmrVolume.isFinite ? asmrVolume : 0.90))
        self.roomAmbienceVolume = min(1.0, max(0.0, roomAmbienceVolume.isFinite ? roomAmbienceVolume : 0.35))
        self.binauralWidth = min(1.0, max(0.0, binauralWidth.isFinite ? binauralWidth : 0.92))
        self.earProximityBoost = min(1.0, max(0.0, earProximityBoost.isFinite ? earProximityBoost : 0.72))
        self.mixWithOtherAudio = mixWithOtherAudio
        self.muted = muted
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let asmrVolume = try container.decodeIfPresent(Double.self, forKey: .asmrVolume) ?? 0.90
        let roomAmbienceVolume = try container.decodeIfPresent(Double.self, forKey: .roomAmbienceVolume) ?? 0.35
        let binauralWidth = try container.decodeIfPresent(Double.self, forKey: .binauralWidth) ?? 0.92
        let earProximityBoost = try container.decodeIfPresent(Double.self, forKey: .earProximityBoost) ?? 0.72
        let mixWithOtherAudio = try container.decodeIfPresent(Bool.self, forKey: .mixWithOtherAudio) ?? true
        let muted = try container.decodeIfPresent(Bool.self, forKey: .muted) ?? false
        self.init(
            asmrVolume: asmrVolume,
            roomAmbienceVolume: roomAmbienceVolume,
            binauralWidth: binauralWidth,
            earProximityBoost: earProximityBoost,
            mixWithOtherAudio: mixWithOtherAudio,
            muted: muted
        )
    }

    public static let defaultSettings = NieNieAudioSettings()
}

// MARK: - App Preferences

public struct NieNiePreferences: Codable, Equatable, Hashable, Sendable {
    public var languageRawValue: String
    public var themeModeRawValue: String
    public var studioRawValue: String
    public var qualityTierRawValue: String
    public var hapticsEnabled: Bool
    public var slowMoOnShatter: Bool
    public var showSpectrogram: Bool
    public var selectedSpecimenID: String
    public var hasCompletedOnboarding: Bool

    private enum CodingKeys: String, CodingKey {
        case languageRawValue
        case themeModeRawValue
        case studioRawValue
        case qualityTierRawValue
        case hapticsEnabled
        case slowMoOnShatter
        case showSpectrogram
        case selectedSpecimenID
        case hasCompletedOnboarding
    }

    public init(
        languageRawValue: String = NieNieLanguage.system.rawValue,
        themeModeRawValue: String = NieNieThemeMode.system.rawValue,
        studioRawValue: String = StudioEnvironment.midnightSlate.rawValue,
        qualityTierRawValue: String = GraphicsQualityTier.balanced60.rawValue,
        hapticsEnabled: Bool = true,
        slowMoOnShatter: Bool = true,
        showSpectrogram: Bool = true,
        selectedSpecimenID: String = "frozen_grape",
        hasCompletedOnboarding: Bool = false
    ) {
        self.languageRawValue = languageRawValue
        self.themeModeRawValue = themeModeRawValue
        self.studioRawValue = StudioEnvironment(rawValue: studioRawValue)?.rawValue ?? StudioEnvironment.midnightSlate.rawValue
        self.qualityTierRawValue = GraphicsQualityTier(rawValue: qualityTierRawValue)?.rawValue ?? GraphicsQualityTier.balanced60.rawValue
        self.hapticsEnabled = hapticsEnabled
        self.slowMoOnShatter = slowMoOnShatter
        self.showSpectrogram = showSpectrogram
        self.selectedSpecimenID = selectedSpecimenID
        self.hasCompletedOnboarding = hasCompletedOnboarding
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let languageRawValue = try container.decodeIfPresent(String.self, forKey: .languageRawValue) ?? NieNieLanguage.system.rawValue
        let themeModeRawValue = try container.decodeIfPresent(String.self, forKey: .themeModeRawValue) ?? NieNieThemeMode.system.rawValue
        let studioRawValue = try container.decodeIfPresent(String.self, forKey: .studioRawValue) ?? StudioEnvironment.midnightSlate.rawValue
        let qualityTierRawValue = try container.decodeIfPresent(String.self, forKey: .qualityTierRawValue) ?? GraphicsQualityTier.balanced60.rawValue
        let hapticsEnabled = try container.decodeIfPresent(Bool.self, forKey: .hapticsEnabled) ?? true
        let slowMoOnShatter = try container.decodeIfPresent(Bool.self, forKey: .slowMoOnShatter) ?? true
        let showSpectrogram = try container.decodeIfPresent(Bool.self, forKey: .showSpectrogram) ?? true
        let selectedSpecimenID = try container.decodeIfPresent(String.self, forKey: .selectedSpecimenID) ?? "frozen_grape"
        let hasCompletedOnboarding = try container.decodeIfPresent(Bool.self, forKey: .hasCompletedOnboarding) ?? false
        self.init(
            languageRawValue: languageRawValue,
            themeModeRawValue: themeModeRawValue,
            studioRawValue: studioRawValue,
            qualityTierRawValue: qualityTierRawValue,
            hapticsEnabled: hapticsEnabled,
            slowMoOnShatter: slowMoOnShatter,
            showSpectrogram: showSpectrogram,
            selectedSpecimenID: selectedSpecimenID,
            hasCompletedOnboarding: hasCompletedOnboarding
        )
    }

    public var studio: StudioEnvironment {
        get { StudioEnvironment(rawValue: studioRawValue) ?? .midnightSlate }
        set { studioRawValue = newValue.rawValue }
    }

    public var qualityTier: GraphicsQualityTier {
        get { GraphicsQualityTier(rawValue: qualityTierRawValue) ?? .balanced60 }
        set { qualityTierRawValue = newValue.rawValue }
    }

    public var language: NieNieLanguage {
        get { NieNieLanguage(rawValue: languageRawValue) ?? .system }
        set { languageRawValue = newValue.rawValue }
    }

    public var themeMode: NieNieThemeMode {
        get { NieNieThemeMode(rawValue: themeModeRawValue) ?? .system }
        set { themeModeRawValue = newValue.rawValue }
    }

    public var resolvedIsChinese: Bool {
        let lower = languageRawValue.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if lower.hasPrefix("zh") {
            return true
        }
        if lower.hasPrefix("en") {
            return false
        }
        let preferred = Locale.preferredLanguages.first?.lowercased() ?? "en"
        return preferred.hasPrefix("zh")
    }

    public static let defaultPreferences = NieNiePreferences()
}

// MARK: - Vault Entitlements & Progression State

public struct NieNieVaultEntitlements: Codable, Equatable, Hashable, Sendable {
    public var allAccessVaultUnlocked: Bool
    public var unlockedProductIDs: Set<String>
    public var totalSpecimensCrushed: Int
    public var bestComboEver: Int
    public var favoriteSpecimenIDs: Set<String>
    public var visitedStudioRawValues: Set<String>
    public var usedToolRawValues: Set<String>
    public var slowMoTriggerCount: Int
    public var binauralWideCrushCount: Int

    private enum CodingKeys: String, CodingKey {
        case allAccessVaultUnlocked
        case unlockedProductIDs
        case totalSpecimensCrushed
        case bestComboEver
        case favoriteSpecimenIDs
        case visitedStudioRawValues
        case usedToolRawValues
        case slowMoTriggerCount
        case binauralWideCrushCount
    }

    public init(
        allAccessVaultUnlocked: Bool = false,
        unlockedProductIDs: Set<String> = [],
        totalSpecimensCrushed: Int = 0,
        bestComboEver: Int = 0,
        favoriteSpecimenIDs: Set<String> = [],
        visitedStudioRawValues: Set<String> = [],
        usedToolRawValues: Set<String> = [],
        slowMoTriggerCount: Int = 0,
        binauralWideCrushCount: Int = 0
    ) {
        self.allAccessVaultUnlocked = allAccessVaultUnlocked
        self.unlockedProductIDs = unlockedProductIDs
        self.totalSpecimensCrushed = max(0, totalSpecimensCrushed)
        self.bestComboEver = max(0, bestComboEver)
        self.favoriteSpecimenIDs = favoriteSpecimenIDs
        self.visitedStudioRawValues = visitedStudioRawValues
        self.usedToolRawValues = usedToolRawValues
        self.slowMoTriggerCount = max(0, slowMoTriggerCount)
        self.binauralWideCrushCount = max(0, binauralWideCrushCount)
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let allAccessVaultUnlocked = try container.decodeIfPresent(Bool.self, forKey: .allAccessVaultUnlocked) ?? false
        let unlockedProductIDs = try container.decodeIfPresent(Set<String>.self, forKey: .unlockedProductIDs) ?? []
        let totalSpecimensCrushed = try container.decodeIfPresent(Int.self, forKey: .totalSpecimensCrushed) ?? 0
        let bestComboEver = try container.decodeIfPresent(Int.self, forKey: .bestComboEver) ?? 0
        let favoriteSpecimenIDs = try container.decodeIfPresent(Set<String>.self, forKey: .favoriteSpecimenIDs) ?? []
        let visitedStudioRawValues = try container.decodeIfPresent(Set<String>.self, forKey: .visitedStudioRawValues) ?? []
        let usedToolRawValues = try container.decodeIfPresent(Set<String>.self, forKey: .usedToolRawValues) ?? []
        let slowMoTriggerCount = try container.decodeIfPresent(Int.self, forKey: .slowMoTriggerCount) ?? 0
        let binauralWideCrushCount = try container.decodeIfPresent(Int.self, forKey: .binauralWideCrushCount) ?? 0
        self.init(
            allAccessVaultUnlocked: allAccessVaultUnlocked,
            unlockedProductIDs: unlockedProductIDs,
            totalSpecimensCrushed: totalSpecimensCrushed,
            bestComboEver: bestComboEver,
            favoriteSpecimenIDs: favoriteSpecimenIDs,
            visitedStudioRawValues: visitedStudioRawValues,
            usedToolRawValues: usedToolRawValues,
            slowMoTriggerCount: slowMoTriggerCount,
            binauralWideCrushCount: binauralWideCrushCount
        )
    }

    public static let starter = NieNieVaultEntitlements()
}

// MARK: - Achievements (16 Tactile ASMR Milestones)

public enum NieNieAchievement: String, CaseIterable, Codable, Hashable, Identifiable, Sendable {
    case firstCrunch
    case tenCrushes
    case fiftyCrushes
    case hundredCrushes
    case frostMaster
    case knifeVirtuoso
    case soapSculptor
    case sugarBreaker
    case bubblePopper
    case binauralExplorer
    case comboTwenty
    case slowMoCollector
    case allFourStudios
    case allSixTools
    case freeTwelveComplete
    case asmrGrandmaster

    public var id: String { rawValue }

    public var targetCount: Int {
        switch self {
        case .firstCrunch: return 1
        case .tenCrushes: return 10
        case .fiftyCrushes: return 50
        case .hundredCrushes: return 100
        case .frostMaster: return 5
        case .knifeVirtuoso: return 5
        case .soapSculptor: return 5
        case .sugarBreaker: return 5
        case .bubblePopper: return 5
        case .binauralExplorer: return 5
        case .comboTwenty: return 20
        case .slowMoCollector: return 5
        case .allFourStudios: return 4
        case .allSixTools: return 6
        case .freeTwelveComplete: return 12
        case .asmrGrandmaster: return 12
        }
    }

    public var titleEN: String {
        switch self {
        case .firstCrunch: return "First Crunch"
        case .tenCrushes: return "Tactile Ritual"
        case .fiftyCrushes: return "Fifty Shatters"
        case .hundredCrushes: return "Century Crusher"
        case .frostMaster: return "Frost Master"
        case .knifeVirtuoso: return "Knife Virtuoso"
        case .soapSculptor: return "Soap Sculptor"
        case .sugarBreaker: return "Sugar Breaker"
        case .bubblePopper: return "Bubble Popper"
        case .binauralExplorer: return "Binaural Explorer"
        case .comboTwenty: return "20x Tingle Flow"
        case .slowMoCollector: return "Slow-Mo Collector"
        case .allFourStudios: return "Four Soundstages"
        case .allSixTools: return "Six-Tool Artisan"
        case .freeTwelveComplete: return "Free Twelve Mastery"
        case .asmrGrandmaster: return "ASMR Grandmaster"
        }
    }

    public var titleZH: String {
        switch self {
        case .firstCrunch: return "初听脆响"
        case .tenCrushes: return "十次解压"
        case .fiftyCrushes: return "五十碎裂"
        case .hundredCrushes: return "百物粉碎"
        case .frostMaster: return "极寒冻物师"
        case .knifeVirtuoso: return "薄刃切片宗师"
        case .soapSculptor: return "刻刀卷屑匠"
        case .sugarBreaker: return "焦糖破壳师"
        case .bubblePopper: return "气泡爆破手"
        case .binauralExplorer: return "双耳声场旅人"
        case .comboTwenty: return "二十连击心流"
        case .slowMoCollector: return "慢镜碎裂家"
        case .allFourStudios: return "四大声学棚"
        case .allSixTools: return "六器全精通"
        case .freeTwelveComplete: return "十二免费全破"
        case .asmrGrandmaster: return "捏捏万物大宗师"
        }
    }

    public var subtitleEN: String {
        switch self {
        case .firstCrunch: return "Complete your very first 3D specimen fracture"
        case .tenCrushes: return "Complete 10 tactile ASMR sessions"
        case .fiftyCrushes: return "Complete 50 tactile ASMR sessions"
        case .hundredCrushes: return "Complete 100 tactile ASMR sessions"
        case .frostMaster: return "Fracture 5 sub-zero specimens in the Frost & Ice family"
        case .knifeVirtuoso: return "Complete 5 clean sessions using the Damascus Slice knife"
        case .soapSculptor: return "Complete 5 curling sessions with the Artisan Carve blade"
        case .sugarBreaker: return "Crack 5 brittle creations in the Sugar & Glaze family"
        case .bubblePopper: return "Complete 5 multi-cell sessions with Pop & Burst"
        case .binauralExplorer: return "Complete 5 sessions with wide stereo binaural width"
        case .comboTwenty: return "Reach a 20x uninterrupted tactile combo in one session"
        case .slowMoCollector: return "Trigger 5 dramatic shatter slow-motion windows"
        case .allFourStudios: return "Complete sessions across all 4 acoustic studio environments"
        case .allSixTools: return "Complete at least one session with each of the 6 tactile tools"
        case .freeTwelveComplete: return "Fracture all 12 completely free specimens at least once"
        case .asmrGrandmaster: return "Score 88+ Tingle Rating across 12 distinct specimens"
        }
    }

    public var subtitleZH: String {
        switch self {
        case .firstCrunch: return "完成你的第一次 3D 实物解压粉碎体验"
        case .tenCrushes: return "累计完成 10 次沉浸式 ASMR 捏碎或切片体验"
        case .fiftyCrushes: return "累计完成 50 次沉浸式 ASMR 捏碎或切片体验"
        case .hundredCrushes: return "累计完成 100 次沉浸式 ASMR 捏碎或切片体验"
        case .frostMaster: return "完成 5 次「冰霜冻物」系列标本碎裂"
        case .knifeVirtuoso: return "使用「薄刃切片」完成 5 次完整切片"
        case .soapSculptor: return "使用「刻刀卷屑」完成 5 次完整卷屑雕刻"
        case .sugarBreaker: return "完成 5 次「焦糖脆壳」系列标本破壳"
        case .bubblePopper: return "使用「逐粒爆破」完成 5 次完整爆破解压"
        case .binauralExplorer: return "在宽广双耳立体声场下完成 5 次解压体验"
        case .comboTwenty: return "单次解压连击数达到 20 次以上"
        case .slowMoCollector: return "触发 5 次碎裂瞬间的慢动作特写镜头"
        case .allFourStudios: return "在全部 4 个声学影棚氛围中各完成一次解压"
        case .allSixTools: return "使用全部 6 款解压工具各完成一次完整体验"
        case .freeTwelveComplete: return "全部 12 件免费标本均至少完整解压一次"
        case .asmrGrandmaster: return "在 12 款不同标本上获得 88 分以上的颅内酥麻评分"
        }
    }

    public var systemImage: String {
        switch self {
        case .firstCrunch: return "sparkle"
        case .tenCrushes: return "flame.fill"
        case .fiftyCrushes: return "star.circle.fill"
        case .hundredCrushes: return "crown.fill"
        case .frostMaster: return "snowflake"
        case .knifeVirtuoso: return "scissors"
        case .soapSculptor: return "paintbrush.pointed.fill"
        case .sugarBreaker: return "sparkles"
        case .bubblePopper: return "circle.grid.3x3.fill"
        case .binauralExplorer: return "headphones"
        case .comboTwenty: return "bolt.fill"
        case .slowMoCollector: return "slowmo"
        case .allFourStudios: return "theatermasks.fill"
        case .allSixTools: return "wrench.and.screwdriver.fill"
        case .freeTwelveComplete: return "checkmark.seal.fill"
        case .asmrGrandmaster: return "trophy.fill"
        }
    }

    public func title(isChinese: Bool) -> String {
        isChinese ? titleZH : titleEN
    }

    public func subtitle(isChinese: Bool) -> String {
        isChinese ? subtitleZH : subtitleEN
    }
}

public struct NieNieAchievementProgress: Codable, Hashable, Identifiable, Sendable {
    public let achievement: NieNieAchievement
    public var currentValue: Int
    public let targetValue: Int
    public var isUnlocked: Bool
    public var unlockedAt: Date?

    public var id: String { achievement.id }

    public init(
        achievement: NieNieAchievement,
        currentValue: Int = 0,
        targetValue: Int? = nil,
        isUnlocked: Bool = false,
        unlockedAt: Date? = nil
    ) {
        let resolvedTarget = max(1, targetValue ?? achievement.targetCount)
        let clampedCurrent = max(0, currentValue)
        self.achievement = achievement
        self.currentValue = clampedCurrent
        self.targetValue = resolvedTarget
        self.isUnlocked = isUnlocked || clampedCurrent >= resolvedTarget
        self.unlockedAt = self.isUnlocked ? unlockedAt : nil
    }

    public var progressFraction: Double {
        guard targetValue > 0 else { return 0.0 }
        return min(1.0, max(0.0, Double(currentValue) / Double(targetValue)))
    }
}

// MARK: - Release Changelog Entry

public struct NieNieChangelogEntry: Codable, Hashable, Identifiable, Sendable {
    public let id: String
    public let version: String
    public let releaseDateISO: String
    public let headlineZH: String
    public let headlineEN: String
    public let highlightsZH: [String]
    public let highlightsEN: [String]

    public init(
        id: String? = nil,
        version: String,
        releaseDateISO: String,
        headlineZH: String,
        headlineEN: String,
        highlightsZH: [String],
        highlightsEN: [String]
    ) {
        self.id = id ?? version
        self.version = version
        self.releaseDateISO = releaseDateISO
        self.headlineZH = headlineZH
        self.headlineEN = headlineEN
        self.highlightsZH = highlightsZH
        self.highlightsEN = highlightsEN
    }

    public func headline(isChinese: Bool) -> String {
        isChinese ? headlineZH : headlineEN
    }

    public func highlights(isChinese: Bool) -> [String] {
        isChinese ? highlightsZH : highlightsEN
    }
}

// MARK: - Lightweight WidgetKit Snapshot (< 4 KB Codable)

public struct NieNieWidgetSnapshot: Codable, Equatable, Hashable, Sendable {
    public let updatedAt: Date
    public let totalCrushes: Int
    public let streakDays: Int
    public let bestCombo: Int
    public let unlockedSpecimensCount: Int
    public let totalSpecimensCount: Int
    public let unlockedAchievementsCount: Int
    public let totalAchievementsCount: Int
    public let lastSpecimenID: String
    public let lastSpecimenNameZH: String
    public let lastSpecimenNameEN: String
    public let lastSpecimenFamily: SpecimenFamily
    public let lastTool: TactileTool
    public let lastTingleScore: Int?
    public let lastCrushedAt: Date?
    public let preferredStudio: StudioEnvironment
    public let dailyFeaturedSpecimenID: String
    public let dailyFeaturedSpecimenNameZH: String
    public let dailyFeaturedSpecimenNameEN: String
    public let dailyFeaturedFamily: SpecimenFamily
    public let dailyFeaturedNotesZH: [String]
    public let dailyFeaturedNotesEN: [String]

    public init(
        updatedAt: Date = Date(),
        totalCrushes: Int = 0,
        streakDays: Int = 0,
        bestCombo: Int = 0,
        unlockedSpecimensCount: Int = 12,
        totalSpecimensCount: Int = 34,
        unlockedAchievementsCount: Int = 0,
        totalAchievementsCount: Int = NieNieAchievement.allCases.count,
        lastSpecimenID: String = "frozen_grape",
        lastSpecimenNameZH: String = "极寒冻青提",
        lastSpecimenNameEN: String = "Frosted Emerald Grape",
        lastSpecimenFamily: SpecimenFamily = .frostIce,
        lastTool: TactileTool = .pinchCrush,
        lastTingleScore: Int? = nil,
        lastCrushedAt: Date? = nil,
        preferredStudio: StudioEnvironment = .midnightSlate,
        dailyFeaturedSpecimenID: String = "frozen_grape",
        dailyFeaturedSpecimenNameZH: String = "极寒冻青提",
        dailyFeaturedSpecimenNameEN: String = "Frosted Emerald Grape",
        dailyFeaturedFamily: SpecimenFamily = .frostIce,
        dailyFeaturedNotesZH: [String] = ["冰壳脆裂", "多汁爆响", "寒霜微粒"],
        dailyFeaturedNotesEN: [String] = ["Frost Shell Snap", "Juicy Crunch", "Ice Crystals"]
    ) {
        self.updatedAt = updatedAt
        self.totalCrushes = max(0, totalCrushes)
        self.streakDays = max(0, streakDays)
        self.bestCombo = max(0, bestCombo)
        self.unlockedSpecimensCount = max(0, unlockedSpecimensCount)
        self.totalSpecimensCount = max(1, totalSpecimensCount)
        self.unlockedAchievementsCount = max(0, unlockedAchievementsCount)
        self.totalAchievementsCount = max(1, totalAchievementsCount)
        self.lastSpecimenID = lastSpecimenID
        self.lastSpecimenNameZH = lastSpecimenNameZH
        self.lastSpecimenNameEN = lastSpecimenNameEN
        self.lastSpecimenFamily = lastSpecimenFamily
        self.lastTool = lastTool
        if let score = lastTingleScore {
            self.lastTingleScore = min(100, max(0, score))
        } else {
            self.lastTingleScore = nil
        }
        self.lastCrushedAt = lastCrushedAt
        self.preferredStudio = preferredStudio
        self.dailyFeaturedSpecimenID = dailyFeaturedSpecimenID
        self.dailyFeaturedSpecimenNameZH = dailyFeaturedSpecimenNameZH
        self.dailyFeaturedSpecimenNameEN = dailyFeaturedSpecimenNameEN
        self.dailyFeaturedFamily = dailyFeaturedFamily
        self.dailyFeaturedNotesZH = Array(dailyFeaturedNotesZH.prefix(3))
        self.dailyFeaturedNotesEN = Array(dailyFeaturedNotesEN.prefix(3))
    }

    public static let coldFallback = NieNieWidgetSnapshot()
}
