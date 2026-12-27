import Foundation
import SwiftUI
import WidgetKit

// MARK: - Local Lightweight Widget Palette (Strictly Shared/-Only, Zero Sources/ References)

/// Lightweight dual-theme palette mirroring Studio Obsidian Dark & Carrara Atelier Light.
public struct NieNieWidgetPalette: Sendable, Equatable {
    public let isDark: Bool
    public let canvas: Color
    public let card: Color
    public let elevated: Color
    public let track: Color
    public let inkPrimary: Color
    public let inkSecondary: Color
    public let inkMuted: Color
    public let accentGold: Color
    public let accentGoldText: Color
    public let accentGoldInk: Color
    public let frostCyan: Color
    public let mintJade: Color
    public let hairline: Color
    public let goldHairline: Color

    public static func color(hex: UInt32, alpha: Double = 1.0) -> Color {
        let safeAlpha: Double = alpha.isFinite ? min(max(alpha, 0.0), 1.0) : 1.0
        let red = Double((hex >> 16) & 0xFF) / 255.0
        let green = Double((hex >> 8) & 0xFF) / 255.0
        let blue = Double(hex & 0xFF) / 255.0
        return Color(.sRGB, red: red, green: green, blue: blue, opacity: safeAlpha)
    }

    /// Studio Obsidian Dark (`#0E0D10` / `#18161C` / `#F4F1EA` / `#D8A85C` / `#78C7D4`)
    public static let studioObsidian = NieNieWidgetPalette(
        isDark: true,
        canvas: color(hex: 0x0E0D10),
        card: color(hex: 0x18161C),
        elevated: color(hex: 0x232029),
        track: color(hex: 0x2E2A36),
        inkPrimary: color(hex: 0xF4F1EA),
        inkSecondary: color(hex: 0xC6C0B8),
        inkMuted: color(hex: 0x9F9890),
        accentGold: color(hex: 0xD8A85C),
        accentGoldText: color(hex: 0xE6BC76),
        accentGoldInk: color(hex: 0x0E0D10),
        frostCyan: color(hex: 0x78C7D4),
        mintJade: color(hex: 0x68B88E),
        hairline: color(hex: 0xF4F1EA, alpha: 0.11),
        goldHairline: color(hex: 0xD8A85C, alpha: 0.38)
    )

    /// Carrara Atelier Light (`#F6F3ED` / `#FFFDF9` / `#191614` / `#9F6E24` / `#2A7B8C`)
    public static let carraraAtelier = NieNieWidgetPalette(
        isDark: false,
        canvas: color(hex: 0xF6F3ED),
        card: color(hex: 0xFFFDF9),
        elevated: color(hex: 0xECE6DC),
        track: color(hex: 0xE2DAD0),
        inkPrimary: color(hex: 0x191614),
        inkSecondary: color(hex: 0x4E4742),
        inkMuted: color(hex: 0x615953),
        accentGold: color(hex: 0x9F6E24),
        accentGoldText: color(hex: 0x7A5216),
        accentGoldInk: color(hex: 0xFFFDF9),
        frostCyan: color(hex: 0x2A7B8C),
        mintJade: color(hex: 0x3D7A5A),
        hairline: color(hex: 0x191614, alpha: 0.11),
        goldHairline: color(hex: 0x9F6E24, alpha: 0.34)
    )

    public static func resolved(for scheme: ColorScheme) -> NieNieWidgetPalette {
        scheme == .dark ? .studioObsidian : .carraraAtelier
    }
}

// MARK: - Local Lightweight Widget Localization

private enum NieNieWidgetStrings: Sendable {
    static var isChinese: Bool {
        let preferred = Locale.preferredLanguages.first?.lowercased() ?? "en"
        return preferred.hasPrefix("zh")
    }

    static func t(_ zh: String, _ en: String) -> String {
        isChinese ? zh : en
    }
}

// MARK: - Timeline Entry & Read-Only Provider (Zero Disk Writes, Midnight Rollover)

public struct NieNieWidgetEntry: TimelineEntry, Sendable {
    public let date: Date
    public let snapshot: NieNieWidgetSnapshot
    public let featuredSpecimen: ASMRSpecimen

    public init(
        date: Date,
        snapshot: NieNieWidgetSnapshot,
        featuredSpecimen: ASMRSpecimen
    ) {
        self.date = date
        self.snapshot = snapshot
        self.featuredSpecimen = featuredSpecimen
    }

    public var featuredSpecimenURL: URL? {
        URL(string: "nienie://specimen/\(featuredSpecimen.id)")
    }

