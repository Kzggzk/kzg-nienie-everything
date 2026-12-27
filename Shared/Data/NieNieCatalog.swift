import Foundation

// MARK: - Curated Multi-Specimen ASMR Playlists (Shared across App & WidgetKit)

public enum ASMRPlaylistPreset: String, CaseIterable, Identifiable, Codable, Hashable, Sendable {
    case frostChill
    case sweetHoney
    case deepSleep
    case bladeMaster

    public var id: String { rawValue }

    public var specimenIDs: [String] {
        switch self {
        case .frostChill:
            return [
                "frozen_grape",
                "crystal_ice_cube",
                "candied_hawthorn",
                "frozen_strawberry",
                "arctic_icicle_prism"
            ]
        case .sweetHoney:
            return [
                "raw_honeycomb",
                "creme_brulee_crust",
                "matcha_choco_shell",
                "kohakutou_crystal",
                "caramel_macaron"
            ]
        case .deepSleep:
            return [
                "velvet_pressed_powder",
                "kinetic_sand_brick",
                "autumn_maple_leaf",
                "gym_chalk_block",
                "floral_dry_foam"
            ]
        case .bladeMaster:
            return [
                "raw_honeycomb",
                "kinetic_sand_brick",
                "lavender_artisan_soap",
                "chilled_cucumber",
                "molten_wax_seal"
            ]
        }
    }

    public var symbolName: String {
        switch self {
        case .frostChill: return "snowflake"
        case .sweetHoney: return "hexagon.fill"
        case .deepSleep: return "moon.stars.fill"
        case .bladeMaster: return "scissors"
        }
    }

    public var accentHex: UInt32 {
        switch self {
        case .frostChill: return 0x5DD6E8
        case .sweetHoney: return 0xF2B249
        case .deepSleep: return 0x9B86D6
        case .bladeMaster: return 0x6EE0A8
        }
    }

    public var preferredEQRawValue: String {
        switch self {
        case .frostChill: return "subZeroCrisp"
        case .sweetHoney: return "standardMacro"
        case .deepSleep: return "deepRelaxBass"
        case .bladeMaster: return "ultraCloseWhisper"
        }
    }

    public var deepLinkURL: URL {
        URL(string: "nienie://playlist/\(rawValue)") ?? URL(fileURLWithPath: "/")
    }

    public var titleZH: String {
        switch self {
        case .frostChill: return "极寒冰感连捏"
        case .sweetHoney: return "糖壳蜜语"
        case .deepSleep: return "低频助眠专场"
        case .bladeMaster: return "刀法切皂专场"
        }
    }

    public var titleEN: String {
        switch self {
        case .frostChill: return "Sub-Zero Frost"
        case .sweetHoney: return "Honey & Sugar"
        case .deepSleep: return "Deep Sleep Mix"
        case .bladeMaster: return "Blade & Carve"
        }
    }

    public var subtitleZH: String {
        switch self {
        case .frostChill: return "冰葡萄·冰块·糖葫芦冷脆序曲"
        case .sweetHoney: return "拉丝蜂巢·焦糖脆壳·琥珀糖"
        case .deepSleep: return "粉饼沙砖·落叶干花泥低频助眠"
        case .bladeMaster: return "大马士革切片·雕花香皂卷屑"
        }
    }

    public var subtitleEN: String {
        switch self {
        case .frostChill: return "Frosted grape, glacier ice & crisp chill"
        case .sweetHoney: return "Golden honeycomb, brûlée & crystal sugar"
        case .deepSleep: return "Powder, sand brick, autumn leaf & chalk"
        case .bladeMaster: return "Damascus slicing, soap ribbons & wax"
        }
    }

    public func title(isChinese: Bool) -> String {
        isChinese ? titleZH : titleEN
    }

    public func subtitle(isChinese: Bool) -> String {
        isChinese ? subtitleZH : subtitleEN
    }

    public func title(_ language: NieNieLanguage) -> String {
        title(isChinese: Self.resolvesToChinese(language))
    }

    public func subtitle(_ language: NieNieLanguage) -> String {
        subtitle(isChinese: Self.resolvesToChinese(language))
    }

    public func resolvedSpecimens() -> [ASMRSpecimen] {
        specimenIDs.compactMap { NieNieCatalog.specimen(id: $0) }
    }

    private static func resolvesToChinese(_ language: NieNieLanguage) -> Bool {
        switch language {
        case .zhHans:
            return true
        case .en:
            return false
        case .system:
            let preferred = Locale.preferredLanguages.first?.lowercased() ?? "en"
            return preferred.hasPrefix("zh")
        }
    }
}

// MARK: - NieNie Everything 34-Specimen Tactile ASMR Catalog

public enum NieNieCatalog: Sendable {
    public static let allAccessProductID: String = "com.kzg.nienie.vault.all"
    public static let allAccessPriceUSD: Double = 4.99
    public static let singleSpecimenPriceUSD: Double = 0.99

