import Foundation
import SwiftUI

// MARK: - NieNieLanguage SwiftUI & Locale Extensions

/// Bilingual presentation and locale helpers extending the shared `NieNieLanguage` enum (`Shared/Models/NieNieModels.swift`).
public extension NieNieLanguage {
    /// Resolves `.system` into a concrete `.zhHans` or `.en` display language.
    var resolved: NieNieLanguage {
        switch self {
        case .system: return Self.systemDefault
        case .zhHans: return .zhHans
        case .en: return .en
        }
    }

    /// True when the active (or system-resolved) language is Simplified Chinese.
    var isChinese: Bool {
        resolved == .zhHans
    }

    var displayName: String {
        switch self {
        case .system: return Self.systemDefault == .zhHans ? "跟随系统" : "Follow System"
        case .zhHans: return "简体中文"
        case .en: return "English"
        }
    }

    /// Compact HUD toggle badge showing the opposite switch target (`EN` / `中文`).
    var toggleBadgeTitle: String {
        isChinese ? "EN" : "中文"
    }

    var toggled: NieNieLanguage {
        isChinese ? .en : .zhHans
    }

    var locale: Locale {
        Locale(identifier: resolved.rawValue)
    }

    static var systemDefault: NieNieLanguage {
        let preferred = Locale.preferredLanguages.first?.lowercased() ?? "en"
        return preferred.hasPrefix("zh") ? .zhHans : .en
    }
}

// MARK: - SwiftUI Environment Key & View Extension

private struct NieNieLanguageEnvironmentKey: EnvironmentKey {
    static let defaultValue: NieNieLanguage = .zhHans
}

public extension EnvironmentValues {
    var nienieLanguage: NieNieLanguage {
        get { self[NieNieLanguageEnvironmentKey.self] }
        set { self[NieNieLanguageEnvironmentKey.self] = newValue }
    }
}

public extension View {
    func nienieLanguage(_ language: NieNieLanguage) -> some View {
        environment(\.nienieLanguage, language)
    }
}

// MARK: - NieNieL10n Structured Bilingual Catalog

/// Complete Simplified Chinese × English localization catalog for NieNie Everything (`com.kzg.nienie`).
/// Every HUD label is intentionally concise to guarantee zero truncation on 375pt iPhone SE through iPad Pro 13".
public enum NieNieL10n: Sendable {
    public static func t(_ zh: String, _ en: String, _ lang: NieNieLanguage) -> String {
        lang.isChinese ? zh : en
    }

    public static func t(_ zh: String, _ en: String, lang: NieNieLanguage) -> String {
        lang.isChinese ? zh : en
    }

    // MARK: Brand

    public enum Brand: Sendable {
        public static let monogram = "NIENIE"

        public static func appTitle(_ lang: NieNieLanguage) -> String {
            t("捏捏万物", "NieNie Everything", lang)
        }

        public static func fullTitle(_ lang: NieNieLanguage) -> String {
            t("捏捏万物 · 3D 双耳声学解压", "NieNie Everything · 3D ASMR", lang)
        }

        public static func shortTitle(_ lang: NieNieLanguage) -> String {
            t("捏捏万物", "NieNie", lang)
        }

        public static func subtitle(_ lang: NieNieLanguage) -> String {
            t("极致 3D 触感捏碎、切皂与双耳 ASMR 棚", "Hyper-Real 3D Tactile & Binaural ASMR", lang)
        }

        public static func studioTitle(_ lang: NieNieLanguage) -> String {
            t("双耳调音台", "Studio Soundboard", lang)
        }

        public static func craftFooter(_ lang: NieNieLanguage) -> String {
            t("零广告 · 离线可用 · 双耳实时物理声学", "Zero Ads · Works Offline · Real-Time Binaural ASMR", lang)
        }

        public static func close(_ lang: NieNieLanguage) -> String { t("完成", "Done", lang) }
        public static func cancel(_ lang: NieNieLanguage) -> String { t("取消", "Cancel", lang) }
        public static func confirm(_ lang: NieNieLanguage) -> String { t("确认", "Confirm", lang) }
        public static func reset(_ lang: NieNieLanguage) -> String { t("重置", "Reset", lang) }
        public static func locked(_ lang: NieNieLanguage) -> String { t("未解锁", "Locked", lang) }
        public static func unlocked(_ lang: NieNieLanguage) -> String { t("已解锁", "Unlocked", lang) }
        public static func active(_ lang: NieNieLanguage) -> String { t("当前", "Active", lang) }
        public static func free(_ lang: NieNieLanguage) -> String { t("免费", "Free", lang) }
        public static func pro(_ lang: NieNieLanguage) -> String { t("尊享", "Pro", lang) }
        public static func playAgain(_ lang: NieNieLanguage) -> String { t("换新标本", "Fresh Item", lang) }
        public static func switchSpecimen(_ lang: NieNieLanguage) -> String { t("换一个", "Switch", lang) }
    }

    // MARK: Tools (6 Tactile Instruments)

    public enum Tools: Sendable {
        public static func sectionTitle(_ lang: NieNieLanguage) -> String {
            t("捏法与刀法", "Tactile Tools", lang)
        }