    public var vaultURL: URL? {
        URL(string: "nienie://vault")
    }

    public var vaultProgressFraction: Double {
        let total = max(1, snapshot.totalSpecimensCount)
        return min(1.0, max(0.0, Double(snapshot.unlockedSpecimensCount) / Double(total)))
    }
}

public struct NieNieWidgetProvider: TimelineProvider, Sendable {
    public init() {}

    public func placeholder(in context: Context) -> NieNieWidgetEntry {
        let now = Date()
        return NieNieWidgetEntry(
            date: now,
            snapshot: NieNieWidgetSnapshot.coldFallback,
            featuredSpecimen: NieNieCatalog.dailyFeaturedSpecimen(for: now)
        )
    }

    public func getSnapshot(in context: Context, completion: @escaping (NieNieWidgetEntry) -> Void) {
        let now = Date()
        let snapshot = NieNiePersistence.loadLatestWidgetSnapshot()
        let featured = NieNieCatalog.dailyFeaturedSpecimen(for: now)
        completion(NieNieWidgetEntry(date: now, snapshot: snapshot, featuredSpecimen: featured))
    }

    public func getTimeline(in context: Context, completion: @escaping (Timeline<NieNieWidgetEntry>) -> Void) {
        let now = Date()
        let snapshot = NieNiePersistence.loadLatestWidgetSnapshot()
        let todayFeatured = NieNieCatalog.dailyFeaturedSpecimen(for: now)
        let currentEntry = NieNieWidgetEntry(date: now, snapshot: snapshot, featuredSpecimen: todayFeatured)

        let nextMidnight = Self.nextMidnightRolloverDate(after: now)
        let tomorrowFeatured = NieNieCatalog.dailyFeaturedSpecimen(for: nextMidnight)
        let midnightEntry = NieNieWidgetEntry(date: nextMidnight, snapshot: snapshot, featuredSpecimen: tomorrowFeatured)

        let timeline = Timeline(entries: [currentEntry, midnightEntry], policy: .after(nextMidnight))
        completion(timeline)
    }

    private static func nextMidnightRolloverDate(after date: Date) -> Date {
        let calendar = Calendar.current
        let components = DateComponents(hour: 0, minute: 0, second: 5)
        if let rollover = calendar.nextDate(
            after: date,
            matching: components,
            matchingPolicy: .nextTime
        ) {
            return rollover
        }
        return date.addingTimeInterval(21_600.0)
    }
}

// MARK: - Shared Lightweight Visual Components

private struct NieNieWidgetSpecimenOrb: View {
    let specimen: ASMRSpecimen
    let diameter: CGFloat
    let palette: NieNieWidgetPalette

    var body: some View {
        let primary = NieNieWidgetPalette.color(hex: specimen.primaryHex)
        let inner = NieNieWidgetPalette.color(hex: specimen.innerHex)
        let particle = NieNieWidgetPalette.color(hex: specimen.particleHex)

        ZStack {
            Circle()
                .fill(
                    RadialGradient(
                        colors: [inner, primary, primary.opacity(0.76)],
                        center: .topLeading,
                        startRadius: diameter * 0.06,
                        endRadius: diameter * 0.72
                    )
                )

            Ellipse()
                .fill(particle.opacity(0.62))
                .frame(width: diameter * 0.30, height: diameter * 0.18)
                .offset(x: -diameter * 0.18, y: -diameter * 0.20)
                .rotationEffect(.degrees(-24.0))

            Circle()
                .strokeBorder(palette.goldHairline, lineWidth: 1.0)
        }
        .frame(width: diameter, height: diameter)
    }
}

private struct NieNieWidgetContainerBackdrop: View {
    let palette: NieNieWidgetPalette
    let specimen: ASMRSpecimen

    var body: some View {
        let accent = NieNieWidgetPalette.color(hex: specimen.primaryHex)
        ZStack {
            palette.canvas
            RadialGradient(
                colors: [
                    accent.opacity(palette.isDark ? 0.16 : 0.11),
                    palette.canvas.opacity(0.0)
                ],
                center: .topLeading,
                startRadius: 8.0,
                endRadius: 210.0
            )
        }
    }
}

// MARK: - Home Screen Daily Specimen Widget (.systemSmall, .systemMedium, .systemLarge)

private struct NieNieDailySpecimenWidgetView: View {
    @Environment(\.widgetFamily) private var family
    @Environment(\.colorScheme) private var colorScheme