    /// Complete 34-specimen hyper-real 3D tactile catalog: 12 Free + 22 Optional Premium ($0.99 each or $4.99 All-Access Vault).
    public static let specimens: [ASMRSpecimen] = [
        // MARK: - 12 Completely Free Specimens
        ASMRSpecimen(
            id: "frozen_grape",
            nameZH: "极寒冻青提",
            nameEN: "Frosted Emerald Grape",
            shortNameZH: "冻青提",
            shortNameEN: "Frozen Grape",
            subtitleZH: "零下十八度凝霜阳光玫瑰，薄冰壳瞬间脆裂与爆汁双段听感",
            subtitleEN: "Sub-zero frosted emerald grape with a glassy rime shell and juicy hydraulic crunch",
            asmrNotesZH: ["冰壳脆裂", "多汁爆响", "寒霜微粒"],
            asmrNotesEN: ["Frost Shell Snap", "Juicy Crunch", "Rime Crystals"],
            family: .frostIce,
            geometryKind: .frostedGrape,
            acousticProfile: .frozenFruit,
            primaryTool: .pinchCrush,
            supportedTools: [.pinchCrush, .hinokiKnife, .brassSpoon],
            isFree: true,
            iapProductID: nil,
            priceUSD: 0.0,
            hardness: 0.74,
            brittleness: 0.86,
            wetness: 0.72,
            primaryHex: 0x5C9E62,
            innerHex: 0x9ED18A,
            particleHex: 0xDFF4EE,
            popCellCount: 1,
            defaultSliceCount: 6
        ),
        ASMRSpecimen(
            id: "crystal_ice_cube",
            nameZH: "手凿水晶冰块",
            nameEN: "Hand-Carved Ice Cube",
            shortNameZH: "水晶冰块",
            shortNameEN: "Crystal Ice",
            subtitleZH: "酒吧老冰级透明实心冰块，高频模态晶响与极寒应力微鸣",
            subtitleEN: "Clear cocktail crystal cube ringing with sub-zero stress ticks and high-Q ice chimes",
            asmrNotesZH: ["极寒应力鸣", "高频冰晶响", "清冽碎溅"],
            asmrNotesEN: ["Sub-Zero Ticks", "Crystal Chime", "Glassy Shatter"],
            family: .frostIce,
            geometryKind: .crystalCube,
            acousticProfile: .crystalIce,
            primaryTool: .pinchCrush,
            supportedTools: [.pinchCrush, .brassSpoon, .carvingBlade],
            isFree: true,
            iapProductID: nil,
            priceUSD: 0.0,
            hardness: 0.92,
            brittleness: 0.94,
            wetness: 0.45,
            primaryHex: 0xB8E2F2,
            innerHex: 0xE6F7FC,
            particleHex: 0xF0FAFF,
            popCellCount: 1,
            defaultSliceCount: 5
        ),
        ASMRSpecimen(
            id: "candied_hawthorn",
            nameZH: "冰糖葫芦脆壳",
            nameEN: "Glazed Tanghulu Skewer",
            shortNameZH: "冰糖葫芦",
            shortNameEN: "Tanghulu",
            subtitleZH: "琥珀玻璃糖衣紧裹红山楂，黄铜轻敲即绽开清脆玻璃糖花",
            subtitleEN: "Mirror-hard amber sugar glass over tart ruby hawthorns that shatters like spun crystal",
            asmrNotesZH: ["玻璃糖衣", "高频清脆", "微屑星散"],
            asmrNotesEN: ["Sugar Glass", "Crisp Cascade", "Amber Shards"],
            family: .sugarGlass,
            geometryKind: .hawthornSkewer,
            acousticProfile: .sugarGlass,
            primaryTool: .brassSpoon,
            supportedTools: [.brassSpoon, .pinchCrush, .hinokiKnife],
            isFree: true,
            iapProductID: nil,
            priceUSD: 0.0,
            hardness: 0.85,
            brittleness: 0.96,
            wetness: 0.35,
            primaryHex: 0xB82D2B,
            innerHex: 0xE3B162,
            particleHex: 0xF4D99B,
            popCellCount: 1,
            defaultSliceCount: 6
        ),
        ASMRSpecimen(
            id: "raw_honeycomb",
            nameZH: "原生带蜜蜂巢",
            nameEN: "Raw Golden Honeycomb",
            shortNameZH: "原生蜂巢",
            shortNameEN: "Honeycomb",
            subtitleZH: "六角蜂蜡巢壁与琥珀原蜜交织，切压间清脆蜡响混融黏稠蜜音",
            subtitleEN: "Hexagonal raw beeswax cells brimming with wildflower honey for crisp wax snaps and lush squelch",
            asmrNotesZH: ["蜂蜡脆断", "黏稠蜜响", "六角蜂室"],
            asmrNotesEN: ["Beeswax Snap", "Viscous Honey", "Hex Cell Pop"],
            family: .sugarGlass,
            geometryKind: .honeycombHex,
            acousticProfile: .wetHoneycomb,
            primaryTool: .hinokiKnife,
            supportedTools: [.hinokiKnife, .pinchCrush, .brassSpoon, .burstPop],
            isFree: true,
            iapProductID: nil,
            priceUSD: 0.0,
            hardness: 0.42,
            brittleness: 0.54,
            wetness: 0.94,
            primaryHex: 0xD4922A,
            innerHex: 0xF2C24B,
            particleHex: 0xF8DC88,
            popCellCount: 19,
            defaultSliceCount: 8
        ),
        ASMRSpecimen(
            id: "matcha_choco_shell",
            nameZH: "宇治抹茶脆壳球",
            nameEN: "Matcha Chocolate Dome",
            shortNameZH: "抹茶脆壳",
            shortNameEN: "Matcha Shell",
            subtitleZH: "宇治一番茶调温脆皮薄壳，轻敲与双指捏压间展现细腻清脆断口",
            subtitleEN: "Tempered Uji matcha couverture dome with razor-thin snap and velvety ganache interior",
            asmrNotesZH: ["调温脆壳", "中空回响", "细腻断层"],
            asmrNotesEN: ["Tempered Snap", "Hollow Dome", "Crisp Fissure"],
            family: .sugarGlass,
            geometryKind: .chocolateDome,
            acousticProfile: .sugarGlass,
            primaryTool: .brassSpoon,
            supportedTools: [.brassSpoon, .pinchCrush, .hinokiKnife],
            isFree: true,
            iapProductID: nil,
            priceUSD: 0.0,
            hardness: 0.68,
            brittleness: 0.88,
            wetness: 0.18,
            primaryHex: 0x5B7B47,
            innerHex: 0x3C2A21,
            particleHex: 0x8BA973,
            popCellCount: 1,
            defaultSliceCount: 6
        ),
        ASMRSpecimen(
            id: "velvet_pressed_powder",
            nameZH: "丝绒烘焙粉饼",
            nameEN: "Velvet Pressed Powder",
            shortNameZH: "丝绒粉饼",
            shortNameEN: "Silk Powder",
            subtitleZH: "压实烘焙矿物质丝绒粉饼，刻刀推刮化作云雾般细腻干粉声",
            subtitleEN: "Baked mineral compact that fractures with a velvety dry thud and airy powder sift",
            asmrNotesZH: ["低沉块裂", "粉雾轻沙", "丝绒刮削"],
            asmrNotesEN: ["Dry Block Thud", "Airy Powder Sift", "Silky Scrape"],
            family: .mineralChalk,
            geometryKind: .powderCompact,
            acousticProfile: .powderyChalk,
            primaryTool: .carvingBlade,
            supportedTools: [.carvingBlade, .pinchCrush, .walnutRoller],
            isFree: true,
            iapProductID: nil,
            priceUSD: 0.0,
            hardness: 0.48,
            brittleness: 0.84,
            wetness: 0.0,
            primaryHex: 0xCFA48B,
            innerHex: 0xE2C1AE,
            particleHex: 0xF1DDD0,
            popCellCount: 1,
            defaultSliceCount: 8
        ),
        ASMRSpecimen(
            id: "creme_brulee_crust",
            nameZH: "法式焦糖布蕾",
            nameEN: "Crème Brûlée Caramel",
            shortNameZH: "焦糖布蕾",
            shortNameEN: "Crème Brûlée",
            subtitleZH: "喷枪炙烤镜面焦糖脆皮，黄铜匙背一击即现经典蛛网裂纹",
            subtitleEN: "Torched glassy caramel lid over silky vanilla custard made for the iconic brass spoon crack",
            asmrNotesZH: ["焦糖蛛网裂", "黄铜轻敲", "酥脆崩壳"],
            asmrNotesEN: ["Caramel Crack", "Brass Spoon Tap", "Spiderweb Lid"],
            family: .sugarGlass,
            geometryKind: .cremeBruleeDish,
            acousticProfile: .sugarGlass,
            primaryTool: .brassSpoon,
            supportedTools: [.brassSpoon, .pinchCrush, .carvingBlade],
            isFree: true,
            iapProductID: nil,
            priceUSD: 0.0,
            hardness: 0.78,
            brittleness: 0.95,
            wetness: 0.58,
            primaryHex: 0xB86724,
            innerHex: 0xF3E2B8,
            particleHex: 0xE59B49,
            popCellCount: 1,
            defaultSliceCount: 6
        ),
        ASMRSpecimen(
            id: "artisan_baguette",
            nameZH: "窑烤酥皮法棍",
            nameEN: "Artisan Crust Baguette",
            shortNameZH: "酥皮法棍",
            shortNameEN: "Baguette",
            subtitleZH: "石窑蒸汽烘烤起泡金黄酥皮，锯齿薄刃切落伴随多层干脆爆裂",
            subtitleEN: "Blistered hearth-baked sourdough crust crackling through crisp dry layers under the blade",
            asmrNotesZH: ["起泡酥皮", "多层干脆", "窑烤气孔"],
            asmrNotesEN: ["Blistered Crust", "Dry Flake Crackle", "Hearth Slice"],
            family: .botanicalCrisp,
            geometryKind: .baguetteLoaf,
            acousticProfile: .crispyBakery,
            primaryTool: .hinokiKnife,
            supportedTools: [.hinokiKnife, .pinchCrush, .walnutRoller],
            isFree: true,
            iapProductID: nil,
            priceUSD: 0.0,
            hardness: 0.58,
            brittleness: 0.82,
            wetness: 0.08,
            primaryHex: 0xB6793C,
            innerHex: 0xEFE1C4,
            particleHex: 0xD8A767,
            popCellCount: 1,
            defaultSliceCount: 10
        ),
        ASMRSpecimen(
            id: "flaky_sea_salt",
            nameZH: "马尔顿片状海盐",
            nameEN: "Maldon Sea Salt Pyramid",
            shortNameZH: "片状海盐",
            shortNameEN: "Flaky Salt",
            subtitleZH: "中空金字塔晶簇海盐砖，黑胡桃压滚碾过瞬间泛起细密盐晶脆潮",
            subtitleEN: "Hollow pyramid sea salt crystals that dissolve into a shimmering mineral crackle under the roller",
            asmrNotesZH: ["金字塔盐晶", "细密碾脆", "矿物微响"],
            asmrNotesEN: ["Pyramid Flakes", "Mineral Crunch", "Crystal Crush"],
            family: .mineralChalk,
            geometryKind: .saltBlock,
            acousticProfile: .powderyChalk,
            primaryTool: .walnutRoller,
            supportedTools: [.walnutRoller, .pinchCrush, .carvingBlade],
            isFree: true,
            iapProductID: nil,
            priceUSD: 0.0,
            hardness: 0.64,
            brittleness: 0.90,
            wetness: 0.02,
            primaryHex: 0xDFDCD6,
            innerHex: 0xF5F3EF,
            particleHex: 0xFFFFFF,
            popCellCount: 1,
            defaultSliceCount: 8
        ),
        ASMRSpecimen(
            id: "autumn_maple_leaf",
            nameZH: "京都干脆红枫叶",
            nameEN: "Crisp Autumn Maple Leaf",
            shortNameZH: "干脆枫叶",
            shortNameEN: "Maple Leaf",
            subtitleZH: "深秋自然风干的深红掌状枫叶，碾压间释放极致清干的叶脉碎裂声",
            subtitleEN: "Sun-dried Kyoto crimson maple leaf releasing papery autumn crinkles and delicate vein snaps",
            asmrNotesZH: ["干脆叶脉", "秋叶轻碾", "细腻纸脆"],
            asmrNotesEN: ["Dry Vein Snap", "Autumn Crinkle", "Papery Crisp"],
            family: .botanicalCrisp,
            geometryKind: .mapleLeaf,
            acousticProfile: .crispBotanical,
            primaryTool: .walnutRoller,
            supportedTools: [.walnutRoller, .pinchCrush, .brassSpoon],
            isFree: true,
            iapProductID: nil,
            priceUSD: 0.0,
            hardness: 0.34,
            brittleness: 0.92,
            wetness: 0.0,
            primaryHex: 0xA8382B,
            innerHex: 0xC95B34,
            particleHex: 0xD97B48,
            popCellCount: 1,
            defaultSliceCount: 6
        ),
        ASMRSpecimen(
            id: "tactile_bubble_wrap",
            nameZH: "高弹减压气泡膜",
            nameEN: "Tactile Bubble Wrap",
            shortNameZH: "气泡膜",
            shortNameEN: "Bubble Wrap",
            subtitleZH: "25 颗独立充气高弹泡囊矩阵，左右逐粒按爆或压滚连响停不下来",
            subtitleEN: "25-cell high-tension polymer bubble matrix engineered for snappy stereo left-to-right popping",
            asmrNotesZH: ["25格逐粒爆", "清脆膜弹", "双耳左右移"],
            asmrNotesEN: ["25-Cell Pops", "Snappy Polymer", "Stereo Sweep"],
            family: .foamSlime,
            geometryKind: .bubbleSheet,
            acousticProfile: .bubblePop,
            primaryTool: .burstPop,
            supportedTools: [.burstPop, .walnutRoller, .pinchCrush],
            isFree: true,
            iapProductID: nil,
            priceUSD: 0.0,
            hardness: 0.28,
            brittleness: 0.65,
            wetness: 0.0,
            primaryHex: 0xA9C9D6,
            innerHex: 0xDCEEF5,
            particleHex: 0xEAF6FA,
            popCellCount: 25,
            defaultSliceCount: 6
        ),
        ASMRSpecimen(
            id: "kinetic_sand_brick",
            nameZH: "微湿动力流沙砖",
            nameEN: "Sculpted Kinetic Sand",
            shortNameZH: "动力流沙",
            shortNameEN: "Kinetic Sand",
            subtitleZH: "精密压模微湿动力沙方砖，大马士革薄刃切下泛起丝绒流沙沙沙声",
            subtitleEN: "Precision-packed kinetic sand block shearing in silky granular ribbons under a thin blade",
            asmrNotesZH: ["丝绒沙响", "切面塌落", "细腻颗粒流"],
            asmrNotesEN: ["Silky Shear Hiss", "Granular Ribbon", "Soft Collapse"],
            family: .foamSlime,
            geometryKind: .sandBrick,
            acousticProfile: .granularSand,
            primaryTool: .hinokiKnife,
            supportedTools: [.hinokiKnife, .carvingBlade, .walnutRoller, .pinchCrush],
            isFree: true,
            iapProductID: nil,
            priceUSD: 0.0,
            hardness: 0.30,
            brittleness: 0.45,
            wetness: 0.22,
            primaryHex: 0xC6A276,
            innerHex: 0xD9B990,
            particleHex: 0xE6CCA8,
            popCellCount: 1,
            defaultSliceCount: 10
        ),

        // MARK: - 22 Optional Premium Specimens ($0.99 each or $4.99 All-Access Vault)
        ASMRSpecimen(
            id: "frozen_strawberry",
            nameZH: "冰霜冻草莓",
            nameEN: "Frosted Ruby Strawberry",
            shortNameZH: "冻草莓",
            shortNameEN: "Strawberry",
            subtitleZH: "裹满极细白霜的章姬冻草莓，切开瞬间呈现冰晶沙瓤脆切感",
            subtitleEN: "Rime-dusted ruby strawberry slicing with a crisp frost crack and dense frozen-sorbet core",
            asmrNotesZH: ["冰霜切响", "沙瓤脆断", "冷雾果粒"],
            asmrNotesEN: ["Frost Bite", "Sorbet Core", "Crisp Slice"],
            family: .frostIce,
            geometryKind: .strawberry,
            acousticProfile: .frozenFruit,
            primaryTool: .hinokiKnife,
            supportedTools: [.hinokiKnife, .pinchCrush, .brassSpoon],
            isFree: false,
            iapProductID: "com.kzg.nienie.item.frozen_strawberry",
            priceUSD: singleSpecimenPriceUSD,
            hardness: 0.76,
            brittleness: 0.84,
            wetness: 0.68,
            primaryHex: 0xBA3342,
            innerHex: 0xE8828B,
            particleHex: 0xF6D9DD,
            popCellCount: 1,
            defaultSliceCount: 7
        ),
        ASMRSpecimen(
            id: "frozen_blueberry_cluster",
            nameZH: "寒霜蓝莓簇",
            nameEN: "Frosted Blueberry Cluster",
            shortNameZH: "冻蓝莓簇",
            shortNameEN: "Blueberries",
            subtitleZH: "16 颗结满银白果霜的冰冻蓝莓果簇，逐颗按爆体验冰皮脆浆音色",
            subtitleEN: "16 frost-bloomed wild blueberries ready to pop one by one in crisp stereo bursts",
            asmrNotesZH: ["16粒冰爆", "果霜脆裂", "浆果微汁"],
            asmrNotesEN: ["16 Frost Pops", "Berry Snap", "Chilled Burst"],
            family: .frostIce,
            geometryKind: .berryCluster,
            acousticProfile: .frozenFruit,
            primaryTool: .burstPop,
            supportedTools: [.burstPop, .pinchCrush, .walnutRoller],
            isFree: false,
            iapProductID: "com.kzg.nienie.item.frozen_blueberry_cluster",
            priceUSD: singleSpecimenPriceUSD,
            hardness: 0.70,
            brittleness: 0.85,
            wetness: 0.74,
            primaryHex: 0x3D4C7A,
            innerHex: 0x6F78A8,
            particleHex: 0xC8D6EA,
            popCellCount: 16,
            defaultSliceCount: 6
        ),
        ASMRSpecimen(
            id: "frozen_passionfruit",
            nameZH: "冻百香果冰盏",
            nameEN: "Frozen Passionfruit Sorbet",
            shortNameZH: "冻百香果",
            shortNameEN: "Passionfruit",
            subtitleZH: "半剖紫红果壳冻结酸甜果籽冰沙，黄铜匙敲裂冰面露出脆籽金沙",
            subtitleEN: "Halved frozen passionfruit shell packed with crystalline golden sorbet and crunchy seeds",
            asmrNotesZH: ["冻壳敲裂", "冰沙脆籽", "沁爽汁响"],
            asmrNotesEN: ["Chilled Shell", "Crunchy Seeds", "Sorbet Scrape"],
            family: .frostIce,
            geometryKind: .passionfruit,
            acousticProfile: .frozenFruit,
            primaryTool: .brassSpoon,
            supportedTools: [.brassSpoon, .hinokiKnife, .pinchCrush],
            isFree: false,
            iapProductID: "com.kzg.nienie.item.frozen_passionfruit",
            priceUSD: singleSpecimenPriceUSD,
            hardness: 0.80,
            brittleness: 0.88,
            wetness: 0.82,
            primaryHex: 0x6C2A47,
            innerHex: 0xE6A72E,
            particleHex: 0xF5D276,
            popCellCount: 1,
            defaultSliceCount: 6
        ),
        ASMRSpecimen(
            id: "arctic_icicle_prism",
            nameZH: "极地冰棱晶柱",
            nameEN: "Arctic Icicle Prism",
            shortNameZH: "冰棱晶柱",
            shortNameEN: "Icicle Prism",
            subtitleZH: "细长六棱高纯度冰柱，轻敲释放风铃般澄澈泛音并逐节清脆崩断",
            subtitleEN: "Slender hexagonal glacial prism ringing like wind chimes before cleaving into sparkling shards",
            asmrNotesZH: ["风铃冰韵", "逐节崩断", "高纯晶鸣"],
            asmrNotesEN: ["Glacial Chime", "Clean Cleave", "Crystal Ring"],
            family: .frostIce,
            geometryKind: .iciclePrism,
            acousticProfile: .crystalIce,
            primaryTool: .brassSpoon,
            supportedTools: [.brassSpoon, .pinchCrush, .carvingBlade],
            isFree: false,
            iapProductID: "com.kzg.nienie.item.arctic_icicle_prism",
            priceUSD: singleSpecimenPriceUSD,
            hardness: 0.95,
            brittleness: 0.97,
            wetness: 0.40,
            primaryHex: 0x9AD2E8,
            innerHex: 0xDAF3FC,
            particleHex: 0xF2FBFF,
            popCellCount: 1,
            defaultSliceCount: 8
        ),
        ASMRSpecimen(
            id: "frozen_honey_jelly",
            nameZH: "冰冻蜂蜜拉丝冻",
            nameEN: "Frozen Honey Jelly",
            shortNameZH: "冻蜂蜜冻",
            shortNameEN: "Honey Jelly",
            subtitleZH: "急冻厚实金珀蜂蜜冻柱，捏压间交织冷脆拉丝韧感与柔和蜜泡音",
            subtitleEN: "Sub-zero translucent amber honey jelly combining chewy chilled stretch with soft honey crackles",
            asmrNotesZH: ["冷脆韧感", "蜜泡微爆", "琥珀拉丝"],
            asmrNotesEN: ["Chilled Chew", "Honey Micro-Pop", "Amber Stretch"],
            family: .frostIce,
            geometryKind: .honeyJelly,
            acousticProfile: .wetHoneycomb,
            primaryTool: .pinchCrush,
            supportedTools: [.pinchCrush, .hinokiKnife, .carvingBlade],
            isFree: false,
            iapProductID: "com.kzg.nienie.item.frozen_honey_jelly",
            priceUSD: singleSpecimenPriceUSD,
            hardness: 0.55,
            brittleness: 0.58,
            wetness: 0.92,
            primaryHex: 0xD98B2B,
            innerHex: 0xF4BE58,
            particleHex: 0xFAE2A4,
            popCellCount: 1,
            defaultSliceCount: 7
        ),
        ASMRSpecimen(
            id: "kohakutou_crystal",
            nameZH: "京都宝石琥珀糖",
            nameEN: "Kyoto Kohakutou Jewel",
            shortNameZH: "琥珀糖",
            shortNameEN: "Kohakutou",
            subtitleZH: "外层结晶脆糖壳、内里琼脂软冻的京都和果子宝石，咀嚼级脆响",
            subtitleEN: "Faceted Japanese crystal candy with an ultra-crisp sugar-crust exterior and tender agar heart",
            asmrNotesZH: ["外脆内软", "宝石糖壳", "高频糖晶"],
            asmrNotesEN: ["Crisp Sugar Crust", "Tender Agar", "Jewel Snap"],
            family: .sugarGlass,
            geometryKind: .kohakutouJewel,
            acousticProfile: .sugarGlass,
            primaryTool: .pinchCrush,
            supportedTools: [.pinchCrush, .hinokiKnife, .brassSpoon],
            isFree: false,
            iapProductID: "com.kzg.nienie.item.kohakutou_crystal",
            priceUSD: singleSpecimenPriceUSD,
            hardness: 0.72,
            brittleness: 0.91,
            wetness: 0.36,
            primaryHex: 0x6BB2B8,
            innerHex: 0xB8E3E6,
            particleHex: 0xEDF9FA,
            popCellCount: 1,
            defaultSliceCount: 6
        ),
        ASMRSpecimen(
            id: "caramel_macaron",
            nameZH: "焦糖海盐马卡龙",
            nameEN: "Salted Caramel Macaron",
            shortNameZH: "马卡龙",
            shortNameEN: "Macaron",
            subtitleZH: "细腻蕾丝裙边杏仁薄脆壳，指尖轻压即发出酥松空灵的蛋壳式脆裂",
            subtitleEN: "Delicate Parisian almond meringue shells that yield in airy, eggshell-thin pastry crackles",
            asmrNotesZH: ["蛋壳酥皮", "空灵轻裂", "海盐焦糖"],
            asmrNotesEN: ["Eggshell Meringue", "Airy Crackle", "Caramel Core"],
            family: .sugarGlass,
            geometryKind: .macaron,
            acousticProfile: .crispyBakery,
            primaryTool: .pinchCrush,
            supportedTools: [.pinchCrush, .brassSpoon, .hinokiKnife],
            isFree: false,
            iapProductID: "com.kzg.nienie.item.caramel_macaron",
            priceUSD: singleSpecimenPriceUSD,
            hardness: 0.52,
            brittleness: 0.87,
            wetness: 0.26,
            primaryHex: 0xC88A52,
            innerHex: 0x8F4E24,
            particleHex: 0xE8C299,
            popCellCount: 1,
            defaultSliceCount: 5
        ),
        ASMRSpecimen(
            id: "flaky_croissant",
            nameZH: "千层酥脆可颂",
            nameEN: "Flaky Butter Croissant",
            shortNameZH: "千层可颂",
            shortNameEN: "Croissant",
            subtitleZH: "二十七层法国发酵黄油蜂窝起酥，一捏即奏响层层叠叠的干爽酥碎乐章",
            subtitleEN: "27-layer laminated butter pastry erupting into cascading whisper-light golden flakes",
            asmrNotesZH: ["千层起酥", "蜂窝酥碎", "连绵轻脆"],
            asmrNotesEN: ["27-Layer Flake", "Butter Crunch", "Dry Cascade"],
            family: .sugarGlass,
            geometryKind: .croissant,
            acousticProfile: .crispyBakery,
            primaryTool: .pinchCrush,
            supportedTools: [.pinchCrush, .hinokiKnife, .walnutRoller],
            isFree: false,
            iapProductID: "com.kzg.nienie.item.flaky_croissant",
            priceUSD: singleSpecimenPriceUSD,
            hardness: 0.44,
            brittleness: 0.89,
            wetness: 0.12,
            primaryHex: 0xC58237,
            innerHex: 0xF2D89E,
            particleHex: 0xE6B96E,
            popCellCount: 1,
            defaultSliceCount: 8
        ),
        ASMRSpecimen(
            id: "dark_cacao_crunch",
            nameZH: "75% 黑巧脆砖",
            nameEN: "75% Dark Cacao Bar",
            shortNameZH: "黑巧脆砖",
            shortNameEN: "Dark Cacao",
            subtitleZH: "厄瓜多尔单一产区 75% 高纯度调温黑巧，薄刃分切发出干脆利落的咔嗒断响",
            subtitleEN: "Single-origin 75% tempered dark chocolate bar snapping with crisp geometric precision",
            asmrNotesZH: ["高纯脆断", "干爽咔嗒", "锐利切块"],
            asmrNotesEN: ["Clean Snap", "Tempered Crack", "Crisp Shards"],
            family: .sugarGlass,
            geometryKind: .cacaoBar,
            acousticProfile: .sugarGlass,
            primaryTool: .hinokiKnife,
            supportedTools: [.hinokiKnife, .pinchCrush, .brassSpoon],
            isFree: false,
            iapProductID: "com.kzg.nienie.item.dark_cacao_crunch",
            priceUSD: singleSpecimenPriceUSD,
            hardness: 0.82,
            brittleness: 0.90,
            wetness: 0.05,
            primaryHex: 0x3D261C,
            innerHex: 0x56382A,
            particleHex: 0x734E3C,
            popCellCount: 1,
            defaultSliceCount: 9
        ),
        ASMRSpecimen(
            id: "freeze_dried_mango",
            nameZH: "宇航冻干芒果脆",
            nameEN: "Freeze-Dried Mango Crisp",
            shortNameZH: "冻干芒果",
            shortNameEN: "Dried Mango",
            subtitleZH: "真空低温升华多孔冻干芒果片，超轻盈的干脆多孔爆响直击耳膜",
            subtitleEN: "Feather-light vacuum freeze-dried mango crisps snapping with airy, porous crunch",
            asmrNotesZH: ["多孔轻脆", "干爽蓬松", "密集脆裂"],
            asmrNotesEN: ["Porous Snap", "Airy Crisp", "Dry Fruit Crunch"],
            family: .botanicalCrisp,
            geometryKind: .mangoSlices,
            acousticProfile: .crispyBakery,
            primaryTool: .pinchCrush,
            supportedTools: [.pinchCrush, .walnutRoller, .hinokiKnife],
            isFree: false,
            iapProductID: "com.kzg.nienie.item.freeze_dried_mango",
            priceUSD: singleSpecimenPriceUSD,
            hardness: 0.38,
            brittleness: 0.93,
            wetness: 0.0,
            primaryHex: 0xE39E2B,
            innerHex: 0xF3BE54,
            particleHex: 0xF8DA92,
            popCellCount: 1,
            defaultSliceCount: 8
        ),
        ASMRSpecimen(
            id: "gym_chalk_block",
            nameZH: "纯白体操镁粉块",
            nameEN: "Pure Gym Chalk Block",
            shortNameZH: "体操镁块",
            shortNameEN: "Gym Chalk",
            subtitleZH: "ASMR 界人气王碳酸镁粉块，厚重低频断裂瞬间迸发绵密雪白干粉雾",
            subtitleEN: "Iconic ASMR magnesium carbonate block breaking with a deep bass snap and velvety chalk cloud",
            asmrNotesZH: ["厚重块断", "绵密镁粉", "干爽碾压"],
            asmrNotesEN: ["Deep Chalk Snap", "Velvet Dust", "Soft Crumble"],
            family: .mineralChalk,
            geometryKind: .chalkBlock,
            acousticProfile: .powderyChalk,
            primaryTool: .pinchCrush,
            supportedTools: [.pinchCrush, .carvingBlade, .walnutRoller, .hinokiKnife],
            isFree: false,
            iapProductID: "com.kzg.nienie.item.gym_chalk_block",
            priceUSD: singleSpecimenPriceUSD,
            hardness: 0.56,
            brittleness: 0.88,
            wetness: 0.0,
            primaryHex: 0xE6E4DF,
            innerHex: 0xF4F3F0,
            particleHex: 0xFFFFFF,
            popCellCount: 1,
            defaultSliceCount: 9
        ),
        ASMRSpecimen(
            id: "eggshell_porcelain",
            nameZH: "景德镇蛋壳薄瓷",
            nameEN: "Eggshell Thin Porcelain",
            shortNameZH: "蛋壳薄瓷",
            shortNameEN: "Porcelain",
            subtitleZH: "透光如纸的高白瓷薄胎茶盏，黄铜匙叩击泛起清越瓷韵再凌厉崩碎",
            subtitleEN: "Translucent kiln-fired eggshell porcelain ringing with bell-like clarity before crisp fracture",
            asmrNotesZH: ["清越瓷韵", "玻璃质裂", "高频余鸣"],
            asmrNotesEN: ["Porcelain Chime", "Vitreous Split", "Bell Resonance"],
            family: .mineralChalk,
            geometryKind: .porcelainBowl,
            acousticProfile: .ceramicMineral,
            primaryTool: .brassSpoon,
            supportedTools: [.brassSpoon, .pinchCrush, .walnutRoller],
            isFree: false,
            iapProductID: "com.kzg.nienie.item.eggshell_porcelain",
            priceUSD: singleSpecimenPriceUSD,
            hardness: 0.94,
            brittleness: 0.98,
            wetness: 0.0,
            primaryHex: 0xEAE6DD,
            innerHex: 0xD8E2E0,
            particleHex: 0xF7F5F0,
            popCellCount: 1,
            defaultSliceCount: 6
        ),
        ASMRSpecimen(
            id: "rose_quartz_geode",
            nameZH: "粉晶原石晶洞",
            nameEN: "Rose Quartz Crystal Geode",
            shortNameZH: "粉晶晶洞",
            shortNameEN: "Rose Quartz",
            subtitleZH: "外层粗粝玄武岩壳包裹内部粉嫩石英晶簇，敲开刹那晶体共振清冽震撼",
            subtitleEN: "Mineral geode hiding sparkling rose-quartz facets that split with crisp crystalline resonance",
            asmrNotesZH: ["矿石解理", "晶簇清鸣", "厚实冲击"],
            asmrNotesEN: ["Mineral Cleave", "Quartz Ring", "Crystal Sparkle"],
            family: .mineralChalk,
            geometryKind: .quartzGeode,
            acousticProfile: .ceramicMineral,
            primaryTool: .brassSpoon,
            supportedTools: [.brassSpoon, .carvingBlade, .pinchCrush],
            isFree: false,
            iapProductID: "com.kzg.nienie.item.rose_quartz_geode",
            priceUSD: singleSpecimenPriceUSD,
            hardness: 0.98,
            brittleness: 0.91,
            wetness: 0.04,
            primaryHex: 0x7A7370,
            innerHex: 0xE2A2B4,
            particleHex: 0xF5CAD7,
            popCellCount: 1,
            defaultSliceCount: 5
        ),
        ASMRSpecimen(
            id: "wet_terracotta_clay",
            nameZH: "未干赤陶泥坯",
            nameEN: "Damp Terracotta Clay",
            shortNameZH: "赤陶泥坯",
            shortNameEN: "Terracotta",
            subtitleZH: "陶艺拉坯级湿润细腻赤陶泥，刻刀推刮卷起厚实柔韧泥带与微沙泥音",
            subtitleEN: "Studio-wedged moist terracotta clay peeling in supple earthy ribbons with soft mineral whisper",
            asmrNotesZH: ["湿泥推刮", "柔韧泥带", "细腻微沙"],
            asmrNotesEN: ["Supple Ribbon", "Damp Clay Shear", "Earthy Whisper"],
            family: .mineralChalk,
            geometryKind: .wetClayBrick,
            acousticProfile: .granularSand,
            primaryTool: .carvingBlade,
            supportedTools: [.carvingBlade, .hinokiKnife, .pinchCrush],
            isFree: false,
            iapProductID: "com.kzg.nienie.item.wet_terracotta_clay",
            priceUSD: singleSpecimenPriceUSD,
            hardness: 0.36,
            brittleness: 0.32,
            wetness: 0.78,
            primaryHex: 0xB35D3E,
            innerHex: 0xC97152,
            particleHex: 0xD88E72,
            popCellCount: 1,
            defaultSliceCount: 10
        ),
        ASMRSpecimen(
            id: "lavender_artisan_soap",
            nameZH: "普罗旺斯薰衣草皂",
            nameEN: "Lavender Artisan Soap",
            shortNameZH: "薰衣草皂",
            shortNameEN: "Lavender",
            subtitleZH: "经典 ASMR 冷制微干薰衣草手工皂，刻刀划过即卷出连绵清脆皂花",
            subtitleEN: "Cured Provence cold-process soap bar engineered for razor-clean curls and silky blade whisper",
            asmrNotesZH: ["刻刀卷皂花", "清脆剪切", "丝滑轻嘶"],
            asmrNotesEN: ["Crisp Soap Curls", "Blade Whisper", "Silky Shear"],
            family: .soapWax,
            geometryKind: .soapBar,
            acousticProfile: .soapCarving,
            primaryTool: .carvingBlade,
            supportedTools: [.carvingBlade, .hinokiKnife, .pinchCrush],
            isFree: false,
            iapProductID: "com.kzg.nienie.item.lavender_artisan_soap",
            priceUSD: singleSpecimenPriceUSD,
            hardness: 0.50,
            brittleness: 0.42,
            wetness: 0.14,
            primaryHex: 0x9B84B8,
            innerHex: 0xC5B5DB,
            particleHex: 0xE2D8F0,
            popCellCount: 1,
            defaultSliceCount: 12
        ),
        ASMRSpecimen(
            id: "chilled_cucumber",
            nameZH: "冰镇脆嫩青瓜",
            nameEN: "Chilled Crisp Cucumber",
            shortNameZH: "冰镇青瓜",
            shortNameEN: "Cucumber",
            subtitleZH: "冰水镇透的翠绿水果黄瓜，薄刃连切 12 片伴随清脆水嫩砧板声",
            subtitleEN: "Ice-chilled garden cucumber delivering juicy crisp chops and rhythmic Hinoki board knocks",
            asmrNotesZH: ["清脆水嫩", "桧木砧板声", "匀速薄切"],
            asmrNotesEN: ["Juicy Fibrous Snap", "Hinoki Chop", "Rhythmic Slices"],
            family: .botanicalCrisp,
            geometryKind: .cucumber,
            acousticProfile: .crispBotanical,
            primaryTool: .hinokiKnife,
            supportedTools: [.hinokiKnife, .carvingBlade, .pinchCrush],
            isFree: false,
            iapProductID: "com.kzg.nienie.item.chilled_cucumber",
            priceUSD: singleSpecimenPriceUSD,
            hardness: 0.46,
            brittleness: 0.68,
            wetness: 0.90,
            primaryHex: 0x3D7A44,
            innerHex: 0xBCE3A8,
            particleHex: 0xDDF2D0,
            popCellCount: 1,
            defaultSliceCount: 12
        ),
        ASMRSpecimen(
            id: "honeycrisp_apple",
            nameZH: "冰糖心蜜脆苹果",
            nameEN: "Chilled Honeycrisp Apple",
            shortNameZH: "蜜脆苹果",
            shortNameEN: "Honeycrisp",
            subtitleZH: "果肉爆脆多汁的高原冰糖心苹果，一刀切开迸发饱满紧实的脆裂音",
            subtitleEN: "Orchard-chilled Honeycrisp apple splitting with dense, succulent botanical crunch",
            asmrNotesZH: ["紧实爆脆", "清甜多汁", "利落破皮"],
            asmrNotesEN: ["Dense Orchard Snap", "Crisp Skin Split", "Juicy Flesh"],
            family: .botanicalCrisp,
            geometryKind: .apple,
            acousticProfile: .crispBotanical,
            primaryTool: .hinokiKnife,
            supportedTools: [.hinokiKnife, .carvingBlade, .pinchCrush],
            isFree: false,
            iapProductID: "com.kzg.nienie.item.honeycrisp_apple",
            priceUSD: singleSpecimenPriceUSD,
            hardness: 0.62,
            brittleness: 0.76,
            wetness: 0.86,
            primaryHex: 0xC23D36,
            innerHex: 0xF5EBD0,
            particleHex: 0xFAF3DF,
            popCellCount: 1,
            defaultSliceCount: 8
        ),
        ASMRSpecimen(
            id: "dried_lotus_pod",
            nameZH: "风干秋韵干莲蓬",
            nameEN: "Dried Autumn Lotus Pod",
            shortNameZH: "干莲蓬",
            shortNameEN: "Lotus Pod",
            subtitleZH: "12 颗干爽莲子嵌于木质多孔莲房中，逐粒剥落弹出治愈木质脆响",
            subtitleEN: "12 nestled seeds inside a sun-dried woody lotus pod ready to pop loose with hollow botanical snaps",
            asmrNotesZH: ["12粒剥莲子", "木质空腔响", "干爽脱壳"],
            asmrNotesEN: ["12 Seed Pops", "Hollow Woody Tap", "Dry Pod Snap"],
            family: .botanicalCrisp,
            geometryKind: .lotusPod,
            acousticProfile: .crispBotanical,
            primaryTool: .burstPop,
            supportedTools: [.burstPop, .pinchCrush, .walnutRoller],
            isFree: false,
            iapProductID: "com.kzg.nienie.item.dried_lotus_pod",
            priceUSD: singleSpecimenPriceUSD,
            hardness: 0.60,
            brittleness: 0.79,
            wetness: 0.04,
            primaryHex: 0x7A5C44,
            innerHex: 0xA88A6C,
            particleHex: 0xC6AD92,
            popCellCount: 12,
            defaultSliceCount: 6
        ),
        ASMRSpecimen(
            id: "roasted_macadamia",
            nameZH: "炭烤开口夏威夷果",
            nameEN: "Roasted Macadamia Shell",
            shortNameZH: "夏威夷果",
            shortNameEN: "Macadamia",
            subtitleZH: "超硬木质开口果壳，黄铜轻叩触发干脆清响瞬间裂开露出奶白果仁",
            subtitleEN: "Dense roasted macadamia shell cracking cleanly along its seam to reveal the creamy kernel",
            asmrNotesZH: ["硬壳瞬裂", "木质清叩", "奶油果仁"],
            asmrNotesEN: ["Hard Shell Cleave", "Crisp Seam Split", "Woody Knock"],
            family: .botanicalCrisp,
            geometryKind: .macadamiaNut,
            acousticProfile: .ceramicMineral,
            primaryTool: .brassSpoon,
            supportedTools: [.brassSpoon, .pinchCrush, .walnutRoller],
            isFree: false,
            iapProductID: "com.kzg.nienie.item.roasted_macadamia",
            priceUSD: singleSpecimenPriceUSD,
            hardness: 0.90,
            brittleness: 0.88,
            wetness: 0.06,
            primaryHex: 0x6B442A,
            innerHex: 0xF0DFC2,
            particleHex: 0xA87A52,
            popCellCount: 1,
            defaultSliceCount: 4
        ),
        ASMRSpecimen(
            id: "molten_wax_seal",
            nameZH: "酒红火漆蜡印",
            nameEN: "Burgundy Wax Seal",
            shortNameZH: "火漆蜡印",
            shortNameEN: "Wax Seal",
            subtitleZH: "古典浮雕酒红封蜡印章，刻刀剥切与轻敲折断间满溢醇厚蜡质脆感",
            subtitleEN: "Embossed burgundy sealing wax medallion offering crisp blade curls and glossy wax snaps",
            asmrNotesZH: ["火漆脆折", "浮雕削卷", "蜡面刮响"],
            asmrNotesEN: ["Glossy Wax Snap", "Relief Shaving", "Crisp Shear"],
            family: .soapWax,
            geometryKind: .waxSeal,
            acousticProfile: .soapCarving,
            primaryTool: .carvingBlade,
            supportedTools: [.carvingBlade, .brassSpoon, .pinchCrush],
            isFree: false,
            iapProductID: "com.kzg.nienie.item.molten_wax_seal",
            priceUSD: singleSpecimenPriceUSD,
            hardness: 0.66,
            brittleness: 0.74,
            wetness: 0.08,
            primaryHex: 0x8A2530,
            innerHex: 0xA83642,
            particleHex: 0xC95A65,
            popCellCount: 1,
            defaultSliceCount: 8
        ),
        ASMRSpecimen(
            id: "crunchy_floam_slime",
            nameZH: "珠光脆响发泡史莱姆",
            nameEN: "Crunchy Pearl Floam",
            shortNameZH: "脆响泥",
            shortNameEN: "Pearl Floam",
            subtitleZH: "密布 20 簇微米珠光发泡粒的解压史莱姆，捏压爆泡绵密清脆上瘾",
            subtitleEN: "Pearl micro-bead floam packed with 20 poppable pockets for intoxicating tactile bubble crunches",
            asmrNotesZH: ["微珠爆泡", "Q弹揉捏", "密集脆响"],
            asmrNotesEN: ["Micro-Bead Crunch", "Bubble Pockets", "Plush Pop"],
            family: .foamSlime,
            geometryKind: .floamSlime,
            acousticProfile: .bubblePop,
            primaryTool: .pinchCrush,
            supportedTools: [.pinchCrush, .burstPop, .walnutRoller],
            isFree: false,
            iapProductID: "com.kzg.nienie.item.crunchy_floam_slime",
            priceUSD: singleSpecimenPriceUSD,
            hardness: 0.22,
            brittleness: 0.35,
            wetness: 0.64,
            primaryHex: 0x7BAED4,
            innerHex: 0xB8D8F0,
            particleHex: 0xEAF5FC,
            popCellCount: 20,
            defaultSliceCount: 6
        ),
        ASMRSpecimen(
            id: "floral_dry_foam",
            nameZH: "花艺绿洲干花泥",
            nameEN: "Oasis Dry Floral Foam",
            shortNameZH: "干花泥",
            shortNameEN: "Floral Foam",
            subtitleZH: "百万级微米气孔花艺干花泥砖，一按即响起令人头皮发麻的密集微孔坍塌声",
            subtitleEN: "Ultra-dense micro-pore Oasis floral foam erupting in a hypnotic cloud of microscopic pore crackles",
            asmrNotesZH: ["微孔坍塌潮", "头皮发麻", "轻盈粉落"],
            asmrNotesEN: ["Micro-Pore Cloud", "Instant Tingles", "Airy Collapse"],
            family: .foamSlime,
            geometryKind: .floralFoam,
            acousticProfile: .airyFoam,
            primaryTool: .pinchCrush,
            supportedTools: [.pinchCrush, .hinokiKnife, .walnutRoller, .carvingBlade],
            isFree: false,
            iapProductID: "com.kzg.nienie.item.floral_dry_foam",
            priceUSD: singleSpecimenPriceUSD,
            hardness: 0.25,
            brittleness: 0.78,
            wetness: 0.0,
            primaryHex: 0x4E7C5C,
            innerHex: 0x679474,
            particleHex: 0x8BB597,
            popCellCount: 1,
            defaultSliceCount: 10
        )
    ]