        public static func pinchCrush(_ lang: NieNieLanguage) -> String { t("双指捏碎", "Pinch & Crush", lang) }
        public static func hinokiKnife(_ lang: NieNieLanguage) -> String { t("薄刃切片", "Damascus Slice", lang) }
        public static func carvingBlade(_ lang: NieNieLanguage) -> String { t("刻刀卷屑", "Artisan Carve", lang) }
        public static func brassSpoon(_ lang: NieNieLanguage) -> String { t("黄铜敲裂", "Brass Tap", lang) }
        public static func walnutRoller(_ lang: NieNieLanguage) -> String { t("压滚碾碎", "Walnut Roller", lang) }
        public static func burstPop(_ lang: NieNieLanguage) -> String { t("逐粒爆破", "Pop & Burst", lang) }

        public static func pinchShort(_ lang: NieNieLanguage) -> String { t("捏碎", "Pinch", lang) }
        public static func sliceShort(_ lang: NieNieLanguage) -> String { t("切片", "Slice", lang) }
        public static func carveShort(_ lang: NieNieLanguage) -> String { t("刻刀", "Carve", lang) }
        public static func tapShort(_ lang: NieNieLanguage) -> String { t("敲裂", "Tap", lang) }
        public static func rollerShort(_ lang: NieNieLanguage) -> String { t("滚压", "Roller", lang) }
        public static func popShort(_ lang: NieNieLanguage) -> String { t("爆破", "Pop", lang) }

        public static func pinchHint(_ lang: NieNieLanguage) -> String {
            t("按住并向内挤压，感受脆裂瞬间", "Press & squeeze inward until it shatters", lang)
        }

        public static func sliceHint(_ lang: NieNieLanguage) -> String {
            t("左右划过标本，切下清脆薄片", "Swipe across the specimen to slice cleanly", lang)
        }

        public static func carveHint(_ lang: NieNieLanguage) -> String {
            t("沿表面轻推，削出丝滑卷屑", "Glide along the surface to peel silky curls", lang)
        }

        public static func tapHint(_ lang: NieNieLanguage) -> String {
            t("轻点不同位置，用黄铜勺敲开脆壳", "Tap anywhere with the brass spoon to crack the shell", lang)
        }

        public static func rollerHint(_ lang: NieNieLanguage) -> String {
            t("横向来回滚压，听浪涌般密集碎响", "Roll smoothly across for cascading crunch waves", lang)
        }

        public static func popHint(_ lang: NieNieLanguage) -> String {
            t("点按或滑过每颗鼓包，左右耳逐粒爆响", "Tap or swipe bubbles for stereo left-right pops", lang)
        }

        public static func toolTitle(for rawValue: String, _ lang: NieNieLanguage) -> String {
            switch rawValue {
            case "pinchCrush": return pinchCrush(lang)
            case "hinokiKnife": return hinokiKnife(lang)
            case "carvingBlade": return carvingBlade(lang)
            case "brassSpoon": return brassSpoon(lang)
            case "walnutRoller": return walnutRoller(lang)
            case "burstPop": return burstPop(lang)
            default: return pinchCrush(lang)
            }
        }

        public static func toolShortTitle(for rawValue: String, _ lang: NieNieLanguage) -> String {
            switch rawValue {
            case "pinchCrush": return pinchShort(lang)
            case "hinokiKnife": return sliceShort(lang)
            case "carvingBlade": return carveShort(lang)
            case "brassSpoon": return tapShort(lang)
            case "walnutRoller": return rollerShort(lang)
            case "burstPop": return popShort(lang)
            default: return pinchShort(lang)
            }
        }

        public static func toolHint(for rawValue: String, _ lang: NieNieLanguage) -> String {
            switch rawValue {
            case "pinchCrush": return pinchHint(lang)
            case "hinokiKnife": return sliceHint(lang)
            case "carvingBlade": return carveHint(lang)
            case "brassSpoon": return tapHint(lang)
            case "walnutRoller": return rollerHint(lang)
            case "burstPop": return popHint(lang)
            default: return pinchHint(lang)
            }
        }
    }

    // MARK: Families (6 Material Families)

    public enum Families: Sendable {
        public static func all(_ lang: NieNieLanguage) -> String { t("全部", "All", lang) }
        public static func frostIce(_ lang: NieNieLanguage) -> String { t("冰霜冻果", "Frost & Ice", lang) }
        public static func sugarGlass(_ lang: NieNieLanguage) -> String { t("脆糖烘焙", "Sugar Glass", lang) }
        public static func mineralChalk(_ lang: NieNieLanguage) -> String { t("矿物粉砖", "Mineral & Chalk", lang) }
        public static func botanicalCrisp(_ lang: NieNieLanguage) -> String { t("脆嫩植感", "Botanical", lang) }
        public static func soapWax(_ lang: NieNieLanguage) -> String { t("香皂火漆", "Soap & Wax", lang) }
        public static func foamSlime(_ lang: NieNieLanguage) -> String { t("气泡花泥", "Foam & Slime", lang) }

        public static func familyTitle(for rawValue: String, _ lang: NieNieLanguage) -> String {
            switch rawValue {
            case "frostIce": return frostIce(lang)
            case "sugarGlass": return sugarGlass(lang)
            case "mineralChalk": return mineralChalk(lang)
            case "botanicalCrisp": return botanicalCrisp(lang)
            case "soapWax": return soapWax(lang)
            case "foamSlime": return foamSlime(lang)
            default: return all(lang)
            }
        }
    }

    // MARK: Studios (4 Acoustic Surfaces)

    public enum Studios: Sendable {
        public static func sectionTitle(_ lang: NieNieLanguage) -> String {
            t("声学录音台面", "Acoustic Studio", lang)
        }