    let entry: NieNieWidgetEntry

    var body: some View {
        let palette = NieNieWidgetPalette.resolved(for: colorScheme)
        let isZH = NieNieWidgetStrings.isChinese

        Group {
            switch family {
            case .systemSmall:
                smallLayout(palette: palette, isZH: isZH)
            case .systemMedium:
                mediumLayout(palette: palette, isZH: isZH)
            case .systemLarge:
                largeLayout(palette: palette, isZH: isZH)
            default:
                smallLayout(palette: palette, isZH: isZH)
            }
        }
        .widgetURL(entry.featuredSpecimenURL)
        .containerBackground(for: .widget) {
            NieNieWidgetContainerBackdrop(palette: palette, specimen: entry.featuredSpecimen)
        }
    }

    // MARK: Small Layout

    private func smallLayout(palette: NieNieWidgetPalette, isZH: Bool) -> some View {
        let specimen = entry.featuredSpecimen
        let familyTint = NieNieWidgetPalette.color(hex: specimen.family.accentHex)

        return VStack(alignment: .leading, spacing: 6.0) {
            HStack(alignment: .center, spacing: 6.0) {
                VStack(alignment: .leading, spacing: 2.0) {
                    Text(isZH ? "今日推荐" : "DAILY PICK")
                        .font(.system(size: 10.0, weight: .semibold, design: .monospaced))
                        .tracking(0.8)
                        .foregroundStyle(palette.accentGoldText)
                        .lineLimit(1)

                    HStack(spacing: 3.0) {
                        Image(systemName: specimen.family.systemImage)
                            .font(.system(size: 9.0, weight: .semibold))
                        Text(specimen.family.shortTitle(isChinese: isZH))
                            .font(.system(size: 10.0, weight: .medium))
                            .lineLimit(1)
                    }
                    .foregroundStyle(familyTint)
                }

                Spacer(minLength: 4.0)

                NieNieWidgetSpecimenOrb(specimen: specimen, diameter: 30.0, palette: palette)
            }

            Spacer(minLength: 2.0)

            Text(specimen.shortName(isChinese: isZH))
                .font(.system(size: 18.0, weight: .semibold, design: .serif))
                .foregroundStyle(palette.inkPrimary)
                .lineLimit(2)
                .minimumScaleFactor(0.78)

            HStack(spacing: 4.0) {
                Image(systemName: specimen.primaryTool.systemImage)
                    .font(.system(size: 9.5, weight: .semibold))
                Text(specimen.primaryTool.shortTitle(isChinese: isZH))
                    .font(.system(size: 10.5, weight: .semibold))
                    .lineLimit(1)
            }
            .foregroundStyle(palette.inkSecondary)
            .padding(.horizontal, 7.0)
            .padding(.vertical, 3.0)
            .background(Capsule().fill(palette.elevated))
            .overlay(Capsule().strokeBorder(palette.hairline, lineWidth: 0.6))

            Spacer(minLength: 2.0)

            HStack(spacing: 6.0) {
                HStack(spacing: 3.0) {
                    Image(systemName: "sparkles")
                        .font(.system(size: 9.0, weight: .semibold))
                        .foregroundStyle(palette.accentGoldText)
                    Text("\(entry.snapshot.totalCrushes)")
                        .font(.system(size: 11.0, weight: .semibold, design: .monospaced))
                        .monospacedDigit()
                        .foregroundStyle(palette.inkPrimary)
                }

                Spacer(minLength: 4.0)

                Text("\(entry.snapshot.unlockedSpecimensCount)/\(entry.snapshot.totalSpecimensCount)")
                    .font(.system(size: 10.5, weight: .semibold, design: .monospaced))
                    .monospacedDigit()
                    .foregroundStyle(palette.inkMuted)
            }
            .padding(.top, 2.0)
        }
    }

    // MARK: Medium Layout