    // Safe O(1) lookup tables built without Dictionary(uniqueKeysWithValues:).
    private static let specimensByID: [String: ASMRSpecimen] = {
        var map: [String: ASMRSpecimen] = [:]
        map.reserveCapacity(specimens.count)
        for item in specimens {
            map[item.id] = item
        }
        return map
    }()

    private static let specimensByProductID: [String: ASMRSpecimen] = {
        var map: [String: ASMRSpecimen] = [:]
        for item in specimens {
            if let sku = item.iapProductID {
                map[sku] = item
            }
        }
        return map
    }()

    /// Precomputed normalized bilingual search corpus for instant zero-allocation-overhead filtering across all 34 specimens.
    private static let searchCorpusByID: [String: String] = {
        var map: [String: String] = [:]
        map.reserveCapacity(specimens.count)
        for item in specimens {
            var fields: [String] = [
                item.nameZH,
                item.nameEN,
                item.shortNameZH,
                item.shortNameEN,
                item.subtitleZH,
                item.subtitleEN,
                item.primaryTool.titleZH,
                item.primaryTool.titleEN,
                item.primaryTool.shortTitleZH,
                item.primaryTool.shortTitleEN,
                item.primaryTool.actionVerbZH,
                item.primaryTool.actionVerbEN
            ]
            fields.append(contentsOf: item.asmrNotesZH)
            fields.append(contentsOf: item.asmrNotesEN)
            let aliases = searchAliases(for: item.id)
            if aliases.isEmpty == false {
                fields.append(aliases)
            }
            map[item.id] = normalizeSearchText(fields.joined(separator: " "))
        }
        return map
    }()

