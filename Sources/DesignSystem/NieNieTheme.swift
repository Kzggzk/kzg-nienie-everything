import Foundation
import SwiftUI

// MARK: - Safe Hex Color Initializer

public extension Color {
    /// Creates a SwiftUI `Color` from a 24-bit RGB hex value (`0xRRGGBB`) with finite-guarded alpha.
    init(nienieHex hex: UInt32, alpha: Double = 1.0) {
        let clampedAlpha: Double = alpha.isFinite ? min(max(alpha, 0.0), 1.0) : 1.0
        let red = Double((hex >> 16) & 0xFF) / 255.0
        let green = Double((hex >> 8) & 0xFF) / 255.0
        let blue = Double(hex & 0xFF) / 255.0
        self.init(.sRGB, red: red, green: green, blue: blue, opacity: clampedAlpha)
    }
}

// MARK: - NieNieThemeMode SwiftUI Extensions

/// SwiftUI presentation helpers extending the shared `NieNieThemeMode` enum (`Shared/Models/NieNieModels.swift`).
public extension NieNieThemeMode {
    var preferredColorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }

    var symbolName: String {
        switch self {
        case .system: return "circle.lefthalf.filled"
        case .light: return "sun.max"
        case .dark: return "moon.stars"
        }
    }

    func title(for language: NieNieLanguage) -> String {
        switch self {
        case .system: return NieNieL10n.t("跟随系统", "System", language)
        case .light: return NieNieL10n.t("卡拉拉浅色", "Carrara Light", language)
        case .dark: return NieNieL10n.t("黑曜暗夜", "Studio Obsidian", language)
        }
    }

    func shortTitle(for language: NieNieLanguage) -> String {
        switch self {
        case .system: return NieNieL10n.t("自动", "Auto", language)
        case .light: return NieNieL10n.t("浅色", "Light", language)
        case .dark: return NieNieL10n.t("暗夜", "Dark", language)
        }
    }
}

// MARK: - NieNiePalette (Exact DESIGN.md Dual-Theme Tokens)

/// Immutable Obsidian & Frosted Crystal ASMR Studio color palette with WCAG AA verified Light and Dark presets.
public struct NieNiePalette: Sendable, Equatable {
    public let isDark: Bool

    // Surfaces
    public let canvas: Color
    public let card: Color
    public let surfaceElevated: Color
    public let surfaceSubtle: Color
    public let hudGlassFill: Color
    public let meterWellSurface: Color

    // Inks
    public let inkPrimary: Color
    public let inkSecondary: Color
    public let inkMuted: Color
    public let meterInk: Color
    public let meterMuted: Color

    // Calibrated Studio Accents
    public let accentGold: Color
    public let accentGoldText: Color
    public let accentGoldInk: Color
    public let frostCyan: Color
    public let frostCyanText: Color
    public let rubyCoral: Color
    public let mintJade: Color
    public let mintJadeText: Color

    // Strokes & Grounded Elevation
    public let hairline: Color
    public let hairlineStrong: Color
    public let goldHairline: Color
    public let softShadow: Color

    public init(
        isDark: Bool,
        canvas: Color,
        card: Color,
        surfaceElevated: Color,
        surfaceSubtle: Color,
        hudGlassFill: Color,
        meterWellSurface: Color,
        inkPrimary: Color,
        inkSecondary: Color,
        inkMuted: Color,
        meterInk: Color,
        meterMuted: Color,
        accentGold: Color,
        accentGoldText: Color,
        accentGoldInk: Color,
        frostCyan: Color,
        frostCyanText: Color,
        rubyCoral: Color,
        mintJade: Color,
        mintJadeText: Color,
        hairline: Color,
        hairlineStrong: Color,
        goldHairline: Color,
        softShadow: Color
    ) {
        self.isDark = isDark
        self.canvas = canvas
        self.card = card
        self.surfaceElevated = surfaceElevated
        self.surfaceSubtle = surfaceSubtle
        self.hudGlassFill = hudGlassFill
        self.meterWellSurface = meterWellSurface
        self.inkPrimary = inkPrimary
        self.inkSecondary = inkSecondary
        self.inkMuted = inkMuted
        self.meterInk = meterInk
        self.meterMuted = meterMuted
        self.accentGold = accentGold
        self.accentGoldText = accentGoldText
        self.accentGoldInk = accentGoldInk
        self.frostCyan = frostCyan
        self.frostCyanText = frostCyanText
        self.rubyCoral = rubyCoral
        self.mintJade = mintJade
        self.mintJadeText = mintJadeText
        self.hairline = hairline
        self.hairlineStrong = hairlineStrong
        self.goldHairline = goldHairline
        self.softShadow = softShadow
    }