    private func mediumLayout(palette: NieNieWidgetPalette, isZH: Bool) -> some View {
        let specimen = entry.featuredSpecimen
        let familyTint = NieNieWidgetPalette.color(hex: specimen.family.accentHex)
        let notes = Array(specimen.asmrNotes(isChinese: isZH).prefix(3))

        return HStack(spacing: 12.0) {
            // Left Featured Specimen Column
            VStack(alignment: .leading, spacing: 7.0) {
                HStack(spacing: 6.0) {
                    Text(isZH ? "今日推荐 · 捏捏万物" : "DAILY SPECIMEN")
                        .font(.system(size: 10.0, weight: .semibold, design: .monospaced))
                        .tracking(0.8)
                        .foregroundStyle(palette.accentGoldText)
                        .lineLimit(1)

                    Spacer(minLength: 4.0)

                    HStack(spacing: 3.0) {
                        Image(systemName: specimen.family.systemImage)
                            .font(.system(size: 9.0, weight: .semibold))
                        Text(specimen.family.shortTitle(isChinese: isZH))
                            .font(.system(size: 10.0, weight: .semibold))
                            .lineLimit(1)
                    }
                    .foregroundStyle(familyTint)
                }

                HStack(alignment: .center, spacing: 10.0) {
                    NieNieWidgetSpecimenOrb(specimen: specimen, diameter: 42.0, palette: palette)

                    VStack(alignment: .leading, spacing: 3.0) {
                        Text(specimen.name(isChinese: isZH))
                            .font(.system(size: 17.0, weight: .semibold, design: .serif))
                            .foregroundStyle(palette.inkPrimary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.75)

                        HStack(spacing: 4.0) {
                            Image(systemName: specimen.primaryTool.systemImage)
                                .font(.system(size: 9.5, weight: .semibold))
                            Text(specimen.primaryTool.title(isChinese: isZH))
                                .font(.system(size: 11.0, weight: .medium))
                                .lineLimit(1)
                        }
                        .foregroundStyle(palette.inkSecondary)
                    }
                }

                Spacer(minLength: 2.0)

                // 3 ASMR Notes Subtitle
                if notes.isEmpty == false {
                    Text(notes.joined(separator: " · "))
                        .font(.system(size: 10.5, weight: .medium))
                        .foregroundStyle(palette.inkSecondary)
                        .lineLimit(2)
                        .minimumScaleFactor(0.85)
                        .padding(.horizontal, 8.0)
                        .padding(.vertical, 4.5)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(RoundedRectangle(cornerRadius: 8.0, style: .continuous).fill(palette.elevated))
                        .overlay(
                            RoundedRectangle(cornerRadius: 8.0, style: .continuous)
                                .strokeBorder(palette.hairline, lineWidth: 0.6)
                        )
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            // Vertical Architectural Divider
            Rectangle()
                .fill(palette.hairline)
                .frame(width: 0.8)
                .padding(.vertical, 4.0)

            // Right Studio Telemetry & Vault Progress Column
            VStack(alignment: .leading, spacing: 8.0) {
                HStack(spacing: 6.0) {
                    compactMetricTile(
                        label: isZH ? "解压" : "CRUSHES",
                        value: "\(entry.snapshot.totalCrushes)",
                        accent: palette.accentGoldText,
                        palette: palette
                    )
                    compactMetricTile(
                        label: isZH ? "连击" : "COMBO",
                        value: "\(entry.snapshot.bestCombo)×",
                        accent: palette.frostCyan,
                        palette: palette
                    )
                }

                vaultProgressCard(palette: palette, isZH: isZH, compact: true)
            }
            .frame(width: 124.0)
        }
    }

    // MARK: Large Layout (WidgetKit 2.0: Hero + 6-Family Mini-Pips + Telemetry + Featured Mix Bar)

    private func largeLayout(palette: NieNieWidgetPalette, isZH: Bool) -> some View {
        let specimen = entry.featuredSpecimen
        let familyTint = NieNieWidgetPalette.color(hex: specimen.family.accentHex)
        let notes = Array(specimen.asmrNotes(isChinese: isZH).prefix(3))

        return VStack(alignment: .leading, spacing: 7.0) {
            // Masthead Bar
            HStack(spacing: 8.0) {
                Text(isZH ? "捏捏万物 · 今日声学标本" : "NIENIE · DAILY SPECIMEN")
                    .font(.system(size: 10.5, weight: .semibold, design: .monospaced))
                    .tracking(0.9)
                    .foregroundStyle(palette.accentGoldText)
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)

                Spacer(minLength: 6.0)

                Text(specimen.isFree ? (isZH ? "免费" : "FREE") : (isZH ? "尊享" : "VAULT"))
                    .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                    .foregroundStyle(specimen.isFree ? palette.mintJade : palette.accentGoldText)
                    .padding(.horizontal, 7.0)
                    .padding(.vertical, 2.5)
                    .background(
                        Capsule().fill((specimen.isFree ? palette.mintJade : palette.accentGold).opacity(palette.isDark ? 0.18 : 0.12))
                    )
            }

            // Hero Daily Specimen Card
            VStack(alignment: .leading, spacing: 6.5) {
                HStack(alignment: .center, spacing: 10.0) {
                    NieNieWidgetSpecimenOrb(specimen: specimen, diameter: 46.0, palette: palette)

                    VStack(alignment: .leading, spacing: 3.0) {
                        HStack(spacing: 4.0) {
                            Image(systemName: specimen.family.systemImage)
                                .font(.system(size: 9.5, weight: .semibold))
                            Text(specimen.family.title(isChinese: isZH))
                                .font(.system(size: 10.5, weight: .semibold))
                                .lineLimit(1)
                        }
                        .foregroundStyle(familyTint)

                        Text(specimen.name(isChinese: isZH))
                            .font(.system(size: 18.5, weight: .semibold, design: .serif))
                            .foregroundStyle(palette.inkPrimary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.76)

                        HStack(spacing: 4.0) {
                            Image(systemName: specimen.primaryTool.systemImage)
                                .font(.system(size: 9.5, weight: .semibold))
                            Text(specimen.primaryTool.title(isChinese: isZH))
                                .font(.system(size: 10.5, weight: .medium))
                                .lineLimit(1)
                            Text("·")
                            Text(specimen.acousticProfile.dominantFrequencyBandLabel)
                                .font(.system(size: 10.0, weight: .medium, design: .monospaced))
                                .lineLimit(1)
                        }
                        .foregroundStyle(palette.inkMuted)
                    }
                }

                Text(specimen.subtitle(isChinese: isZH))
                    .font(.system(size: 11.5, weight: .regular))
                    .foregroundStyle(palette.inkSecondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)

                // 3 ASMR Notes Pills
                HStack(spacing: 5.0) {
                    ForEach(notes, id: \.self) { note in
                        Text(note)
                            .font(.system(size: 10.0, weight: .medium))
                            .foregroundStyle(palette.inkPrimary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.80)
                            .padding(.horizontal, 8.0)
                            .padding(.vertical, 3.5)
                            .background(Capsule().fill(palette.elevated))
                            .overlay(Capsule().strokeBorder(palette.goldHairline, lineWidth: 0.65))
                    }
                }
            }
            .padding(9.5)
            .background(RoundedRectangle(cornerRadius: 14.0, style: .continuous).fill(palette.card))
            .overlay(
                RoundedRectangle(cornerRadius: 14.0, style: .continuous)
                    .strokeBorder(palette.goldHairline, lineWidth: 0.85)
            )

            // 6-Family Tactile Collection Mini-Pips Bar
            sixFamilyMiniPipsBar(palette: palette, isZH: isZH)

            // 3-Column Studio Telemetry Strip
            HStack(spacing: 7.0) {
                largeStatTile(
                    label: isZH ? "累计解压" : "CRUSHES",
                    value: "\(entry.snapshot.totalCrushes)",
                    accent: palette.accentGoldText,
                    palette: palette
                )
                largeStatTile(
                    label: isZH ? "峰值连击" : "BEST COMBO",
                    value: "\(entry.snapshot.bestCombo)×",
                    accent: palette.frostCyan,
                    palette: palette
                )
                largeStatTile(
                    label: isZH ? "连续天数" : "STREAK",
                    value: isZH ? "\(entry.snapshot.streakDays)天" : "\(entry.snapshot.streakDays)d",
                    accent: palette.mintJade,
                    palette: palette
                )
            }

            // Vault Progress + Direct Play Action Bar
            HStack(spacing: 8.0) {
                vaultProgressCard(palette: palette, isZH: isZH, compact: true)

                if let playURL = entry.featuredSpecimenURL {
                    Link(destination: playURL) {
                        playButtonLabel(palette: palette, isZH: isZH)
                    }
                } else {
                    playButtonLabel(palette: palette, isZH: isZH)
                }
            }

            Spacer(minLength: 0.0)

            // Featured Daily ASMR Playlist Quick-Launch Bar
            featuredPlaylistLaunchBar(palette: palette, isZH: isZH)
        }
    }

    // MARK: Helper Subviews

    private func sixFamilyMiniPipsBar(palette: NieNieWidgetPalette, isZH: Bool) -> some View {
        HStack(spacing: 4.0) {
            ForEach(SpecimenFamily.allCases) { itemFamily in
                let dotColor = NieNieWidgetPalette.color(hex: itemFamily.accentHex)
                let familyCount = NieNieCatalog.specimens(in: itemFamily).count

                VStack(spacing: 2.0) {
                    HStack(spacing: 3.0) {
                        Circle()
                            .fill(dotColor)
                            .frame(width: 6.0, height: 6.0)
                        Text("\(familyCount)")
                            .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                            .monospacedDigit()
                            .foregroundStyle(palette.inkPrimary)
                            .lineLimit(1)
                    }

                    Text(itemFamily.shortTitle(isChinese: isZH))
                        .font(.system(size: 8.5, weight: .semibold))
                        .foregroundStyle(palette.inkSecondary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.68)
                }
                .padding(.vertical, 4.5)
                .padding(.horizontal, 2.0)
                .frame(maxWidth: .infinity)
                .background(
                    RoundedRectangle(cornerRadius: 8.5, style: .continuous)
                        .fill(palette.card)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 8.5, style: .continuous)
                        .strokeBorder(dotColor.opacity(palette.isDark ? 0.34 : 0.28), lineWidth: 0.7)
                )
            }
        }
    }