    /// The 12 completely free tactile specimens.
    public static let freeSpecimens: [ASMRSpecimen] = specimens.filter { $0.isFree }

    /// The 22 optional $0.99 premium specimens.
    public static let premiumSpecimens: [ASMRSpecimen] = specimens.filter { $0.isFree == false }

    /// All 23 StoreKit 2 non-consumable product IDs (22 individual items + 1 All-Access Vault Pass).
    public static let allIAPProductIDs: [String] = {
        var ids = premiumSpecimens.compactMap { $0.iapProductID }
        ids.append(allAccessProductID)
        return ids
    }()

    /// Default hero specimen (`frozen_grape`).
    public static let defaultSpecimen: ASMRSpecimen = {
        if let grape = specimensByID["frozen_grape"] {
            return grape
        }
        if let first = specimens.first {
            return first
        }
        return ASMRSpecimen(
            id: "frozen_grape",
            nameZH: "极寒冻青提",
            nameEN: "Frosted Emerald Grape",
            shortNameZH: "冻青提",
            shortNameEN: "Frozen Grape",
            subtitleZH: "零下十八度凝霜阳光玫瑰，薄冰壳瞬间脆裂与爆汁双段听感",
            subtitleEN: "Sub-zero frosted emerald grape with a glassy rime shell and juicy hydraulic crunch",
            asmrNotesZH: ["冰壳脆裂", "多汁爆响", "寒霜微粒"],
            asmrNotesEN: ["Frost Shell Snap", "Juicy Crunch", "Rime Crystals"],
            family: .frostIce,
            geometryKind: .frostedGrape,
            acousticProfile: .frozenFruit,
            primaryTool: .pinchCrush,
            supportedTools: [.pinchCrush, .hinokiKnife, .brassSpoon],
            isFree: true,
            iapProductID: nil,
            priceUSD: 0.0,
            hardness: 0.74,
            brittleness: 0.86,
            wetness: 0.72,
            primaryHex: 0x5C9E62,
            innerHex: 0x9ED18A,
            particleHex: 0xDFF4EE,
            popCellCount: 1,
            defaultSliceCount: 6
        )
    }()