        public static func midnightSlate(_ lang: NieNieLanguage) -> String { t("午夜石板", "Midnight Slate", lang) }
        public static func kyotoHinoki(_ lang: NieNieLanguage) -> String { t("京都桧木", "Kyoto Hinoki", lang) }
        public static func patisserieMarble(_ lang: NieNieLanguage) -> String { t("卡拉拉大理石", "Carrara Marble", lang) }
        public static func velvetBooth(_ lang: NieNieLanguage) -> String { t("丝绒双耳棚", "Velvet Booth", lang) }

        public static func midnightSlateSubtitle(_ lang: NieNieLanguage) -> String {
            t("深邃哑光火山岩 · 清冷聚光与静谧底噪", "Matte obsidian slate · crisp key light & deep silence", lang)
        }

        public static func kyotoHinokiSubtitle(_ lang: NieNieLanguage) -> String {
            t("手刨日本桧木砧板 · 温润木质低频共鸣", "Hand-planed cypress · warm woody low resonance", lang)
        }

        public static func patisserieMarbleSubtitle(_ lang: NieNieLanguage) -> String {
            t("意大利哑光白大理石 · 通透清脆石材反射", "Honed Italian marble · bright crystalline acoustics", lang)
        }

        public static func velvetBoothSubtitle(_ lang: NieNieLanguage) -> String {
            t("吸音深绛丝绒棚 · 贴耳零反射极近麦位", "Sound-absorbing velvet · ultra-close dry binaural booth", lang)
        }

        public static func studioTitle(for rawValue: String, _ lang: NieNieLanguage) -> String {
            switch rawValue {
            case "midnightSlate": return midnightSlate(lang)
            case "kyotoHinoki": return kyotoHinoki(lang)
            case "patisserieMarble": return patisserieMarble(lang)
            case "velvetBooth": return velvetBooth(lang)
            default: return midnightSlate(lang)
            }
        }

        public static func studioSubtitle(for rawValue: String, _ lang: NieNieLanguage) -> String {
            switch rawValue {
            case "midnightSlate": return midnightSlateSubtitle(lang)
            case "kyotoHinoki": return kyotoHinokiSubtitle(lang)
            case "patisserieMarble": return patisserieMarbleSubtitle(lang)
            case "velvetBooth": return velvetBoothSubtitle(lang)
            default: return midnightSlateSubtitle(lang)
            }
        }
    }

    // MARK: HUD (Floating Studio Stage Chrome)

    public enum HUD: Sendable {
        public static func stress(_ lang: NieNieLanguage) -> String { t("应力", "STRESS", lang) }
        public static func fracture(_ lang: NieNieLanguage) -> String { t("裂度", "FRACTURE", lang) }
        public static func cracks(_ lang: NieNieLanguage) -> String { t("裂纹", "CRACKS", lang) }
        public static func slices(_ lang: NieNieLanguage) -> String { t("切片", "SLICES", lang) }
        public static func curls(_ lang: NieNieLanguage) -> String { t("卷屑", "CURLS", lang) }
        public static func popped(_ lang: NieNieLanguage) -> String { t("已爆", "POPPED", lang) }
        public static func combo(_ lang: NieNieLanguage) -> String { t("连击", "COMBO", lang) }
        public static func tingle(_ lang: NieNieLanguage) -> String { t("颅内值", "TINGLE", lang) }
        public static func panLeft(_ lang: NieNieLanguage) -> String { t("左耳", "L", lang) }
        public static func panCenter(_ lang: NieNieLanguage) -> String { t("居中", "C", lang) }
        public static func panRight(_ lang: NieNieLanguage) -> String { t("右耳", "R", lang) }
        public static func slowMo(_ lang: NieNieLanguage) -> String { t("慢镜碎裂", "Slow-Mo", lang) }
        public static func freshSpecimen(_ lang: NieNieLanguage) -> String { t("换新", "Fresh", lang) }
        public static func shattered(_ lang: NieNieLanguage) -> String { t("完美碎裂", "Shattered", lang) }
        public static func complete(_ lang: NieNieLanguage) -> String { t("解压完成", "Complete", lang) }
        public static func exportCard(_ lang: NieNieLanguage) -> String { t("声学卡片", "Card", lang) }
        public static func vaultButton(_ lang: NieNieLanguage) -> String { t("标本库", "Vault", lang) }
        public static func studioButton(_ lang: NieNieLanguage) -> String { t("台面", "Studio", lang) }
        public static func soundButton(_ lang: NieNieLanguage) -> String { t("声学", "Sound", lang) }
        public static func settingsButton(_ lang: NieNieLanguage) -> String { t("设置", "Settings", lang) }

        public static func trialBadge(_ lang: NieNieLanguage) -> String {
            t("5秒试捏", "5s Trial", lang)
        }

        public static func trialRemaining(_ seconds: Int, _ lang: NieNieLanguage) -> String {
            let safeSeconds = max(seconds, 0)
            return lang.isChinese ? "免费试捏 \(safeSeconds)s" : "Free Trial \(safeSeconds)s"
        }

        public static func trialEnded(_ lang: NieNieLanguage) -> String {
            t("试捏体验已结束", "5s Preview Complete", lang)
        }

        public static func keyboardHints(_ lang: NieNieLanguage) -> String {
            t("Space 换新 · 1-6 工具 · ⌘1-4 台面 · ⌘V 标本库 · ⌘M 静音",
              "Space Fresh · 1-6 Tools · ⌘1-4 Studio · ⌘V Vault · ⌘M Mute",
              lang)
        }

        public static func endlessShort(_ lang: NieNieLanguage) -> String {
            t("连捏续杯", "Endless Flow", lang)
        }