    private func featuredPlaylistLaunchBar(palette: NieNieWidgetPalette, isZH: Bool) -> some View {
        let featured = NieNieCatalog.dailyFeaturedPlaylist(on: entry.date)
        let playlistTint = NieNieWidgetPalette.color(hex: featured.accentHex)

        return Link(destination: featured.deepLinkURL) {
            HStack(spacing: 7.0) {
                Image(systemName: featured.symbolName)
                    .font(.system(size: 10.5, weight: .bold))
                    .foregroundStyle(playlistTint)
                    .frame(width: 22.0, height: 22.0)
                    .background(
                        Circle().fill(playlistTint.opacity(palette.isDark ? 0.20 : 0.14))
                    )

                Text(isZH ? "专场" : "MIX")
                    .font(.system(size: 9.0, weight: .bold, design: .monospaced))
                    .foregroundStyle(playlistTint)
                    .lineLimit(1)

                Text(featured.title(isChinese: isZH))
                    .font(.system(size: 11.5, weight: .semibold))
                    .foregroundStyle(palette.inkPrimary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.80)

                Spacer(minLength: 4.0)

                Text("\(featured.specimenIDs.count)")
                    .font(.system(size: 9.5, weight: .semibold, design: .monospaced))
                    .monospacedDigit()
                    .foregroundStyle(palette.inkMuted)
                    .lineLimit(1)

                Text("▶")
                    .font(.system(size: 9.5, weight: .bold))
                    .foregroundStyle(NieNieWidgetPalette.color(hex: 0x0E0D10))
                    .padding(.horizontal, 7.0)
                    .padding(.vertical, 3.0)
                    .background(Capsule().fill(playlistTint))
            }
            .padding(.horizontal, 9.0)
            .padding(.vertical, 5.5)
            .frame(maxWidth: .infinity)
            .background {
                Capsule()
                    .fill(palette.card)
                    .overlay {
                        LinearGradient(
                            colors: [
                                playlistTint.opacity(palette.isDark ? 0.14 : 0.09),
                                Color.clear
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                        .clipShape(Capsule())
                    }
            }
            .overlay {
                Capsule()
                    .strokeBorder(playlistTint.opacity(palette.isDark ? 0.56 : 0.45), lineWidth: 0.85)
            }
        }
    }

    private func compactMetricTile(
        label: String,
        value: String,
        accent: Color,
        palette: NieNieWidgetPalette
    ) -> some View {
        VStack(alignment: .leading, spacing: 2.0) {
            Text(label)
                .font(.system(size: 9.0, weight: .semibold, design: .monospaced))
                .foregroundStyle(palette.inkMuted)
                .lineLimit(1)
                .minimumScaleFactor(0.72)

            Text(value)
                .font(.system(size: 16.0, weight: .bold, design: .monospaced))
                .monospacedDigit()
                .foregroundStyle(accent)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
        }
        .padding(.horizontal, 7.0)
        .padding(.vertical, 6.0)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 10.0, style: .continuous).fill(palette.card))
        .overlay(
            RoundedRectangle(cornerRadius: 10.0, style: .continuous)
                .strokeBorder(palette.hairline, lineWidth: 0.7)
        )
    }