    // MARK: - Lookup & Bilingual Search Helpers

    public static func specimen(id: String) -> ASMRSpecimen? {
        specimensByID[id]
    }

    public static func specimen(forProductID productID: String) -> ASMRSpecimen? {
        specimensByProductID[productID]
    }

    public static func resolvedSpecimen(id: String) -> ASMRSpecimen {
        specimensByID[id] ?? defaultSpecimen
    }

    public static func specimens(in family: SpecimenFamily) -> [ASMRSpecimen] {
        specimens.filter { $0.family == family }
    }

    public static func specimens(supporting tool: TactileTool) -> [ASMRSpecimen] {
        specimens.filter { $0.supportedTools.contains(tool) }
    }

    /// Fast case- and diacritic-insensitive bilingual search across all 34 specimens.
    /// Matches across `nameZH`, `nameEN`, `shortNameZH`, `shortNameEN`, `subtitleZH`, `subtitleEN`,
    /// `asmrNotesZH`, `asmrNotesEN`, `primaryTool` names, and natural bilingual synonyms.
    public static func searchSpecimens(
        query: String,
        family: SpecimenFamily? = nil,
        freeOnly: Bool = false,
        proOnly: Bool = false
    ) -> [ASMRSpecimen] {
        if freeOnly && proOnly {
            return []
        }

        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        let tokens: [String]
        if trimmed.isEmpty {
            tokens = []
        } else {
            let normalized = normalizeSearchText(trimmed)
            tokens = normalized.split(whereSeparator: { $0.isWhitespace }).map(String.init)
        }

        return specimens.filter { specimen in
            if let family, specimen.family != family {
                return false
            }
            if freeOnly && specimen.isFree == false {
                return false
            }
            if proOnly && specimen.isFree {
                return false
            }
            guard tokens.isEmpty == false else {
                return true
            }
            let corpus = searchCorpusByID[specimen.id] ?? ""
            for token in tokens {
                if corpus.contains(token) == false {
                    return false
                }
            }
            return true
        }
    }