        public static func endlessAutoRefillToast(_ combo: Int, _ lang: NieNieLanguage) -> String {
            let safeCombo = max(0, combo)
            return lang.isChinese
                ? "自动续杯 · ×\(safeCombo) 连击延续"
                : "Auto-Refill · ×\(safeCombo) Combo Kept"
        }
    }

    // MARK: Vault (34-Specimen Collection)

    public enum Vault: Sendable {
        public static func title(_ lang: NieNieLanguage) -> String { t("万物标本库", "Specimen Vault", lang) }
        public static func subtitle(_ lang: NieNieLanguage) -> String {
            t("12 款永久免费 + 22 款匠心尊享标本", "12 Free Forever + 22 Artisan Pro Specimens", lang)
        }
        public static func searchPlaceholder(_ lang: NieNieLanguage) -> String {
            t("搜索冰冻葡萄、冰块、肥皂、花泥…", "Search grape, ice, soap, foam…", lang)
        }
        public static func clearSearch(_ lang: NieNieLanguage) -> String {
            t("清除", "Clear", lang)
        }
        public static func searchResultCount(_ count: Int, _ lang: NieNieLanguage) -> String {
            let safeCount = max(0, count)
            return lang.isChinese ? "匹配 \(safeCount) 件标本" : "\(safeCount) matching"
        }
        public static func noSearchResults(_ lang: NieNieLanguage) -> String {
            t("未找到匹配的标本，试试搜索「葡萄」「冰」「肥皂」「花泥」",
              "No matching specimens. Try \"grape\", \"ice\", \"soap\", or \"foam\".",
              lang)
        }
        public static func materialDNA(_ lang: NieNieLanguage) -> String {
            t("材质物理 DNA", "Material DNA", lang)
        }
        public static func allFilter(_ lang: NieNieLanguage) -> String { t("全部 34", "All 34", lang) }
        public static func freeFilter(_ lang: NieNieLanguage) -> String { t("免费 12", "Free 12", lang) }
        public static func proFilter(_ lang: NieNieLanguage) -> String { t("尊享 22", "Pro 22", lang) }
        public static func favoritesFilter(_ lang: NieNieLanguage) -> String { t("收藏", "Favorites", lang) }
        public static func dailyFeatured(_ lang: NieNieLanguage) -> String { t("今日推荐", "Daily Pick", lang) }
        public static func freeBadge(_ lang: NieNieLanguage) -> String { t("免费", "Free", lang) }
        public static func ownedBadge(_ lang: NieNieLanguage) -> String { t("已拥有", "Owned", lang) }
        public static func proBadge(_ lang: NieNieLanguage) -> String { t("尊享", "Pro", lang) }
        public static func tryFiveSeconds(_ lang: NieNieLanguage) -> String { t("试捏 5 秒", "5s Free Try", lang) }
        public static func selectSpecimen(_ lang: NieNieLanguage) -> String { t("放上台面", "Place on Stage", lang) }
        public static func unlockNow(_ lang: NieNieLanguage) -> String { t("立即解锁", "Unlock", lang) }
        public static func hardness(_ lang: NieNieLanguage) -> String { t("硬度", "Hardness", lang) }
        public static func brittleness(_ lang: NieNieLanguage) -> String { t("脆度", "Brittleness", lang) }
        public static func wetness(_ lang: NieNieLanguage) -> String { t("水润", "Wetness", lang) }
        public static func supportedTools(_ lang: NieNieLanguage) -> String { t("适配工具", "Compatible Tools", lang) }
        public static func acousticNotes(_ lang: NieNieLanguage) -> String { t("声学质地", "Acoustic Texture", lang) }
        public static func emptyFavorites(_ lang: NieNieLanguage) -> String {
            t("轻点标本卡片星标，收藏你最上头的解压质地", "Star any specimen to keep your favorite textures close", lang)
        }
        public static func collectionTitle(_ lang: NieNieLanguage) -> String { t("解压档案", "Session Archive", lang) }
        public static func totalCrushed(_ lang: NieNieLanguage) -> String { t("累计解压", "Total Crushed", lang) }
        public static func bestCombo(_ lang: NieNieLanguage) -> String { t("最高连击", "Best Combo", lang) }
        public static func recentSessions(_ lang: NieNieLanguage) -> String { t("最近记录", "Recent Sessions", lang) }
        public static func noSessionsYet(_ lang: NieNieLanguage) -> String {
            t("捏碎第一件标本后，声学记录会展示在这里", "Crush your first specimen to log acoustic telemetry here", lang)
        }

        public static func unlockedProgress(_ unlocked: Int, _ total: Int, _ lang: NieNieLanguage) -> String {
            lang.isChinese ? "已解锁 \(unlocked) / \(total)" : "\(unlocked) / \(total) Unlocked"
        }
    }

    // MARK: IAP (StoreKit 2 Ethical Unlocks)

    public enum IAP: Sendable {
        public static func vaultPassTitle(_ lang: NieNieLanguage) -> String {
            t("全馆通行证 · 一次性解锁全部 34 件", "All-Access Vault · All 34 Specimens", lang)
        }

        public static func vaultPassSubtitle(_ lang: NieNieLanguage) -> String {
            t("包含全部 22 款尊享标本，永久买断、无订阅、零广告", "Unlock all 22 Pro specimens forever · One-time · No subscription", lang)
        }

        public static func vaultPassValueTag(_ lang: NieNieLanguage) -> String {
            t("超值省 77%", "Save 77%", lang)
        }