    private func largeStatTile(
        label: String,
        value: String,
        accent: Color,
        palette: NieNieWidgetPalette
    ) -> some View {
        VStack(alignment: .leading, spacing: 2.0) {
            Text(label)
                .font(.system(size: 9.0, weight: .semibold, design: .monospaced))
                .foregroundStyle(palette.inkMuted)
                .lineLimit(1)
                .minimumScaleFactor(0.78)

            Text(value)
                .font(.system(size: 15.0, weight: .bold, design: .monospaced))
                .monospacedDigit()
                .foregroundStyle(accent)
                .lineLimit(1)
                .minimumScaleFactor(0.80)
        }
        .padding(.horizontal, 9.0)
        .padding(.vertical, 5.5)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 11.0, style: .continuous).fill(palette.card))
        .overlay(
            RoundedRectangle(cornerRadius: 11.0, style: .continuous)
                .strokeBorder(palette.hairline, lineWidth: 0.75)
        )
    }

    @ViewBuilder
    private func vaultProgressCard(
        palette: NieNieWidgetPalette,
        isZH: Bool,
        compact: Bool
    ) -> some View {
        let cardContent = VStack(alignment: .leading, spacing: 5.0) {
            HStack(spacing: 4.0) {
                Text(isZH ? "标本库" : "VAULT")
                    .font(.system(size: 9.5, weight: .semibold, design: .monospaced))
                    .foregroundStyle(palette.inkMuted)
                    .lineLimit(1)

                Spacer(minLength: 2.0)

                Text("\(entry.snapshot.unlockedSpecimensCount) / \(entry.snapshot.totalSpecimensCount)")
                    .font(.system(size: 10.5, weight: .bold, design: .monospaced))
                    .monospacedDigit()
                    .foregroundStyle(palette.inkPrimary)
                    .lineLimit(1)
            }

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(palette.track)
                    Capsule()
                        .fill(palette.accentGold)
                        .frame(width: max(6.0, geo.size.width * entry.vaultProgressFraction))
                }
            }
            .frame(height: 5.0)

            if compact == false {
                HStack(spacing: 4.0) {
                    Text(isZH ? "打开全部 34 件标本" : "Browse 34 Specimens")
                        .font(.system(size: 10.5, weight: .medium))
                        .foregroundStyle(palette.accentGoldText)
                        .lineLimit(1)
                    Image(systemName: "chevron.right")
                        .font(.system(size: 9.0, weight: .semibold))
                        .foregroundStyle(palette.accentGoldText)
                }
            }
        }
        .padding(.horizontal, compact ? 8.0 : 10.0)
        .padding(.vertical, compact ? 6.5 : 8.0)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 11.0, style: .continuous).fill(palette.card))
        .overlay(
            RoundedRectangle(cornerRadius: 11.0, style: .continuous)
                .strokeBorder(palette.goldHairline, lineWidth: 0.75)
        )

        if let vaultURL = entry.vaultURL {
            Link(destination: vaultURL) {
                cardContent
            }
        } else {
            cardContent
        }
    }

    private func playButtonLabel(palette: NieNieWidgetPalette, isZH: Bool) -> some View {
        HStack(spacing: 5.0) {
            Image(systemName: "play.fill")
                .font(.system(size: 11.5, weight: .bold))
            Text(isZH ? "开始捏" : "Crush")
                .font(.system(size: 11.5, weight: .semibold))
                .lineLimit(1)
                .minimumScaleFactor(0.85)
        }
        .foregroundStyle(palette.accentGoldInk)
        .padding(.horizontal, 13.0)
        .padding(.vertical, 10.0)
        .background(RoundedRectangle(cornerRadius: 11.0, style: .continuous).fill(palette.accentGold))
    }
}

