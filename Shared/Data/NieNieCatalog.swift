import Foundation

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
            shortNameEN: "Raw Honeycomb",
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
            shortNameEN: "Velvet Powder",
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
            shortNameEN: "Baguette Crust",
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
            shortNameEN: "Flaky Sea Salt",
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
            shortNameEN: "Autumn Leaf",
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
            shortNameEN: "Frozen Berry",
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
            shortNameEN: "Frozen Berries",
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
            shortNameEN: "Caramel Macaron",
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
            shortNameEN: "Flaky Croissant",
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
            shortNameEN: "Thin Porcelain",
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
            shortNameEN: "Terracotta Clay",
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
            shortNameEN: "Lavender Soap",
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
            shortNameEN: "Crisp Cucumber",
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
            shortNameEN: "Macadamia Nut",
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
            shortNameEN: "Crunchy Floam",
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

    // MARK: - Lookup Helpers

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
            )
        ]
    }
}