        public static func unlockAllButton(_ price: String, _ lang: NieNieLanguage) -> String {
            lang.isChinese ? "全馆买断 \(price)" : "Unlock All \(price)"
        }

        public static func unlockSingleButton(_ price: String, _ lang: NieNieLanguage) -> String {
            lang.isChinese ? "单件解锁 \(price)" : "Unlock \(price)"
        }

        public static func restorePurchases(_ lang: NieNieLanguage) -> String {
            t("恢复购买", "Restore Purchases", lang)
        }

        public static func restoring(_ lang: NieNieLanguage) -> String {
            t("正在恢复…", "Restoring…", lang)
        }

        public static func purchasing(_ lang: NieNieLanguage) -> String {
            t("正在确认购买…", "Processing…", lang)
        }

        public static func purchaseSuccess(_ lang: NieNieLanguage) -> String {
            t("解锁成功，尽情享受双耳解压！", "Unlocked! Enjoy unlimited sessions.", lang)
        }

        public static func purchaseCancelled(_ lang: NieNieLanguage) -> String {
            t("已取消购买", "Purchase cancelled", lang)
        }

        public static func purchasePending(_ lang: NieNieLanguage) -> String {
            t("等待家庭审批确认中", "Awaiting approval", lang)
        }

        public static func purchaseFailed(_ lang: NieNieLanguage) -> String {
            t("购买未完成，请稍后重试", "Purchase could not complete. Please try again.", lang)
        }

        public static func alreadyUnlocked(_ lang: NieNieLanguage) -> String {
            t("已拥有全部 34 件标本", "All 34 Specimens Owned", lang)
        }

        public static func trialBannerTitle(_ lang: NieNieLanguage) -> String {
            t("喜欢这件标本的脆响吗？", "Love this texture?", lang)
        }

        public static func trialBannerBody(_ lang: NieNieLanguage) -> String {
            t("单件仅需一次性买断，或直接解锁全馆 34 件标本；12 款免费标本随时畅玩。",
              "Unlock this specimen once, grab the All-Access Vault, or continue playing all 12 Free specimens anytime.",
              lang)
        }

        public static func oneTimePurchaseNote(_ lang: NieNieLanguage) -> String {
            t("一次性买断 · 无自动续费 · 支持跨设备恢复购买", "One-time purchase · No subscription · Restorable on all devices", lang)
        }
    }

    // MARK: Acoustics (Binaural Stereo DSP)

    public enum Acoustics: Sendable {
        public static func sectionTitle(_ lang: NieNieLanguage) -> String {
            t("双耳空间声学", "Binaural Acoustics", lang)
        }

        public static func binauralSubtitle(_ lang: NieNieLanguage) -> String {
            t("佩戴耳机体验指尖跟随的左右耳微时差声场", "Wear headphones for finger-tracked left-right binaural immersion", lang)
        }

        public static func asmrVolume(_ lang: NieNieLanguage) -> String { t("拟音主音量", "ASMR Foley Level", lang) }
        public static func roomAmbience(_ lang: NieNieLanguage) -> String { t("棚内环境音", "Room Ambience", lang) }
        public static func binauralWidth(_ lang: NieNieLanguage) -> String { t("双耳声场宽度", "Binaural Width", lang) }
        public static func earProximity(_ lang: NieNieLanguage) -> String { t("贴耳高频增益", "Ear Proximity Boost", lang) }
        public static func mixWithMusic(_ lang: NieNieLanguage) -> String { t("与背景音乐共存", "Mix With Music", lang) }
        public static func mixWithMusicDetail(_ lang: NieNieLanguage) -> String {
            t("开启后可边听 Apple Music / 播客边解压", "Keep Apple Music, Spotify, or podcasts playing", lang)
        }
        public static func muteAudio(_ lang: NieNieLanguage) -> String { t("静音", "Mute", lang) }
        public static func unmuteAudio(_ lang: NieNieLanguage) -> String { t("恢复声音", "Unmute", lang) }
        public static func headphonesTip(_ lang: NieNieLanguage) -> String {
            t("推荐佩戴 AirPods 或入耳耳机", "Best experienced with headphones", lang)
        }
        public static func liveSpectrogram(_ lang: NieNieLanguage) -> String { t("实时 24 频段声谱", "Live 24-Band Spectrum", lang) }
        public static func leftEar(_ lang: NieNieLanguage) -> String { t("左耳 L", "Left L", lang) }
        public static func rightEar(_ lang: NieNieLanguage) -> String { t("右耳 R", "Right R", lang) }
        public static func peakFreq(_ lang: NieNieLanguage) -> String { t("主频", "Peak", lang) }
        public static func stereoPan(_ lang: NieNieLanguage) -> String { t("声像", "Pan", lang) }

        public static func profileTitle(for rawValue: String, _ lang: NieNieLanguage) -> String {
            switch rawValue {
            case "crystalIce": return t("冰晶谐振", "Crystal Ice", lang)
            case "frozenFruit": return t("冰壳多汁", "Frozen Fruit", lang)
            case "sugarGlass": return t("脆糖玻璃", "Sugar Glass", lang)
            case "wetHoneycomb": return t("湿润巢蜜", "Wet Honeycomb", lang)
            case "powderyChalk": return t("干爽粉砖", "Powdery Chalk", lang)
            case "crispyBakery": return t("千层酥皮", "Crispy Bakery", lang)
            case "soapCarving": return t("丝滑切皂", "Soap Carving", lang)
            case "granularSand": return t("绵密流沙", "Granular Sand", lang)
            case "crispBotanical": return t("清脆植纤维", "Crisp Botanical", lang)
            case "airyFoam": return t("干花泥微孔", "Airy Foam", lang)
            case "bubblePop": return t("弹韧气泡膜", "Bubble Pop", lang)
            case "ceramicMineral": return t("瓷釉矿石", "Ceramic Mineral", lang)
            default: return t("双耳拟音", "Binaural Foley", lang)
            }
        }