public struct NieNieDailySpecimenWidget: Widget {
    public let kind: String = "NieNieDailySpecimenWidget"

    public init() {}

    public var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: NieNieWidgetProvider()) { entry in
            NieNieDailySpecimenWidgetView(entry: entry)
        }
        .configurationDisplayName(NieNieWidgetStrings.t("捏捏万物 · 今日标本", "NieNie · Daily Specimen"))
        .description(
            NieNieWidgetStrings.t(
                "每日推荐 3D 声学解压标本、累计解压统计与 34 件标本库进度。",
                "Daily featured 3D ASMR specimen, crush stats, and 34-specimen Vault progress."
            )
        )
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}

// MARK: - Lock Screen Accessory Widget (.accessoryCircular, .accessoryRectangular, .accessoryInline)

private struct NieNieLockScreenWidgetView: View {
    @Environment(\.widgetFamily) private var family

    let entry: NieNieWidgetEntry

    var body: some View {
        let isZH = NieNieWidgetStrings.isChinese

        Group {
            switch family {
            case .accessoryCircular:
                circularAccessory(isZH: isZH)
            case .accessoryRectangular:
                rectangularAccessory(isZH: isZH)
            case .accessoryInline:
                inlineAccessory(isZH: isZH)
            default:
                circularAccessory(isZH: isZH)
            }
        }
        .widgetURL(entry.featuredSpecimenURL)
        .containerBackground(for: .widget) {
            Color.clear
        }
    }