    private static func normalizeSearchText(_ text: String) -> String {
        text.folding(
            options: [.caseInsensitive, .diacriticInsensitive],
            locale: Locale(identifier: "en_US_POSIX")
        )
    }

    private static func searchAliases(for specimenID: String) -> String {
        switch specimenID {
        case "frozen_grape": return "葡萄 提子 青提 阳光玫瑰"
        case "crystal_ice_cube": return "冰块 方冰 老冰 冰"
        case "candied_hawthorn": return "糖葫芦 山楂 糖衣"
        case "raw_honeycomb": return "蜂蜜 蜂窝 蜂蜡"
        case "matcha_choco_shell": return "巧克力 抹茶球 chocolate"
        case "velvet_pressed_powder": return "散粉 彩妆粉饼 makeup"
        case "creme_brulee_crust": return "布丁 烤布蕾 custard"
        case "artisan_baguette": return "面包 法包 bread"
        case "flaky_sea_salt": return "盐砖 粗盐 salt"
        case "autumn_maple_leaf": return "树叶 落叶 红叶"
        case "tactile_bubble_wrap": return "泡泡纸 泡泡膜 气垫膜"
        case "kinetic_sand_brick": return "太空沙 彩沙 沙子"
        case "frozen_strawberry": return "草莓 莓果"
        case "frozen_blueberry_cluster": return "蓝莓 莓果"
        case "frozen_passionfruit": return "百香果 冰沙"
        case "arctic_icicle_prism": return "冰柱 冰锥 冰晶"
        case "frozen_honey_jelly": return "蜂蜜冻 果冻"
        case "kohakutou_crystal": return "水晶糖 和果子"
        case "caramel_macaron": return "甜点 杏仁饼"
        case "flaky_croissant": return "牛角包 羊角包 可颂面包"
        case "dark_cacao_crunch": return "巧克力 黑巧克力 chocolate"
        case "freeze_dried_mango": return "芒果干 冻干水果"
        case "gym_chalk_block": return "粉笔 镁粉 体操粉"
        case "eggshell_porcelain": return "陶瓷 瓷器 茶碗"
        case "rose_quartz_geode": return "水晶 矿石 石英"
        case "wet_terracotta_clay": return "黏土 粘土 陶泥"
        case "lavender_artisan_soap": return "肥皂 香皂 手工皂"
        case "chilled_cucumber": return "黄瓜 青瓜 蔬菜"
        case "honeycrisp_apple": return "苹果 红苹果"
        case "dried_lotus_pod": return "莲子 莲蓬"
        case "roasted_macadamia": return "坚果 果壳 澳坚"
        case "molten_wax_seal": return "蜡封 封蜡 印章"
        case "crunchy_floam_slime": return "史莱姆 起泡胶 泥"
        case "floral_dry_foam": return "花泥 海绵 绿洲泥"
        default: return ""
        }
    }