    /// Studio Obsidian Dark Mode (`#0E0D10` canvas, `#18161C` card, `#232029` elevated, `#F4F1EA` ink, `#D8A85C` champagne gold, `#78C7D4` frost cyan, `#D96857` ruby coral, `#68B88E` mint jade).
    public static let studioObsidian = NieNiePalette(
        isDark: true,
        canvas: Color(nienieHex: 0x0E0D10),
        card: Color(nienieHex: 0x18161C),
        surfaceElevated: Color(nienieHex: 0x232029),
        surfaceSubtle: Color(nienieHex: 0x2E2A36),
        hudGlassFill: Color(nienieHex: 0x18161C, alpha: 0.78),
        meterWellSurface: Color(nienieHex: 0x121015, alpha: 0.90),
        inkPrimary: Color(nienieHex: 0xF4F1EA),
        inkSecondary: Color(nienieHex: 0xC6C0B8),
        inkMuted: Color(nienieHex: 0x9F9890),
        meterInk: Color(nienieHex: 0xF4F1EA),
        meterMuted: Color(nienieHex: 0xA8A098),
        accentGold: Color(nienieHex: 0xD8A85C),
        accentGoldText: Color(nienieHex: 0xE6BC76),
        accentGoldInk: Color(nienieHex: 0x0E0D10),
        frostCyan: Color(nienieHex: 0x78C7D4),
        frostCyanText: Color(nienieHex: 0x8ED5E0),
        rubyCoral: Color(nienieHex: 0xD96857),
        mintJade: Color(nienieHex: 0x68B88E),
        mintJadeText: Color(nienieHex: 0x7ECAA2),
        hairline: Color(nienieHex: 0xF4F1EA, alpha: 0.10),
        hairlineStrong: Color(nienieHex: 0xF4F1EA, alpha: 0.18),
        goldHairline: Color(nienieHex: 0xD8A85C, alpha: 0.36),
        softShadow: Color(nienieHex: 0x070609, alpha: 0.38)
    )

    /// Carrara Atelier Light Mode (`#F6F3ED` canvas, `#FFFDF9` card, `#ECE6DC` elevated, `#191614` ink, `#9F6E24` burnished gold, `#2A7B8C` glacial teal, `#B54B3A` kiln coral, `#3D7A5A` atelier jade).
    public static let carraraAtelier = NieNiePalette(
        isDark: false,
        canvas: Color(nienieHex: 0xF6F3ED),
        card: Color(nienieHex: 0xFFFDF9),
        surfaceElevated: Color(nienieHex: 0xECE6DC),
        surfaceSubtle: Color(nienieHex: 0xE2DAD0),
        hudGlassFill: Color(nienieHex: 0xF6F3ED, alpha: 0.82),
        meterWellSurface: Color(nienieHex: 0x191614, alpha: 0.90),
        inkPrimary: Color(nienieHex: 0x191614),
        inkSecondary: Color(nienieHex: 0x4E4742),
        inkMuted: Color(nienieHex: 0x615953),
        meterInk: Color(nienieHex: 0xF4F1EA),
        meterMuted: Color(nienieHex: 0xADA59C),
        accentGold: Color(nienieHex: 0x9F6E24),
        accentGoldText: Color(nienieHex: 0x7A5216),
        accentGoldInk: Color(nienieHex: 0xFFFDF9),
        frostCyan: Color(nienieHex: 0x2A7B8C),
        frostCyanText: Color(nienieHex: 0x1F606E),
        rubyCoral: Color(nienieHex: 0xB54B3A),
        mintJade: Color(nienieHex: 0x3D7A5A),
        mintJadeText: Color(nienieHex: 0x2D6046),
        hairline: Color(nienieHex: 0x191614, alpha: 0.10),
        hairlineStrong: Color(nienieHex: 0x191614, alpha: 0.18),
        goldHairline: Color(nienieHex: 0x9F6E24, alpha: 0.34),
        softShadow: Color(nienieHex: 0x191614, alpha: 0.10)
    )

    /// Resolves the active `NieNiePalette` for a SwiftUI `ColorScheme`.
    public static func forColorScheme(_ scheme: ColorScheme) -> NieNiePalette {
        scheme == .dark ? .studioObsidian : .carraraAtelier
    }