    private func circularAccessory(isZH: Bool) -> some View {
        let primaryCount = entry.snapshot.streakDays > 0
            ? entry.snapshot.streakDays
            : entry.snapshot.totalCrushes
        let unitLabel = entry.snapshot.streakDays > 0
            ? (isZH ? "天" : "DAY")
            : (isZH ? "捏" : "ASMR")

        return Gauge(value: entry.vaultProgressFraction, in: 0.0...1.0) {
            Image(systemName: entry.featuredSpecimen.family.systemImage)
        } currentValueLabel: {
            VStack(spacing: 0.0) {
                Text("\(primaryCount)")
                    .font(.system(size: 16.0, weight: .bold, design: .monospaced))
                    .monospacedDigit()
                    .minimumScaleFactor(0.70)
                Text(unitLabel)
                    .font(.system(size: 8.5, weight: .semibold, design: .monospaced))
                    .opacity(0.80)
            }
        }
        .gaugeStyle(.accessoryCircularCapacity)
    }

    private func rectangularAccessory(isZH: Bool) -> some View {
        let specimen = entry.featuredSpecimen
        let statsText: String
        if isZH {
            statsText = "\(entry.snapshot.totalCrushes)次 · \(entry.snapshot.unlockedSpecimensCount)/\(entry.snapshot.totalSpecimensCount)"
        } else {
            statsText = "\(entry.snapshot.totalCrushes) crushes · \(entry.snapshot.unlockedSpecimensCount)/\(entry.snapshot.totalSpecimensCount)"
        }

        return VStack(alignment: .leading, spacing: 2.0) {
            HStack(spacing: 4.0) {
                Image(systemName: specimen.family.systemImage)
                    .font(.system(size: 10.5, weight: .semibold))
                Text(isZH ? "捏捏万物" : "NIENIE")
                    .font(.system(size: 10.5, weight: .bold, design: .monospaced))
                    .lineLimit(1)
                Spacer(minLength: 2.0)
                HStack(spacing: 2.0) {
                    Image(systemName: "flame.fill")
                        .font(.system(size: 9.5))
                    Text("\(entry.snapshot.streakDays)d")
                        .font(.system(size: 10.0, weight: .semibold, design: .monospaced))
                        .monospacedDigit()
                }
            }
            .opacity(0.85)

            Text("\(specimen.shortName(isChinese: isZH)) · \(specimen.primaryTool.shortTitle(isChinese: isZH))")
                .font(.system(size: 13.5, weight: .semibold, design: .serif))
                .lineLimit(1)
                .minimumScaleFactor(0.80)

            Text(statsText)
                .font(.system(size: 11.0, weight: .medium, design: .monospaced))
                .monospacedDigit()
                .lineLimit(1)
                .opacity(0.82)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func inlineAccessory(isZH: Bool) -> some View {
        let specimen = entry.featuredSpecimen
        let countLabel = isZH
            ? "\(specimen.shortName(isChinese: true)) · \(entry.snapshot.totalCrushes)次"
            : "\(specimen.shortName(isChinese: false)) · \(entry.snapshot.totalCrushes)"

        return Label {
            Text(countLabel)
                .monospacedDigit()
        } icon: {
            Image(systemName: specimen.family.systemImage)
        }
    }
}

public struct NieNieLockScreenWidget: Widget {
    public let kind: String = "NieNieLockScreenWidget"

    public init() {}

    public var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: NieNieWidgetProvider()) { entry in
            NieNieLockScreenWidgetView(entry: entry)
        }
        .configurationDisplayName(NieNieWidgetStrings.t("捏捏万物 · 锁屏计数", "NieNie · Lock Screen"))
        .description(
            NieNieWidgetStrings.t(
                "在锁屏快速查看每日推荐标本与解压连击统计。",
                "Glance at your daily ASMR specimen and crush counter right on the Lock Screen."
            )
        )
        .supportedFamilies([.accessoryCircular, .accessoryRectangular, .accessoryInline])
    }
}

// MARK: - WidgetBundle Entry Point

@main
public struct NieNieWidgetBundle: WidgetBundle {
    public init() {}

    public var body: some Widget {
        NieNieDailySpecimenWidget()
        NieNieLockScreenWidget()
    }
}