    /// Continuous Gregorian day count from 2020-01-01 UTC so any 34 consecutive calendar days cycle through all 34 specimens uniquely.
    public static func dailyFeaturedSpecimen(for date: Date = Date()) -> ASMRSpecimen {
        guard specimens.isEmpty == false else {
            return defaultSpecimen
        }
        var calendar = Calendar(identifier: .gregorian)
        if let utc = TimeZone(secondsFromGMT: 0) {
            calendar.timeZone = utc
        }
        var epochComponents = DateComponents()
        epochComponents.year = 2020
        epochComponents.month = 1
        epochComponents.day = 1
        epochComponents.hour = 0
        epochComponents.minute = 0
        epochComponents.second = 0

        let safeDate = date.timeIntervalSince1970.isFinite ? date : Date()
        let dayIndex: Int
        if let epoch = calendar.date(from: epochComponents) {
            let startOfEpoch = calendar.startOfDay(for: epoch)
            let startOfDate = calendar.startOfDay(for: safeDate)
            dayIndex = calendar.dateComponents([.day], from: startOfEpoch, to: startOfDate).day ?? 0
        } else {
            dayIndex = Int(floor(safeDate.timeIntervalSince1970 / 86_400.0))
        }

        let count = specimens.count
        let normalizedIndex = ((dayIndex % count) + count) % count
        return specimens[normalizedIndex]
    }

    // MARK: - Curated ASMR Playlist Lookups

    public static func playlist(for rawValue: String) -> ASMRPlaylistPreset? {
        let trimmed = rawValue.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.isEmpty == false else {
            return nil
        }
        if let exact = ASMRPlaylistPreset(rawValue: trimmed) {
            return exact
        }
        let lowered = trimmed.lowercased()
        return ASMRPlaylistPreset.allCases.first { $0.rawValue.lowercased() == lowered }
    }

    /// Deterministic UTC calendar-day rotation cycling smoothly across all 4 curated ASMR playlists.
    public static func dailyFeaturedPlaylist(on date: Date = Date()) -> ASMRPlaylistPreset {
        let all = ASMRPlaylistPreset.allCases
        guard all.isEmpty == false else {
            return .frostChill
        }
        var calendar = Calendar(identifier: .gregorian)
        if let utc = TimeZone(secondsFromGMT: 0) {
            calendar.timeZone = utc
        }
        var epochComponents = DateComponents()
        epochComponents.year = 2020
        epochComponents.month = 1
        epochComponents.day = 1
        epochComponents.hour = 0
        epochComponents.minute = 0
        epochComponents.second = 0

        let safeDate = date.timeIntervalSince1970.isFinite ? date : Date()
        let dayIndex: Int
        if let epoch = calendar.date(from: epochComponents) {
            let startOfEpoch = calendar.startOfDay(for: epoch)
            let startOfDate = calendar.startOfDay(for: safeDate)
            dayIndex = calendar.dateComponents([.day], from: startOfEpoch, to: startOfDate).day ?? 0
        } else {
            dayIndex = Int(floor(safeDate.timeIntervalSince1970 / 86_400.0))
        }

        let count = all.count
        let normalizedIndex = ((dayIndex % count) + count) % count
        return all[normalizedIndex]
    }

    // MARK: - Entitlement Queries

    public static func isSpecimenUnlocked(
        _ specimen: ASMRSpecimen,
        entitlements: NieNieVaultEntitlements
    ) -> Bool {
        if specimen.isFree {
            return true
        }
        if entitlements.allAccessVaultUnlocked {
            return true
        }
        if entitlements.unlockedProductIDs.contains(allAccessProductID) {
            return true
        }
        if let productID = specimen.iapProductID,
           entitlements.unlockedProductIDs.contains(productID) {
            return true
        }
        return false
    }

    public static func unlockedCount(entitlements: NieNieVaultEntitlements) -> Int {
        specimens.reduce(into: 0) { count, specimen in
            if isSpecimenUnlocked(specimen, entitlements: entitlements) {
                count += 1
            }
        }
    }

    // MARK: - Release Changelog