    /// Resolves the active `NieNiePalette` given user preference and system `ColorScheme`.
    public static func resolved(mode: NieNieThemeMode, systemScheme: ColorScheme) -> NieNiePalette {
        switch mode {
        case .light: return .carraraAtelier
        case .dark: return .studioObsidian
        case .system: return forColorScheme(systemScheme)
        }
    }
}

// MARK: - SwiftUI Environment Key & View Extensions

private struct NieNiePaletteEnvironmentKey: EnvironmentKey {
    static let defaultValue: NieNiePalette = .studioObsidian
}

public extension EnvironmentValues {
    var nieniePalette: NieNiePalette {
        get { self[NieNiePaletteEnvironmentKey.self] }
        set { self[NieNiePaletteEnvironmentKey.self] = newValue }
    }
}

public extension View {
    /// Injects the resolved `NieNiePalette` and preferred `ColorScheme` for the active theme mode.
    func nienieTheme(mode: NieNieThemeMode, systemScheme: ColorScheme) -> some View {
        let resolvedPalette = NieNiePalette.resolved(mode: mode, systemScheme: systemScheme)
        return self
            .environment(\.nieniePalette, resolvedPalette)
            .preferredColorScheme(mode.preferredColorScheme)
    }

    /// Directly injects a concrete `NieNiePalette` (ideal for previews and offscreen Monograph rendering).
    func nieniePalette(_ palette: NieNiePalette) -> some View {
        environment(\.nieniePalette, palette)
    }
}

// MARK: - NieNieTypography

/// Three-voice Obsidian & Frosted Crystal typography: New York Serif (editorial), SF Pro (quiet HUD), SF Mono (tabular telemetry).
public enum NieNieTypography: Sendable {
    // New York Serif — Editorial Titles & Specimen Craft Headers
    public static let heroSerif = Font.system(size: 28, weight: .semibold, design: .serif)
    public static let specimenTitle = Font.system(size: 21, weight: .semibold, design: .serif)
    public static let sectionSerif = Font.system(size: 18, weight: .medium, design: .serif)

    // SF Pro — Floating Tactile HUD & Controls
    public static let hudPill = Font.system(size: 13, weight: .semibold, design: .default)
    public static let body = Font.system(size: 15, weight: .regular, design: .default)
    public static let bodyMedium = Font.system(size: 15, weight: .medium, design: .default)
    public static let caption = Font.system(size: 12, weight: .medium, design: .default)
    public static let microLabel = Font.system(size: 11, weight: .semibold, design: .default)
    public static let buttonLabel = Font.system(size: 15, weight: .semibold, design: .default)

    // SF Mono — Precision Binaural Meters, Stress %, Combo & Prices
    public static let meterHero = Font.system(size: 24, weight: .semibold, design: .monospaced)
    public static let meterPrimary = Font.system(size: 16, weight: .semibold, design: .monospaced)
    public static let meterSecondary = Font.system(size: 13, weight: .medium, design: .monospaced)
    public static let meterUnit = Font.system(size: 11, weight: .medium, design: .monospaced)
}

// MARK: - NieNieSpring

/// Calibrated tactile Apple spring choreography for NieNie Everything.
public enum NieNieSpring: Sendable {
    public static var tactileSnap: Animation { .spring(response: 0.24, dampingFraction: 0.80) }
    public static var drawer: Animation { .spring(response: 0.38, dampingFraction: 0.86) }
    public static var shatterSlowMo: Animation { .spring(response: 0.62, dampingFraction: 0.88) }
    public static var quickFade: Animation { .easeOut(duration: 0.20) }
}

// MARK: - NieNieGlassCard

/// Floating frosted studio HUD surface designed to sit cleanly atop the full-bleed 3D ASMR stage.
public struct NieNieGlassCard<Content: View>: View {
    @Environment(\.nieniePalette) private var palette

    private let cornerRadius: CGFloat
    private let padding: CGFloat
    private let highlighted: Bool
    private let content: Content

    public init(
        cornerRadius: CGFloat = 18,
        padding: CGFloat = 14,
        highlighted: Bool = false,
        @ViewBuilder content: () -> Content
    ) {
        self.cornerRadius = cornerRadius
        self.padding = padding
        self.highlighted = highlighted
        self.content = content()
    }