        public static func eqSectionTitle(_ lang: NieNieLanguage) -> String {
            t("双耳声学 EQ", "Binaural EQ", lang)
        }

        public static func eqPresetTitle(for rawValue: String, _ lang: NieNieLanguage) -> String {
            switch rawValue {
            case "standardMacro": return t("微距棚拍", "Macro Studio", lang)
            case "ultraCloseWhisper": return t("贴耳耳语", "Close Whisper", lang)
            case "subZeroCrisp": return t("极寒清脆", "Sub-Zero Crisp", lang)
            case "deepRelaxBass": return t("低频助眠", "Deep Velvet", lang)
            default: return t("微距棚拍", "Macro Studio", lang)
            }
        }

        public static func eqPresetSubtitle(for rawValue: String, _ lang: NieNieLanguage) -> String {
            switch rawValue {
            case "standardMacro":
                return t("均衡棚拍参考曲线 · 忠实还原材质本音", "Balanced studio reference · true material fidelity", lang)
            case "ultraCloseWhisper":
                return t("增强 4–12kHz 贴耳气声 · 拓宽双耳声场", "Lifts 4–12kHz ear-proximity air · wider stereo ITD", lang)
            case "subZeroCrisp":
                return t("锐化高频瞬态与冰晶谐振 · 脆响更透亮", "Sharpens crystal transients & high-Q resonances", lang)
            case "deepRelaxBass":
                return t("丰润 120–450Hz 低频暖度 · 柔化高频助眠", "Warms 120–450Hz velvet lows · gentle sleep roll-off", lang)
            default:
                return t("均衡棚拍参考曲线 · 忠实还原材质本音", "Balanced studio reference · true material fidelity", lang)
            }
        }
    }

    // MARK: Settings & Thermal Governance

    public enum Settings: Sendable {
        public static func title(_ lang: NieNieLanguage) -> String { t("工作室设置", "Studio Settings", lang) }
        public static func appearanceSection(_ lang: NieNieLanguage) -> String { t("外观与语言", "Appearance & Language", lang) }
        public static func themeMode(_ lang: NieNieLanguage) -> String { t("主题氛围", "Theme", lang) }
        public static func language(_ lang: NieNieLanguage) -> String { t("界面语言", "Language", lang) }
        public static func graphicsSection(_ lang: NieNieLanguage) -> String { t("画质与温控", "Graphics & Thermal", lang) }
        public static func qualityTier(_ lang: NieNieLanguage) -> String { t("渲染档位", "Quality Tier", lang) }
        public static func eco30Title(_ lang: NieNieLanguage) -> String { t("节能 30 FPS", "Eco 30", lang) }
        public static func eco30Detail(_ lang: NieNieLanguage) -> String { t("长时助眠省电 · 最低机身发热", "Coolest thermals · ideal for bedtime", lang) }
        public static func balanced60Title(_ lang: NieNieLanguage) -> String { t("均衡 60 FPS", "Balanced 60", lang) }
        public static func balanced60Detail(_ lang: NieNieLanguage) -> String { t("2x 抗锯齿 · 丝滑触感与续航兼得", "2x MSAA · smooth 60 FPS daily default", lang) }
        public static func studioAATitle(_ lang: NieNieLanguage) -> String { t("棚拍 4x AA", "Studio AA", lang) }
        public static func studioAADetail(_ lang: NieNieLanguage) -> String { t("4x 超采晶体细节 · Pro 机型推荐", "4x MSAA macro fidelity · best on Pro", lang) }
        public static func tactileSection(_ lang: NieNieLanguage) -> String { t("触觉与画面反馈", "Tactile & Visuals", lang) }
        public static func hapticsToggle(_ lang: NieNieLanguage) -> String { t("精细震动反馈", "Tactile Haptics", lang) }
        public static func hapticsDetail(_ lang: NieNieLanguage) -> String { t("纯系统触觉引擎，低电量模式自动礼让", "Pure UIKit haptics · yields in Low Power Mode", lang) }
        public static func slowMoToggle(_ lang: NieNieLanguage) -> String { t("碎裂瞬间慢动作", "Shatter Slow-Mo", lang) }
        public static func slowMoDetail(_ lang: NieNieLanguage) -> String { t("击穿瞬间放慢晶体飞溅轨迹", "Brief cinematic slow-motion on shatter", lang) }
        public static func endlessFlowToggle(_ lang: NieNieLanguage) -> String { t("连捏续杯模式", "Endless Combo Flow", lang) }
        public static func endlessFlowDetail(_ lang: NieNieLanguage) -> String {
            t("碎裂后自动续杯全新标本，连击数无缝延续", "Auto-refills a fresh specimen after shatter, keeping your combo alive", lang)
        }
        public static func spectrogramToggle(_ lang: NieNieLanguage) -> String { t("显示实时声谱条", "Live Spectrogram", lang) }
        public static func spectrogramDetail(_ lang: NieNieLanguage) -> String { t("在舞台底部展示 24 频段双耳频谱", "Show 24-band binaural strip on stage", lang) }
        public static func keyboardSection(_ lang: NieNieLanguage) -> String { t("外接键盘快捷键", "Keyboard Shortcuts", lang) }
        public static func privacySection(_ lang: NieNieLanguage) -> String { t("隐私与数据", "Privacy & Data", lang) }
        public static func privacyBadge(_ lang: NieNieLanguage) -> String { t("零追踪 · 本地离线存储", "Zero Tracking · Local Only", lang) }
        public static func privacyDetail(_ lang: NieNieLanguage) -> String {
            t("所有解压记录仅保存于你的设备，不收集个人数据，无第三方广告 SDK。",
              "All session logs remain strictly on-device. Zero tracking and zero third-party ad SDKs.",
              lang)
        }
        public static func resetProgress(_ lang: NieNieLanguage) -> String { t("清空本地记录", "Reset Local Stats", lang) }
        public static func resetConfirmTitle(_ lang: NieNieLanguage) -> String { t("清空解压记录？", "Reset Local Stats?", lang) }
        public static func resetConfirmBody(_ lang: NieNieLanguage) -> String {
            t("将清空本地解压历史与成就进度；已购买的标本权益不受影响。",
              "Clears local session history and achievement counters. Purchased specimens stay unlocked.",
              lang)
        }
        public static func aboutSection(_ lang: NieNieLanguage) -> String { t("关于捏捏万物", "About NieNie", lang) }
        public static func versionLabel(_ lang: NieNieLanguage) -> String { t("当前版本", "Version", lang) }
        public static func changelogButton(_ lang: NieNieLanguage) -> String { t("演进日志", "Evolution Log", lang) }
        public static func supportLink(_ lang: NieNieLanguage) -> String { t("帮助与支持", "Support", lang) }
        public static func privacyPolicyLink(_ lang: NieNieLanguage) -> String { t("隐私政策", "Privacy Policy", lang) }
    }