    public static func defaultChangelog() -> [NieNieChangelogEntry] {
        [
            NieNieChangelogEntry(
                version: "2.92",
                releaseDateISO: "2026-12-27",
                headlineZH: "四大精选 ASMR 连捏专场 · 声学海报 2.0 与桌面小组件 2.0（192 轮旗舰）",
                headlineEN: "4 Curated ASMR Mixes, Monograph 2.0 Stereo Poster & WidgetKit 2.0 (192-Round Flagship)",
                highlightsZH: [
                    "推出 4 大策划级连捏专场（极寒冰感连捏 / 糖壳蜜语 / 低频助眠专场 / 刀法切皂专场），自动匹配专属双耳 EQ 曲线并联动连捏续杯循环切换已解锁标本，同时支持 nienie://playlist/<id> 深度直达",
                    "升级「声学纪要 2.0」1080×1350 棚拍级分享海报，新增左右耳 L/R 实时声场定位仪与当前 EQ 曲线徽章，同步输出至 Markdown 声学笔记",
                    "升级桌面小组件 2.0：大号组件新增六大材质家族彩色进度点阵与每日精选专场一键直达栏，离线纯本地极速渲染"
                ],
                highlightsEN: [
                    "Launched 4 curated multi-specimen ASMR playlists (Sub-Zero Frost, Honey & Sugar, Deep Sleep Mix, Blade & Carve) with auto-paired Binaural EQ, Endless Flow auto-chaining across unlocked items, and nienie://playlist/<id> deep links",
                    "Upgraded Acoustic Monograph 2.0 (1080×1350 studio poster) with a calibrated L/R stereo balance meter and active Binaural EQ badge mirrored into Markdown session notes",
                    "Upgraded WidgetKit 2.0 Large widget with 6-family tactile collection pips and a daily featured ASMR playlist quick-launch bar powered strictly by offline Shared models"
                ]
            ),
            NieNieChangelogEntry(
                version: "2.60",
                releaseDateISO: "2026-12-27",
                headlineZH: "晶透硼硅解压罐 · 一体黑胡桃压滚与高反差影棚岩板",
                headlineEN: "Borosilicate Crumb Jar, Unified Walnut Roller Rig & High-Contrast Studio Plinths",
                highlightsZH: [
                    "根据 v1.92 实机 32 张截图审计，将后景解压碎屑罐重制为晶透硼硅玻璃材质并配以拉丝古铜旋盖，清晰呈现层层叠叠的翡翠、冰晶与蜂巢碎屑色带",
                    "重构黑胡桃压滚为单一刚体父节点总成，彻底消除滚压倾角下两端铜环与滚筒错位，动作精准贴合标本表面",
                    "加深暗夜黑曜岩板至深邃炭黑质感并温润京都桧木色调，让高透冰块、冻青提与干花泥的轮廓光与材质质感更加立体"
                ],
                highlightsEN: [
                    "Acted on the 32-screenshot v1.92 Simulator audit: rebuilt the rear Satisfaction Jar in true transparent borosilicate glass with a brushed brass lid so layered jewel-toned crushed strata visibly shine through",
                    "Refactored the Walnut Roller into a unified single-parent coaxial assembly so brass collars, handles, and barrel tilt and roll as one rigid artisan tool with zero separation",
                    "Deepened Midnight Slate to rich dark charcoal obsidian and warmed Kyoto Hinoki honey-cedar tones to maximize studio figure-ground contrast across translucent ice, emerald grapes, and Oasis foam"
                ]
            ),
            NieNieChangelogEntry(
                version: "2.28",
                releaseDateISO: "2026-12-27",
                headlineZH: "连捏续杯排版精修 · 悬浮专场操控与 250+ 并发压力测试",
                headlineEN: "Endless Flow Typography Polish, Floating Mix Controls & 250+ Concurrency Stress Suite",
                highlightsZH: [
                    "根除设置项与 iPad 声学侧栏中连捏续杯文字与系统无限图标重叠显示的重复符号问题，全端视觉细节零瑕疵",
                    "在标本库顶部新增横滑专场卡片带、在主舞台与 iPad 侧栏内嵌悬浮专场「下一件 / 结束专场」快捷控条，单手切换一触即达",
                    "引入 500 步全工具随机物理红队模糊测试与 16 路 Swift 6 并发声学压测，确保零 NaN、零崩溃与全工程零编译警告"
                ],
                highlightsEN: [
                    "Eliminated the duplicate Unicode infinity glyph next to SF Symbol infinity on Endless Combo Flow controls across both iPhone Settings and iPad Soundboard",
                    "Added a horizontal Curated Mixes shelf in Specimen Vault, compact floating active-mix Next/Stop controls on stage, and a 2×2 iPad Soundboard quick-launch grid",
                    "Hardened reliability with a 500-tick randomized multi-tool physics fuzz harness and 16-way Swift 6 concurrent binaural DSP stress tests at 0 compiler warnings"
                ]
            ),
            NieNieChangelogEntry(
                version: "1.92",
                releaseDateISO: "2026-12-27",
                headlineZH: "双耳声学 EQ 四档调校 · 无限连捏续杯与双语实时检索",
                headlineEN: "4-Mode Binaural EQ Studio, Endless Combo Flow & Live Bilingual Search",
                highlightsZH: [
                    "新增 4 档实时音频线程双耳 EQ 预设：微距棚拍、贴耳耳语（强化 4–12 kHz 近耳空气感与双耳时间差）、极寒清脆（强化冰晶高频瞬态）与低频助眠（温暖 120–450 Hz 并柔化 9 kHz 以上高频）",
                    "推出「无限连捏续杯」心流模式：碎裂慢动作结束后自动无缝续杯新标本，完整延续高达 999 连击的解压心流",
                    "典藏库升级双语实时检索（支持中文日常词、英文与工具筛选），打开设置立即唤醒实时双耳频谱脉冲预览，并实现全工程 Swift 6 零警告构建"
                ],
                highlightsEN: [
                    "Added 4 real-time audio-thread Binaural EQ presets: Macro Studio, Close Whisper (4–12 kHz air & wider ITD), Sub-Zero Crisp (sharpened crystal transients), and Deep Velvet (warm 120–450 Hz bass & >9 kHz sleep roll-off)",
                    "Introduced Endless Auto-Refill Combo Flow: seamlessly respawns unbroken specimens after slow-motion shatter while carrying combo streaks up to 999x",
                    "Added instant case- and diacritic-insensitive bilingual search across all 34 specimens, live Settings spectrogram pulse preview, and zero-warning Swift 6 StoreKit 2 concurrency"
                ]
            ),
            NieNieChangelogEntry(
                version: "1.72",
                releaseDateISO: "2026-12-27",
                headlineZH: "多面体晶裂碎片 · iPad 精雕侧栏与零截断顶栏胶囊",
                headlineEN: "Faceted Polyhedral Shards, Sculpted iPad Soundboard & Zero-Truncation Pills",
                highlightsZH: [
                    "全面重构 3D 碎裂碎片为不规则多面体解理晶体，同时贴合外层脆壳与对比鲜明的湿润/晶莹内瓤 PBR 材质，彻底告别方片状碎片",
                    "重构 iPad Pro 13 英寸声学侧栏为紧凑悬浮玻璃面板，新增材质物理 DNA 三维读数、2×2 双耳 EQ 快捷切换与无限续杯开关，消除底部大面积留白",
                    "全面校验 34 件标本英文短名（全部 <= 12 字符）与中文短名（全部 <= 5 字符），iPhone 顶部胶囊再无省略号截断"
                ],
                highlightsEN: [
                    "Replaced flat tile shatter pieces with procedural irregular faceted polyhedral shards textured with both outer shell and rich contrasting inner-flesh PBR materials",
                    "Redesigned the iPad Pro 13-inch Studio Soundboard into a compact floating glass stack with Material DNA readouts, 2x2 Binaural EQ quick switcher, and Endless Flow control",
                    "Audited all 34 specimen short names (<= 12 chars EN, <= 5 chars ZH) to eliminate top-pill ellipsis truncation across compact iPhone widths"
                ]
            ),
            NieNieChangelogEntry(
                version: "1.52",
                releaseDateISO: "2026-12-27",
                headlineZH: "实机像素审计光影重构 · 晶透冰块与雕塑级冻青提",
                headlineEN: "Simulator Pixel Audit Photorealism Overhaul — Filmic HDR, Sculptural Grape & Crystal Ice",
                highlightsZH: [
                    "根据 Checkpoint CI #1 28 张实机截图审计，拉远微距影棚镜头并锁定电影级 HDR 曝光（暗夜 -0.35 / 浅色 -0.42），彻底根治冰霜、水晶冰块与浅色香皂的高光过曝",
                    "重塑极寒冻青提为饱满翡翠果簇与稀疏闪耀冰霜微晶，重制透明手凿水晶冰块并内置随裂纹增亮的内部应力解理面与悬浮气泡",
                    "精雕薰衣草手工皂凹槽卷屑与高对比气泡膜凹陷形变，全线 3D 工具比例与构图留白更具画廊质感"
                ],
                highlightsEN: [
                    "Acted on Checkpoint CI #1 real Simulator pixel audit: pulled back the macro gallery camera and calibrated clip-free HDR exposure (-0.35 Dark / -0.42 Light) to eliminate highlight blowout",
                    "Rebuilt Frosted Emerald Grape as a jewel-toned sculptural cluster with sparse rime crystals and Crystal Ice as a see-through beveled cube with internal stress cleavage planes and trapped air bubbles",
                    "Sculpted concave lavender soap channels with translucent ribbon curls and crisp shadow-casting bubble wrap geometry with balanced gallery framing"
                ]
            ),
            NieNieChangelogEntry(
                version: "1.32",
                releaseDateISO: "2026-12-27",
                headlineZH: "初见 捏捏万物 · 34 件 3D 超拟真双耳解压 ASMR",
                headlineEN: "Introducing NieNie Everything — 34 Hyper-Real 3D Binaural ASMR Specimens",
                highlightsZH: [
                    "收录 34 件影棚级 3D 物理标本（12 件永久免费 + 22 件可选 $0.99 单品或 $4.99 全套典藏库），每件付费标本均开放 5 秒免费实机试捏",
                    "六大专属物理工具：双指捏碎、薄刃切片、刻刀卷屑、黄铜敲裂、黑胡桃压滚与逐粒爆破，支持实时裂纹蔓延与碎裂慢动作",
                    "44.1 kHz 实时双耳立体声学引擎（ITD 双耳时间差 + ILD 声强差 + 近耳高频增强），涵盖 12 套材质物理声学模型与 4 大声学影棚",
                    "完全支持与音乐/播客后台共存，内置 3 档护温帧率控制、16 项解压成就与离线桌面小组件，零广告零追踪"
                ],
                highlightsEN: [
                    "34 hyper-real 3D tactile specimens (12 completely free + 22 optional $0.99 unlocks or $4.99 All-Access Vault), with a 5-second live tactile preview on every Vault item",
                    "6 bespoke physical tools — Pinch & Crush, Damascus Slice, Artisan Carve, Brass Tap, Walnut Roller, and Pop & Burst — with progressive crack fissures and slow-motion shatter",
                    "44.1 kHz stereo binaural procedural DSP (ITD + ILD + Ear-Proximity Shelf) driving 12 physical material acoustic models across 4 studio soundstages",
                    "Seamless background music coexistence, 3-tier thermal control, 16 tactile milestones, offline WidgetKit companion, zero ads, and zero tracking"
                ]
            ),
            NieNieChangelogEntry(
                version: "1.00",
                releaseDateISO: "2026-12-27",
                headlineZH: "视觉宪章与物理基础架构 · 双主题对比度与纯 UIKit 触感",
                headlineEN: "Visual Constitution & Tactile Foundation — Dual-Theme WCAG & Pure UIKit Haptics",
                highlightsZH: [
                    "确立「暗夜黑曜 × 卡拉拉浅色工坊」双主题设计宪章，全部文字与按钮对比度经 W3C WCAG 2.1 数学校验达标（>= 4.5:1）",
                    "搭建简体中文与英文全量双语本地化体系，并实现基于纯 UIKit 反馈引擎的 10 种低功耗多相触觉震动波形",
                    "落地 3 档护温帧率治理（30fps 护温 / 60fps 均衡 / 4x MSAA 影棚）与零追踪、仅 CA92.1 本地存储的隐私架构"
                ],
                highlightsEN: [
                    "Established the Studio Obsidian Dark x Carrara Atelier Light visual constitution with mathematically verified W3C WCAG 2.1 contrast ratios (>= 4.5:1 across all inks)",
                    "Built complete bilingual Simplified Chinese & English localization alongside a 10-pattern pure UIKit tactile haptic feedback engine with Low Power Mode gating",
                    "Engineered 3-tier thermal frame-rate governance (Eco 30fps / Balanced 60fps / Studio 4x AA) and a strict zero-tracking, CA92.1-only privacy foundation"
                ]
            )
        ]
    }
}