    public var body: some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        content
            .padding(padding)
            .background {
                ZStack {
                    shape.fill(.ultraThinMaterial)
                    shape.fill(palette.hudGlassFill)
                }
            }
            .overlay {
                shape.strokeBorder(
                    highlighted ? palette.goldHairline : palette.hairline,
                    lineWidth: highlighted ? 1.0 : 0.75
                )
            }
            .shadow(color: palette.softShadow, radius: 14, x: 0, y: 6)
    }
}

/// Modifier form of `NieNieGlassCard` for applying frosted studio glass directly to any SwiftUI view.
public struct NieNieGlassCardModifier: ViewModifier {
    @Environment(\.nieniePalette) private var palette
    public let cornerRadius: CGFloat
    public let highlighted: Bool

    public init(cornerRadius: CGFloat = 18, highlighted: Bool = false) {
        self.cornerRadius = cornerRadius
        self.highlighted = highlighted
    }

    public func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        content
            .background {
                ZStack {
                    shape.fill(.ultraThinMaterial)
                    shape.fill(palette.hudGlassFill)
                }
            }
            .overlay {
                shape.strokeBorder(
                    highlighted ? palette.goldHairline : palette.hairline,
                    lineWidth: highlighted ? 1.0 : 0.75
                )
            }
            .shadow(color: palette.softShadow, radius: 12, x: 0, y: 5)
    }
}

public extension View {
    /// Applies NieNie's frosted obsidian/carrara HUD glass card chrome.
    func nienieGlassCard(cornerRadius: CGFloat = 18, highlighted: Bool = false) -> some View {
        modifier(NieNieGlassCardModifier(cornerRadius: cornerRadius, highlighted: highlighted))
    }
}

// MARK: - NieNieGoldPill

/// Tactile champagne-gold or frosted-glass pill CTA meeting the >= 44pt accessibility touch target floor.
public struct NieNieGoldPill: View {
    public enum Variant: Sendable {
        case primary
        case secondary
        case subtle
    }

    @Environment(\.nieniePalette) private var palette

    private let title: String
    private let systemImage: String?
    private let variant: Variant
    private let isDisabled: Bool
    private let fullWidth: Bool
    private let action: () -> Void

    public init(
        _ title: String,
        systemImage: String? = nil,
        variant: Variant = .primary,
        isDisabled: Bool = false,
        fullWidth: Bool = false,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.systemImage = systemImage
        self.variant = variant
        self.isDisabled = isDisabled
        self.fullWidth = fullWidth
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            HStack(spacing: 7) {
                if let systemImage {
                    Image(systemName: systemImage)
                        .font(.system(size: 14, weight: .semibold))
                }
                Text(title)
                    .font(NieNieTypography.buttonLabel)
                    .lineLimit(1)
                    .minimumScaleFactor(0.84)
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 11)
            .frame(maxWidth: fullWidth ? .infinity : nil, minHeight: 44)
            .foregroundStyle(foregroundColor)
            .background(backgroundView)
            .overlay(borderOverlay)
            .clipShape(Capsule())
        }
        .buttonStyle(NieNieGoldPillButtonStyle())
        .disabled(isDisabled)
        .opacity(isDisabled ? 0.48 : 1.0)
    }

    private var foregroundColor: Color {
        switch variant {
        case .primary: return palette.accentGoldInk
        case .secondary: return palette.inkPrimary
        case .subtle: return palette.accentGoldText
        }
    }

    @ViewBuilder
    private var backgroundView: some View {
        switch variant {
        case .primary:
            Capsule().fill(palette.accentGold)
        case .secondary:
            ZStack {
                Capsule().fill(.ultraThinMaterial)
                Capsule().fill(palette.hudGlassFill)
            }
        case .subtle:
            Capsule().fill(palette.surfaceElevated)
        }
    }

    @ViewBuilder
    private var borderOverlay: some View {
        switch variant {
        case .primary:
            Capsule().strokeBorder(palette.accentGoldInk.opacity(0.14), lineWidth: 0.75)
        case .secondary:
            Capsule().strokeBorder(palette.goldHairline, lineWidth: 0.9)
        case .subtle:
            Capsule().strokeBorder(palette.hairline, lineWidth: 0.75)
        }
    }
}

/// Crisp physical press-compression button style shared across NieNie tactile pills and triggers.
public struct NieNieGoldPillButtonStyle: ButtonStyle {
    public init() {}

    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
            .opacity(configuration.isPressed ? 0.90 : 1.0)
            .animation(NieNieSpring.tactileSnap, value: configuration.isPressed)
    }
}