    // MARK: Achievements (16 Tactile Milestones)

    public enum Achievements: Sendable {
        public static func title(_ lang: NieNieLanguage) -> String { t("声学成就", "Achievements", lang) }
        public static func subtitle(_ lang: NieNieLanguage) -> String { t("16 项触感与双耳大师徽章", "16 Tactile & Binaural Milestones", lang) }

        public static func unlockedCount(_ unlocked: Int, _ total: Int, _ lang: NieNieLanguage) -> String {
            lang.isChinese ? "已达成 \(unlocked) / \(total)" : "\(unlocked) / \(total) Earned"
        }

        public static func title(for rawValue: String, _ lang: NieNieLanguage) -> String {
            switch rawValue {
            case "firstCrunch": return t("初闻脆响", "First Crunch", lang)
            case "tenCrushes": return t("十次解压", "Tenfold Calm", lang)
            case "fiftyCrushes": return t("五十声景", "Fifty Foley", lang)
            case "hundredCrushes": return t("百件大师", "Centurion Crush", lang)
            case "frostMaster": return t("寒霜收藏家", "Frost Master", lang)
            case "knifeVirtuoso": return t("薄刃宗师", "Blade Virtuoso", lang)
            case "soapSculptor": return t("卷皂匠人", "Soap Sculptor", lang)
            case "sugarBreaker": return t("脆糖鉴赏家", "Sugar Breaker", lang)
            case "bubblePopper": return t("气泡终结者", "Bubble Popper", lang)
            case "binauralExplorer": return t("双耳巡礼", "Binaural Explorer", lang)
            case "comboTwenty": return t("二十连脆", "20x Flow Combo", lang)
            case "slowMoCollector": return t("凝时碎镜", "Slow-Mo Collector", lang)
            case "allFourStudios": return t("四棚行者", "Four Studios", lang)
            case "allSixTools": return t("六器精通", "Six-Tool Artisan", lang)
            case "freeTwelveComplete": return t("十二初体验", "Free Twelve Complete", lang)
            case "asmrGrandmaster": return t("捏捏万物大宗师", "ASMR Grandmaster", lang)
            default: return t("声学勋章", "Milestone", lang)
            }
        }

        public static func detail(for rawValue: String, _ lang: NieNieLanguage) -> String {
            switch rawValue {
            case "firstCrunch": return t("完成你的第一次标本解压", "Complete your very first specimen session", lang)
            case "tenCrushes": return t("累计完成 10 次标本解压", "Complete 10 specimen sessions", lang)
            case "fiftyCrushes": return t("累计完成 50 次标本解压", "Complete 50 specimen sessions", lang)
            case "hundredCrushes": return t("累计完成 100 次标本解压", "Complete 100 specimen sessions", lang)
            case "frostMaster": return t("捏碎冰冻青提与手雕老冰块", "Crush both Frozen Grape and Crystal Ice Cube", lang)
            case "knifeVirtuoso": return t("使用薄刃切片完成 10 次切片", "Complete 10 sessions with Damascus Slice", lang)
            case "soapSculptor": return t("使用刻刀卷屑削出 30 卷细腻薄片", "Carve 30 silky curls with Artisan Carve", lang)
            case "sugarBreaker": return t("敲裂 5 件脆糖与烘焙标本", "Crack 5 Sugar Glass & Pastry specimens", lang)
            case "bubblePopper": return t("逐粒爆破累计达到 50 颗气泡", "Pop 50 individual bubbles or berry cells", lang)
            case "binauralExplorer": return t("佩戴耳机触发左右声像全景互动", "Trigger full left-to-right stereo panning", lang)
            case "comboTwenty": return t("单次会话达成 20× 连续声学脉冲", "Reach a 20x tactile combo in one session", lang)
            case "slowMoCollector": return t("在慢镜模式下触发 5 次完美碎裂", "Trigger 5 shatters with Slow-Mo enabled", lang)
            case "allFourStudios": return t("在全部 4 种声学录音台面完成体验", "Complete a session on all 4 studio surfaces", lang)
            case "allSixTools": return t("全部 6 种捏法与刀法各完成至少 1 次", "Complete at least 1 session with all 6 tools", lang)
            case "freeTwelveComplete": return t("集齐全部 12 款免费标本的解压记录", "Crush all 12 Free starter specimens", lang)
            case "asmrGrandmaster": return t("单次颅内值达到 95 分以上并达成 10 项成就", "Score 95+ Tingle and unlock 10 milestones", lang)
            default: return t("继续探索双耳触感世界", "Keep exploring tactile soundscapes", lang)
            }
        }
    }

    // MARK: Export (Session Monograph Card)

    public enum Export: Sendable {
        public static func title(_ lang: NieNieLanguage) -> String { t("声学纪要卡片", "Acoustic Monograph", lang) }
        public static func subtitle(_ lang: NieNieLanguage) -> String { t("1080 × 1350 棚拍级分享卡片", "1080 × 1350 Studio Poster Card", lang) }
        public static func saveToPhotos(_ lang: NieNieLanguage) -> String { t("保存到相册", "Save to Photos", lang) }
        public static func shareCard(_ lang: NieNieLanguage) -> String { t("分享图片", "Share Card", lang) }
        public static func shareMarkdown(_ lang: NieNieLanguage) -> String { t("导出笔记", "Export Notes", lang) }
        public static func savedSuccess(_ lang: NieNieLanguage) -> String { t("已保存至系统相册", "Saved to Photos", lang) }
        public static func photoPermissionDenied(_ lang: NieNieLanguage) -> String {
            t("请在系统设置中允许写入相册", "Enable Photos access in Settings to save", lang)
        }
        public static func specimenLabel(_ lang: NieNieLanguage) -> String { t("标本", "SPECIMEN", lang) }
        public static func toolLabel(_ lang: NieNieLanguage) -> String { t("工具", "TOOL", lang) }
        public static func studioLabel(_ lang: NieNieLanguage) -> String { t("台面", "STUDIO", lang) }
        public static func tingleScoreLabel(_ lang: NieNieLanguage) -> String { t("颅内评分", "TINGLE SCORE", lang) }
        public static func comboPeakLabel(_ lang: NieNieLanguage) -> String { t("峰值连击", "PEAK COMBO", lang) }
        public static func cracksLabel(_ lang: NieNieLanguage) -> String { t("碎裂次数", "FRACTURES", lang) }
        public static func durationLabel(_ lang: NieNieLanguage) -> String { t("时长", "DURATION", lang) }
        public static func acousticSignatureLabel(_ lang: NieNieLanguage) -> String {
            t("双耳频谱指纹", "BINAURAL FREQUENCY SIGNATURE", lang)
        }
        public static func footerCredit(_ lang: NieNieLanguage) -> String {
            t("捏捏万物 · 3D 双耳声学棚", "NieNie Everything · 3D Binaural ASMR Studio", lang)
        }
    }

    // MARK: Playlist (Curated Multi-Specimen ASMR Mixes)

    public enum Playlist: Sendable {
        public static func sectionTitle(_ lang: NieNieLanguage) -> String {
            t("精选 ASMR 连捏专场", "Curated ASMR Mixes", lang)
        }

        public static func activeBadge(_ lang: NieNieLanguage) -> String {
            t("专场连播", "Mix Active", lang)
        }

        public static func nextTrack(_ lang: NieNieLanguage) -> String {
            t("下一件", "Next", lang)
        }

        public static func stopMix(_ lang: NieNieLanguage) -> String {
            t("结束专场", "Stop Mix", lang)
        }

        public static func tracksCount(_ count: Int, _ lang: NieNieLanguage) -> String {
            let safeCount = max(0, count)
            return lang.isChinese ? "\(safeCount) 件素材" : "\(safeCount) specimens"
        }
    }

    // MARK: Monograph (Acoustic Monograph 2.0 Stereo & EQ Telemetry)

    public enum Monograph: Sendable {
        public static func binauralBalance(_ lang: NieNieLanguage) -> String {
            t("双耳声场定位", "Binaural Field", lang)
        }

        public static func eqProfileLabel(_ lang: NieNieLanguage) -> String {
            t("EQ 声学曲线", "EQ Profile", lang)
        }

        public static func leftChannel(_ lang: NieNieLanguage) -> String {
            t("左耳 L", "L", lang)
        }

        public static func rightChannel(_ lang: NieNieLanguage) -> String {
            t("右耳 R", "R", lang)
        }
    }

    // MARK: Changelog

    public enum Changelog: Sendable {
        public static func title(_ lang: NieNieLanguage) -> String { t("版本演进日志", "Evolution Log", lang) }
        public static func subtitle(_ lang: NieNieLanguage) -> String { t("192 轮硬核物理与声学持续打磨", "192-Iteration Material Craftsmanship", lang) }
        public static func currentVersion(_ lang: NieNieLanguage) -> String { t("当前版本", "Current", lang) }
        public static func whatsNew(_ lang: NieNieLanguage) -> String { t("更新亮点", "Highlights", lang) }
        public static func waveLabel(_ lang: NieNieLanguage) -> String { t("演进波次", "Wave", lang) }
    }
}