// MARK: - NieNieHairlineDivider

/// Crisp `0.75pt` architectural studio divider.
public struct NieNieHairlineDivider: View {
    @Environment(\.nieniePalette) private var palette
    public let accent: Bool

    public init(accent: Bool = false) {
        self.accent = accent
    }

    public var body: some View {
        Rectangle()
            .fill(accent ? palette.goldHairline : palette.hairline)
            .frame(height: 0.75)
    }
}

// MARK: - NieNieCategoryBadge

/// Compact calibrated badge pill for specimen families, Free/Pro/Trial tags, and acoustic metadata.
public struct NieNieCategoryBadge: View {
    @Environment(\.nieniePalette) private var palette

    private let title: String
    private let systemImage: String?
    private let tint: Color?
    private let isProminent: Bool

    public init(
        _ title: String,
        systemImage: String? = nil,
        tint: Color? = nil,
        isProminent: Bool = false
    ) {
        self.title = title
        self.systemImage = systemImage
        self.tint = tint
        self.isProminent = isProminent
    }

    public init(
        title: String,
        systemImage: String? = nil,
        tintHex: UInt32,
        isProminent: Bool = false
    ) {
        self.title = title
        self.systemImage = systemImage
        self.tint = Color(nienieHex: tintHex)
        self.isProminent = isProminent
    }

    public var body: some View {
        let resolvedTint = tint ?? palette.accentGoldText
        HStack(spacing: 4) {
            if let systemImage {
                Image(systemName: systemImage)
                    .font(.system(size: 11, weight: .semibold))
            }
            Text(title)
                .font(NieNieTypography.caption)
                .lineLimit(1)
                .minimumScaleFactor(0.85)
        }
        .padding(.horizontal, 9)
        .padding(.vertical, 4)
        .foregroundStyle(isProminent ? palette.accentGoldInk : resolvedTint)
        .background {
            Capsule()
                .fill(isProminent ? resolvedTint : resolvedTint.opacity(palette.isDark ? 0.16 : 0.12))
        }
        .overlay {
            Capsule()
                .strokeBorder(resolvedTint.opacity(isProminent ? 0.20 : 0.36), lineWidth: 0.75)
        }
    }
}

// MARK: - Supporting Telemetry & Card Utilities

/// Precision tabular-numeral readout modifier for real-time stress %, dB, Hz, pan offset, and prices.
public struct NieNieMeterReadoutStyle: ViewModifier {
    public enum Size: Sendable {
        case hero
        case primary
        case secondary
        case unit
    }

    private let size: Size
    private let color: Color?

    public init(size: Size = .primary, color: Color? = nil) {
        self.size = size
        self.color = color
    }

    public func body(content: Content) -> some View {
        content
            .font(fontForSize)
            .monospacedDigit()
            .lineLimit(1)
            .minimumScaleFactor(0.80)
            .foregroundStyle(color ?? Color.primary)
    }

    private var fontForSize: Font {
        switch size {
        case .hero: return NieNieTypography.meterHero
        case .primary: return NieNieTypography.meterPrimary
        case .secondary: return NieNieTypography.meterSecondary
        case .unit: return NieNieTypography.meterUnit
        }
    }
}

public extension View {
    func nienieMeterReadout(size: NieNieMeterReadoutStyle.Size = .primary, color: Color? = nil) -> some View {
        modifier(NieNieMeterReadoutStyle(size: size, color: color))
    }
}

/// Grounded studio card container for Vault items, Acoustics controls, Achievements, and Settings rows.
public struct NieNieStudioCard<Content: View>: View {
    @Environment(\.nieniePalette) private var palette
    private let cornerRadius: CGFloat
    private let padding: CGFloat
    private let borderColor: Color?
    private let content: Content

    public init(
        cornerRadius: CGFloat = 16,
        padding: CGFloat = 14,
        borderColor: Color? = nil,
        @ViewBuilder content: () -> Content
    ) {
        self.cornerRadius = cornerRadius
        self.padding = padding
        self.borderColor = borderColor
        self.content = content()
    }

    public var body: some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        content
            .padding(padding)
            .background(shape.fill(palette.card))
            .overlay(
                shape.strokeBorder(borderColor ?? palette.hairline, lineWidth: 0.85)
            )
            .shadow(color: palette.softShadow, radius: 10, x: 0, y: 4)
    }
}
