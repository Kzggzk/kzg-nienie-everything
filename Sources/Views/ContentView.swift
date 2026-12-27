import SwiftUI

// MARK: - NieNie Everything Flagship 3D ASMR Studio Stage

public struct ContentView: View {
    @ObservedObject private var viewModel: NieNieViewModel
    @Environment(\.nieniePalette) private var palette
    @Environment(\.nienieLanguage) private var language
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    @State private var resetCameraAction: (@MainActor () -> Void)?

    public init(viewModel: NieNieViewModel) {
        self.viewModel = viewModel
    }

    private var isRegularWidth: Bool {
        horizontalSizeClass == .regular
    }

    public var body: some View {
        ZStack {
            // 1. Calibrated Studio Obsidian / Carrara Warm Stone Canvas
            palette.canvas
                .ignoresSafeArea()

            // 2. Full-Bleed 88% Real-Time 3D SceneKit ASMR Stage
            NieNieSceneView(
                snapshot: viewModel.makeSceneSnapshot(isDarkTheme: palette.isDark),
                isPaused: viewModel.isScenePaused,
                onResetCameraReady: { action in
                    Task { @MainActor in
                        resetCameraAction = action
                    }
                },
                onGestureEvent: { gesture in
                    viewModel.handleCanvasGesture(gesture)
                }
            )
            .ignoresSafeArea()

            // 3. Subtle Atmospheric Contrast Scrims (Zero Hit-Testing)
            NieNieAtmosphericScrims(palette: palette)

            // 4. Restrained Floating Studio HUD (Strictly Inside Safe Area)
            VStack(spacing: 10) {
                NieNieTopStudioBar(viewModel: viewModel)

                HStack(alignment: .top, spacing: 16) {
                    // Main Stage Column (Open Hero Center + Bottom Tactile Console)
                    VStack(spacing: 10) {
                        if isRegularWidth == false, let activePlaylist = viewModel.activePlaylist {
                            NieNieActivePlaylistPill(
                                playlist: activePlaylist,
                                viewModel: viewModel,
                                compactForSidebar: false
                            )
                            .transition(.opacity.combined(with: .move(edge: .top)))
                        }

                        if viewModel.isInTrialPreview {
                            NieNieTrialPreviewBanner(viewModel: viewModel)
                                .transition(.opacity.combined(with: .move(edge: .top)))
                        }

                        if let toast = viewModel.toastBanner {
                            NieNieToastPill(message: toast) {
                                viewModel.dismissToast()
                            }
                            .transition(.opacity.combined(with: .move(edge: .top)))
                        }

                        Spacer(minLength: 0)

                        NieNieLiveTelemetryCapsule(
                            viewModel: viewModel,
                            compactSpectrogram: isRegularWidth == false
                        )

                        NieNieBottomTactileDock(
                            viewModel: viewModel,
                            onResetCamera: {
                                resetCameraAction?()
                            }
                        )
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)

                    // iPad Pro 13" M4 Floating 288pt Studio Soundboard Sidebar (Top-Trailing Content-Hugging)
                    if isRegularWidth {
                        VStack(alignment: .trailing, spacing: 0) {
                            NieNieIPadSoundboardSidebar(viewModel: viewModel)
                            Spacer(minLength: 0)
                        }
                        .frame(width: 288)
                        .transition(.opacity.combined(with: .move(edge: .trailing)))
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .padding(.horizontal, isRegularWidth ? 20 : 14)
            .padding(.top, 8)
            .padding(.bottom, isRegularWidth ? 16 : 10)
        }
        .background {
            NieNieKeyboardShortcutBridge(viewModel: viewModel)
                .accessibilityHidden(true)
        }
        .animation(NieNieSpring.tactileSnap, value: viewModel.activePlaylist)
        .animation(NieNieSpring.quickFade, value: viewModel.isInTrialPreview)
        .animation(NieNieSpring.quickFade, value: viewModel.toastBanner != nil)
        .animation(NieNieSpring.tactileSnap, value: viewModel.session.isDestroyed)
        .sheet(
            item: $viewModel.activeSheet,
            onDismiss: {
                viewModel.handleSheetDidDismiss()
            }
        ) { sheet in
            NieNieSheetRouterView(sheet: sheet, viewModel: viewModel)
                .nieniePalette(palette)
                .nienieLanguage(viewModel.language)
                .preferredColorScheme(viewModel.themeMode.preferredColorScheme)
        }
        .onAppear {
            viewModel.setSheetHostMounted(true)
        }
        .onDisappear {
            viewModel.setSheetHostMounted(false)
        }
    }
}

// MARK: - Subtle Top & Bottom Atmospheric Contrast Scrims

private struct NieNieAtmosphericScrims: View {
    let palette: NieNiePalette

    var body: some View {
        ZStack {
            VStack(spacing: 0) {
                LinearGradient(
                    colors: [
                        palette.canvas.opacity(palette.isDark ? 0.78 : 0.72),
                        palette.canvas.opacity(palette.isDark ? 0.34 : 0.28),
                        Color.clear
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .frame(height: 112)
                Spacer(minLength: 0)
            }
            .ignoresSafeArea(edges: .top)

            VStack(spacing: 0) {
                Spacer(minLength: 0)
                LinearGradient(
                    colors: [
                        Color.clear,
                        palette.canvas.opacity(palette.isDark ? 0.36 : 0.24),
                        palette.canvas.opacity(palette.isDark ? 0.72 : 0.56)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .frame(height: 136)
            }
            .ignoresSafeArea(edges: .bottom)
        }
        .allowsHitTesting(false)
    }
}

// MARK: - Top Compact Glass Bar

private struct NieNieTopStudioBar: View {
    @ObservedObject var viewModel: NieNieViewModel
    @Environment(\.nieniePalette) private var palette
    @Environment(\.nienieLanguage) private var language

    private var isZH: Bool { language.isChinese }
    private var specimen: ASMRSpecimen { viewModel.selectedSpecimen }

    var body: some View {
        HStack(spacing: 8) {
            // Left: Specimen Vault Pill
            Button {
                viewModel.presentSheet(.specimenVault)
            } label: {
                HStack(spacing: 6) {
                    NieNieSpecimenOrb(
                        primaryHex: specimen.primaryHex,
                        innerHex: specimen.innerHex,
                        size: 19
                    )

                    Text(specimen.shortName(isChinese: isZH))
                        .font(NieNieTypography.hudPill)
                        .foregroundStyle(palette.inkPrimary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.85)
                        .layoutPriority(1)

                    specimenStatusChip
                        .fixedSize()

                    HStack(spacing: 2) {
                        Text("\(NieNieCatalog.specimens.count)")
                            .nienieMeterReadout(size: .unit, color: palette.inkMuted)
                        Image(systemName: "chevron.down")
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundStyle(palette.inkMuted)
                    }
                    .fixedSize()
                }
                .padding(.horizontal, 11)
                .frame(minHeight: 44)
                .background {
                    ZStack {
                        Capsule().fill(.ultraThinMaterial)
                        Capsule().fill(palette.hudGlassFill)
                    }
                }
                .overlay {
                    Capsule().strokeBorder(palette.goldHairline, lineWidth: 0.9)
                }
                .shadow(color: palette.softShadow, radius: 10, x: 0, y: 4)
            }
            .buttonStyle(NieNieGoldPillButtonStyle())
            .accessibilityIdentifier("nienie.specimen.pill")

            Spacer(minLength: 4)

            // Right Cluster: Jar + Studio + Settings
            HStack(spacing: 7) {
                Button {
                    viewModel.presentSheet(.historyJar)
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: "archivebox.fill")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(palette.accentGoldText)
                        Text("\(viewModel.totalCrushes)")
                            .nienieMeterReadout(size: .secondary, color: palette.inkPrimary)
                    }
                    .padding(.horizontal, 11)
                    .frame(minWidth: 44, minHeight: 44)
                    .background {
                        ZStack {
                            Capsule().fill(.ultraThinMaterial)
                            Capsule().fill(palette.hudGlassFill)
                        }
                    }
                    .overlay {
                        Capsule().strokeBorder(palette.hairlineStrong, lineWidth: 0.8)
                    }
                    .shadow(color: palette.softShadow, radius: 8, x: 0, y: 3)
                }
                .buttonStyle(NieNieGoldPillButtonStyle())
                .accessibilityLabel(NieNieL10n.Vault.collectionTitle(language))
                .accessibilityIdentifier("nienie.jar.pill")

                Button {
                    viewModel.presentSheet(.studioPicker)
                } label: {
                    Image(systemName: viewModel.studio.systemImage)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(palette.inkPrimary)
                        .frame(width: 44, height: 44)
                        .background {
                            ZStack {
                                Circle().fill(.ultraThinMaterial)
                                Circle().fill(palette.hudGlassFill)
                            }
                        }
                        .overlay {
                            Circle().strokeBorder(palette.hairlineStrong, lineWidth: 0.8)
                        }
                        .shadow(color: palette.softShadow, radius: 8, x: 0, y: 3)
                }
                .buttonStyle(NieNieGoldPillButtonStyle())
                .accessibilityLabel(NieNieL10n.HUD.studioButton(language))
                .accessibilityIdentifier("nienie.studio.pill")

                Button {
                    viewModel.presentSheet(.audioGraphicsSettings)
                } label: {
                    Image(systemName: "slider.horizontal.3")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(palette.inkPrimary)
                        .frame(width: 44, height: 44)
                        .background {
                            ZStack {
                                Circle().fill(.ultraThinMaterial)
                                Circle().fill(palette.hudGlassFill)
                            }
                        }
                        .overlay {
                            Circle().strokeBorder(palette.hairlineStrong, lineWidth: 0.8)
                        }
                        .shadow(color: palette.softShadow, radius: 8, x: 0, y: 3)
                }
                .buttonStyle(NieNieGoldPillButtonStyle())
                .accessibilityLabel(NieNieL10n.HUD.settingsButton(language))
                .accessibilityIdentifier("nienie.settings.pill")
            }
        }
    }

    @ViewBuilder
    private var specimenStatusChip: some View {
        if viewModel.isInTrialPreview {
            Text(NieNieL10n.HUD.trialBadge(language))
                .font(NieNieTypography.microLabel)
                .foregroundStyle(palette.frostCyanText)
                .padding(.horizontal, 6)
                .padding(.vertical, 2)
                .background(Capsule().fill(palette.frostCyan.opacity(0.16)))
        } else if specimen.isFree {
            Text(NieNieL10n.Brand.free(language))
                .font(NieNieTypography.microLabel)
                .foregroundStyle(palette.mintJadeText)
                .padding(.horizontal, 6)
                .padding(.vertical, 2)
                .background(Capsule().fill(palette.mintJade.opacity(0.16)))
        } else {
            Text(NieNieL10n.Brand.pro(language))
                .font(NieNieTypography.microLabel)
                .foregroundStyle(palette.accentGoldText)
                .padding(.horizontal, 6)
                .padding(.vertical, 2)
                .background(Capsule().fill(palette.accentGold.opacity(0.18)))
        }
    }
}

// MARK: - 5-Second Trial Preview Banner

private struct NieNieTrialPreviewBanner: View {
    @ObservedObject var viewModel: NieNieViewModel
    @Environment(\.nieniePalette) private var palette
    @Environment(\.nienieLanguage) private var language

    private var remainingLabel: String {
        let seconds = max(0.0, viewModel.trialSecondsRemaining ?? 0.0)
        let formatted = String(format: "%.1fs", locale: Locale(identifier: "en_US_POSIX"), seconds)
        return language.isChinese ? "免费试捏 · \(formatted)" : "Free Preview · \(formatted)"
    }

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "sparkles")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(palette.accentGoldText)

            Text(remainingLabel)
                .nienieMeterReadout(size: .secondary, color: palette.inkPrimary)

            Spacer(minLength: 4)

            Button {
                viewModel.presentPaywall(for: viewModel.selectedSpecimen)
            } label: {
                Text(
                    NieNieL10n.IAP.unlockSingleButton(
                        viewModel.formattedPrice(for: viewModel.selectedSpecimen),
                        language
                    )
                )
                .font(NieNieTypography.caption)
                .fontWeight(.semibold)
                .foregroundStyle(palette.accentGoldInk)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(Capsule().fill(palette.accentGold))
            }
            .buttonStyle(NieNieGoldPillButtonStyle())
            .accessibilityIdentifier("nienie.trial.unlock")
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .nienieGlassCard(cornerRadius: 16, highlighted: true)
    }
}

// MARK: - Subtle Toast Pill

private struct NieNieToastPill: View {
    let message: String
    let onDismiss: () -> Void
    @Environment(\.nieniePalette) private var palette

    var body: some View {
        Button(action: onDismiss) {
            HStack(spacing: 8) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(palette.mintJadeText)
                Text(message)
                    .font(NieNieTypography.caption)
                    .foregroundStyle(palette.meterInk)
                    .lineLimit(2)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(Capsule().fill(palette.meterWellSurface))
            .overlay(Capsule().strokeBorder(palette.goldHairline, lineWidth: 0.85))
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Active ASMR Playlist Floating HUD Pill

private struct NieNieActivePlaylistPill: View {
    let playlist: ASMRPlaylistPreset
    @ObservedObject var viewModel: NieNieViewModel
    let compactForSidebar: Bool

    @Environment(\.nieniePalette) private var palette
    @Environment(\.nienieLanguage) private var language

    private var accentColor: Color {
        Color(nienieHex: playlist.accentHex)
    }

    private var trackPositionLabel: String {
        let total = max(1, playlist.specimenIDs.count)
        let current = min(total, max(1, viewModel.playlistCursorIndex + 1))
        return "\(current)/\(total)"
    }

    var body: some View {
        HStack(spacing: compactForSidebar ? 6 : 8) {
            Image(systemName: playlist.symbolName)
                .font(.system(size: compactForSidebar ? 11 : 12, weight: .semibold))
                .foregroundStyle(accentColor)
                .frame(width: compactForSidebar ? 22 : 24, height: compactForSidebar ? 22 : 24)
                .background(Circle().fill(accentColor.opacity(0.18)))

            Text(playlist.title(language))
                .font(compactForSidebar ? NieNieTypography.caption : NieNieTypography.hudPill)
                .fontWeight(.semibold)
                .foregroundStyle(palette.meterInk)
                .lineLimit(1)
                .minimumScaleFactor(0.85)
                .layoutPriority(1)

            if compactForSidebar == false {
                Text(trackPositionLabel)
                    .nienieMeterReadout(size: .unit, color: palette.meterMuted)
                    .fixedSize()
            }

            Spacer(minLength: 2)

            Button {
                viewModel.advancePlaylistNext()
            } label: {
                HStack(spacing: 3) {
                    Text(NieNieL10n.Playlist.nextTrack(language))
                        .font(NieNieTypography.microLabel)
                        .fontWeight(.semibold)
                        .lineLimit(1)
                        .minimumScaleFactor(0.85)
                    Text("→")
                        .font(.system(size: 11, weight: .bold))
                }
                .foregroundStyle(Color(nienieHex: 0x0E0D10))
                .padding(.horizontal, compactForSidebar ? 8 : 10)
                .padding(.vertical, 5)
                .frame(minHeight: 28)
                .background(Capsule().fill(accentColor))
            }
            .buttonStyle(NieNieGoldPillButtonStyle())
            .accessibilityIdentifier("hud.playlist.next")

            Button {
                viewModel.stopPlaylist()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 10.5, weight: .bold))
                    .foregroundStyle(palette.meterInk.opacity(0.85))
                    .frame(width: 28, height: 28)
                    .background(Circle().fill(Color.white.opacity(0.12)))
            }
            .buttonStyle(NieNieGoldPillButtonStyle())
            .accessibilityLabel(NieNieL10n.Playlist.stopMix(language))
            .accessibilityIdentifier("hud.playlist.stop")
        }
        .padding(.horizontal, compactForSidebar ? 8 : 11)
        .padding(.vertical, compactForSidebar ? 5 : 6)
        .background {
            ZStack {
                Capsule().fill(.ultraThinMaterial)
                Capsule().fill(palette.meterWellSurface)
            }
        }
        .overlay {
            Capsule().strokeBorder(accentColor.opacity(0.58), lineWidth: 0.95)
        }
        .shadow(color: palette.softShadow, radius: 10, x: 0, y: 4)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("hud.playlist.pill")
    }
}

// MARK: - Live Binaural Spectrogram & Stress/Combo Telemetry Capsule

private struct NieNieLiveTelemetryCapsule: View {
    @ObservedObject var viewModel: NieNieViewModel
    let compactSpectrogram: Bool

    @Environment(\.nieniePalette) private var palette
    @Environment(\.nienieLanguage) private var language

    private var session: TactileSessionState { viewModel.session }
    private var specimen: ASMRSpecimen { viewModel.selectedSpecimen }

    private var stressProgress: Double {
        if session.isDestroyed { return 1.0 }
        return min(1.0, max(0.0, max(session.stressFraction, session.fractureProgress)))
    }

    private var progressTint: Color {
        if session.isDestroyed || stressProgress >= 0.82 {
            return palette.rubyCoral
        }
        if stressProgress >= 0.48 {
            return palette.accentGold
        }
        return palette.frostCyan
    }

    private var primaryReadout: String {
        if session.isDestroyed {
            return NieNieL10n.HUD.shattered(language)
        }
        switch viewModel.activeTool {
        case .hinokiKnife:
            return "\(NieNieL10n.HUD.slices(language)) \(session.slicesCompleted)/\(specimen.defaultSliceCount)"
        case .carvingBlade:
            return "\(NieNieL10n.HUD.curls(language)) \(session.shavingsCurled)/\(specimen.targetCarvingCurls)"
        case .burstPop where session.totalCells > 1:
            return "\(NieNieL10n.HUD.popped(language)) \(session.cellsPopped)/\(session.totalCells)"
        case .brassSpoon:
            return "\(NieNieL10n.HUD.cracks(language)) \(session.crackCount)/\(specimen.targetTapStrikes)"
        default:
            let pct = Int((stressProgress * 100.0).rounded())
            return "\(NieNieL10n.HUD.stress(language)) \(pct)%"
        }
    }

    var body: some View {
        VStack(spacing: 7) {
            if viewModel.showSpectrogram && compactSpectrogram {
                HStack(spacing: 10) {
                    NieNieSpectrogramCanvas(
                        snapshot: viewModel.spectrum,
                        palette: palette
                    )
                    .frame(maxWidth: .infinity)
                    .frame(height: 24)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(NieNieL10n.Acoustics.liveSpectrogram(language))
                    .accessibilityIdentifier("nienie.spectrogram.strip")

                    NieNieStereoPanIndicator(
                        pan: viewModel.spectrum.activePan,
                        isMuted: viewModel.spectrum.isMuted || viewModel.audioSettings.muted,
                        palette: palette,
                        language: language
                    )
                }
            }

            HStack(spacing: 10) {
                Text(primaryReadout)
                    .nienieMeterReadout(size: .secondary, color: palette.meterInk)

                GeometryReader { proxy in
                    let totalWidth = max(1, proxy.size.width)
                    let fillWidth = totalWidth * CGFloat(stressProgress)
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(palette.meterMuted.opacity(0.24))
                        Capsule()
                            .fill(progressTint)
                            .frame(width: fillWidth)
                    }
                }
                .frame(maxWidth: .infinity)
                .frame(height: 6)

                if viewModel.endlessFlowEnabled {
                    Image(systemName: "infinity")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(palette.accentGold)
                }

                if session.isDestroyed {
                    Text("\(NieNieL10n.HUD.tingle(language)) \(session.tingleScore)")
                        .nienieMeterReadout(size: .secondary, color: palette.accentGold)
                } else if session.comboCount > 0 {
                    Text("×\(session.comboCount)")
                        .nienieMeterReadout(size: .secondary, color: palette.accentGold)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 2)
                        .background(Capsule().fill(palette.accentGold.opacity(0.18)))
                } else if viewModel.isThermalThrottled {
                    Text("30FPS")
                        .nienieMeterReadout(size: .unit, color: palette.mintJade)
                }
            }
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier("nienie.stress.meter")
        }
        .padding(.horizontal, 13)
        .padding(.vertical, 9)
        .background {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(palette.meterWellSurface)
        }
        .overlay {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(
                    session.isDestroyed ? palette.goldHairline : palette.hairlineStrong,
                    lineWidth: 0.85
                )
        }
    }
}

// MARK: - Bottom Tactile Tool Switcher & Action Dock

private struct NieNieBottomTactileDock: View {
    @ObservedObject var viewModel: NieNieViewModel
    let onResetCamera: () -> Void

    @Environment(\.nieniePalette) private var palette
    @Environment(\.nienieLanguage) private var language

    private var isZH: Bool { language.isChinese }
    private var supportedTools: [TactileTool] {
        let tools = viewModel.selectedSpecimen.supportedTools
        return tools.isEmpty ? [viewModel.selectedSpecimen.primaryTool] : tools
    }

    private var primaryButtonTitle: String {
        if viewModel.session.isDestroyed {
            return NieNieL10n.Brand.playAgain(language)
        }
        return viewModel.activeTool.shortTitle(isChinese: isZH)
    }

    private var primaryButtonSymbol: String {
        if viewModel.session.isDestroyed {
            return viewModel.endlessFlowEnabled ? "infinity" : "arrow.clockwise"
        }
        return viewModel.activeTool.systemImage
    }

    var body: some View {
        NieNieGlassCard(cornerRadius: 22, padding: 10) {
            VStack(spacing: 10) {
                // Horizontal Tool Switcher Row
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 7) {
                        ForEach(supportedTools) { tool in
                            let isSelected = viewModel.activeTool == tool
                            Button {
                                viewModel.selectTool(tool)
                            } label: {
                                HStack(spacing: 5) {
                                    Image(systemName: tool.systemImage)
                                        .font(.system(size: 12, weight: .semibold))
                                    Text(tool.shortTitle(isChinese: isZH))
                                        .font(NieNieTypography.hudPill)
                                        .lineLimit(1)
                                        .minimumScaleFactor(0.85)
                                }
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .frame(minHeight: 36)
                                .foregroundStyle(
                                    isSelected ? palette.accentGoldInk : palette.inkPrimary
                                )
                                .background {
                                    Capsule().fill(
                                        isSelected
                                            ? palette.accentGold
                                            : palette.surfaceElevated.opacity(0.86)
                                    )
                                }
                                .overlay {
                                    Capsule().strokeBorder(
                                        isSelected ? palette.accentGold : palette.hairline,
                                        lineWidth: 0.75
                                    )
                                }
                            }
                            .buttonStyle(NieNieGoldPillButtonStyle())
                            .accessibilityIdentifier("nienie.tool.\(tool.rawValue)")
                        }
                    }
                    .padding(.horizontal, 2)
                }

                // Action Row: Primary Tactile Button + Reset + Summary/Share Card Pill
                HStack(spacing: 9) {
                    NieNieGoldPill(
                        primaryButtonTitle,
                        systemImage: primaryButtonSymbol,
                        variant: .primary,
                        fullWidth: true
                    ) {
                        viewModel.triggerPrimaryAction()
                    }
                    .accessibilityIdentifier("nienie.primary.action")

                    Button {
                        viewModel.resetCurrentSpecimen()
                        onResetCamera()
                    } label: {
                        Image(systemName: "arrow.counterclockwise")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(palette.inkPrimary)
                            .frame(width: 44, height: 44)
                            .background {
                                Circle().fill(palette.surfaceElevated)
                            }
                            .overlay {
                                Circle().strokeBorder(palette.hairlineStrong, lineWidth: 0.8)
                            }
                    }
                    .buttonStyle(NieNieGoldPillButtonStyle())
                    .accessibilityLabel(NieNieL10n.HUD.freshSpecimen(language))
                    .accessibilityIdentifier("nienie.reset.button")

                    if viewModel.session.isDestroyed || viewModel.latestRecord != nil {
                        Button {
                            viewModel.presentSheet(.crushSummary)
                        } label: {
                            HStack(spacing: 5) {
                                Image(systemName: "doc.richtext")
                                    .font(.system(size: 14, weight: .semibold))
                                Text(NieNieL10n.HUD.exportCard(language))
                                    .font(NieNieTypography.hudPill)
                                    .lineLimit(1)
                            }
                            .foregroundStyle(palette.accentGoldText)
                            .padding(.horizontal, 13)
                            .frame(minHeight: 44)
                            .background {
                                Capsule().fill(palette.surfaceElevated)
                            }
                            .overlay {
                                Capsule().strokeBorder(palette.goldHairline, lineWidth: 0.9)
                            }
                        }
                        .buttonStyle(NieNieGoldPillButtonStyle())
                        .accessibilityIdentifier("nienie.summary.button")
                    }
                }
            }
        }
    }
}

// MARK: - iPad Pro 13" M4 Floating 288pt Studio Soundboard Sidebar

private struct NieNieIPadSoundboardSidebar: View {
    @ObservedObject var viewModel: NieNieViewModel
    @Environment(\.nieniePalette) private var palette
    @Environment(\.nienieLanguage) private var language

    private var isZH: Bool { language.isChinese }
    private var specimen: ASMRSpecimen { viewModel.selectedSpecimen }

    private var cleanEndlessTitle: String {
        NieNieL10n.HUD.endlessShort(language)
            .replacingOccurrences(of: "∞", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var quickSpecimens: [ASMRSpecimen] {
        let favs = NieNieCatalog.specimens.filter {
            viewModel.entitlements.favoriteSpecimenIDs.contains($0.id) && viewModel.isSpecimenUnlocked($0)
        }
        let base = favs + NieNieCatalog.specimens.filter { viewModel.isSpecimenUnlocked($0) }
        var seen: Set<String> = []
        var unique: [ASMRSpecimen] = []
        for item in base where seen.insert(item.id).inserted {
            unique.append(item)
            if unique.count >= 6 { break }
        }
        return unique
    }

    var body: some View {
        ViewThatFits(in: .vertical) {
            NieNieGlassCard(cornerRadius: 22, padding: 13) {
                soundboardContent
            }

            NieNieGlassCard(cornerRadius: 22, padding: 13) {
                ScrollView(.vertical, showsIndicators: false) {
                    soundboardContent
                }
            }
        }
    }

    private var soundboardContent: some View {
        VStack(alignment: .leading, spacing: 11) {
            // 1. Active Specimen Header & 3 Acoustic Notes
            VStack(alignment: .leading, spacing: 7) {
                HStack(spacing: 10) {
                    NieNieSpecimenOrb(
                        primaryHex: specimen.primaryHex,
                        innerHex: specimen.innerHex,
                        size: 34
                    )
                    VStack(alignment: .leading, spacing: 2) {
                        Text(specimen.name(isChinese: isZH))
                            .font(NieNieTypography.sectionSerif)
                            .foregroundStyle(palette.inkPrimary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.85)
                        Text(specimen.acousticProfile.title(isChinese: isZH))
                            .font(NieNieTypography.caption)
                            .foregroundStyle(palette.inkSecondary)
                    }
                }

                HStack(spacing: 5) {
                    ForEach(Array(specimen.asmrNotes(isChinese: isZH).prefix(3)), id: \.self) { note in
                        Text(note)
                            .font(NieNieTypography.microLabel)
                            .foregroundStyle(palette.frostCyanText)
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                            .padding(.horizontal, 7)
                            .padding(.vertical, 3)
                            .background(Capsule().fill(palette.frostCyan.opacity(0.14)))
                    }
                }
            }

            // 2. Material Physical DNA Card (Hardness / Brittleness / Wetness)
            VStack(alignment: .leading, spacing: 6) {
                Text(NieNieL10n.Vault.materialDNA(language))
                    .font(NieNieTypography.microLabel)
                    .foregroundStyle(palette.inkMuted)

                VStack(spacing: 5) {
                    materialDNABar(
                        label: NieNieL10n.Vault.hardness(language),
                        value: specimen.hardness,
                        tint: palette.accentGold
                    )
                    materialDNABar(
                        label: NieNieL10n.Vault.brittleness(language),
                        value: specimen.brittleness,
                        tint: palette.frostCyan
                    )
                    materialDNABar(
                        label: NieNieL10n.Vault.wetness(language),
                        value: specimen.wetness,
                        tint: palette.mintJade
                    )
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 8)
                .background(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(palette.surfaceElevated.opacity(0.76))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .strokeBorder(palette.hairline, lineWidth: 0.75)
                )
            }

            NieNieHairlineDivider()

            // 3. Live 24-Band Stereo Binaural Meter
            VStack(alignment: .leading, spacing: 7) {
                HStack {
                    Text(NieNieL10n.Acoustics.liveSpectrogram(language))
                        .font(NieNieTypography.microLabel)
                        .foregroundStyle(palette.inkMuted)
                    Spacer()
                    Text(specimen.acousticProfile.dominantFrequencyBandLabel)
                        .nienieMeterReadout(size: .unit, color: palette.frostCyanText)
                }

                VStack(spacing: 7) {
                    NieNieSpectrogramCanvas(
                        snapshot: viewModel.spectrum,
                        palette: palette
                    )
                    .frame(maxWidth: .infinity)
                    .frame(height: 40)
                    .accessibilityElement(children: .ignore)
                    .accessibilityIdentifier("nienie.spectrogram.strip")

                    NieNieStereoEarBars(
                        leftLevel: viewModel.spectrum.leftLevel,
                        rightLevel: viewModel.spectrum.rightLevel,
                        palette: palette,
                        language: language
                    )
                }
                .padding(9)
                .background(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(palette.meterWellSurface)
                )
            }

            // 4. Binaural EQ Quick Switcher (2x2 Pill Grid)
            VStack(alignment: .leading, spacing: 6) {
                Text(NieNieL10n.Acoustics.eqSectionTitle(language))
                    .font(NieNieTypography.microLabel)
                    .foregroundStyle(palette.inkMuted)

                LazyVGrid(
                    columns: [
                        GridItem(.flexible(), spacing: 6),
                        GridItem(.flexible(), spacing: 6)
                    ],
                    spacing: 6
                ) {
                    ForEach(BinauralEQPreset.allCases) { preset in
                        let active = viewModel.eqPreset == preset
                        Button {
                            viewModel.setEQPreset(preset)
                        } label: {
                            HStack(spacing: 4) {
                                Image(systemName: preset.systemImage)
                                    .font(.system(size: 10, weight: .semibold))
                                Text(isZH ? preset.titleZH : preset.titleEN)
                                    .font(NieNieTypography.caption)
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.78)
                            }
                            .frame(maxWidth: .infinity, minHeight: 32)
                            .padding(.horizontal, 7)
                            .foregroundStyle(active ? palette.accentGoldInk : palette.inkPrimary)
                            .background(
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .fill(active ? palette.accentGold : palette.surfaceElevated)
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .strokeBorder(
                                        active ? palette.accentGold : palette.hairline,
                                        lineWidth: 0.75
                                    )
                            )
                        }
                        .buttonStyle(NieNieGoldPillButtonStyle())
                        .accessibilityIdentifier("nienie.sidebar.eq.\(preset.rawValue)")
                    }
                }
            }

            // 5. Endless Combo Flow Toggle (Single SF Symbol infinity + clean text)
            HStack(spacing: 8) {
                Image(systemName: "infinity")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(
                        viewModel.endlessFlowEnabled ? palette.accentGoldText : palette.inkMuted
                    )
                Text(cleanEndlessTitle)
                    .font(NieNieTypography.caption)
                    .fontWeight(.semibold)
                    .foregroundStyle(palette.inkPrimary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
                Spacer(minLength: 4)
                Toggle(
                    isOn: Binding(
                        get: { viewModel.endlessFlowEnabled },
                        set: { viewModel.setEndlessFlowEnabled($0) }
                    )
                ) {
                    EmptyView()
                }
                .labelsHidden()
                .tint(palette.accentGold)
                .accessibilityLabel(cleanEndlessTitle)
                .accessibilityIdentifier("nienie.sidebar.endless.toggle")
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(
                RoundedRectangle(cornerRadius: 11, style: .continuous)
                    .fill(palette.surfaceElevated.opacity(0.82))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 11, style: .continuous)
                    .strokeBorder(
                        viewModel.endlessFlowEnabled ? palette.goldHairline : palette.hairline,
                        lineWidth: 0.8
                    )
            )

            // 6. Curated ASMR Mixes Quick-Launch Grid (2x2) + Active Mix Bar
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 6) {
                    Text(NieNieL10n.Playlist.sectionTitle(language))
                        .font(NieNieTypography.microLabel)
                        .foregroundStyle(palette.inkMuted)
                        .lineLimit(1)
                        .minimumScaleFactor(0.85)
                    Spacer(minLength: 4)
                    if viewModel.activePlaylist != nil {
                        Text(NieNieL10n.Playlist.activeBadge(language))
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundStyle(palette.accentGoldText)
                            .lineLimit(1)
                            .minimumScaleFactor(0.85)
                    }
                }

                if let activePlaylist = viewModel.activePlaylist {
                    NieNieActivePlaylistPill(
                        playlist: activePlaylist,
                        viewModel: viewModel,
                        compactForSidebar: true
                    )
                }

                LazyVGrid(
                    columns: [
                        GridItem(.flexible(), spacing: 6),
                        GridItem(.flexible(), spacing: 6)
                    ],
                    spacing: 6
                ) {
                    ForEach(ASMRPlaylistPreset.allCases) { preset in
                        let active = viewModel.activePlaylist == preset
                        let presetAccent = Color(nienieHex: preset.accentHex)
                        Button {
                            viewModel.startPlaylist(preset)
                        } label: {
                            HStack(spacing: 4) {
                                Image(systemName: preset.symbolName)
                                    .font(.system(size: 10, weight: .semibold))
                                    .foregroundStyle(active ? palette.accentGoldInk : presetAccent)
                                Text(preset.title(language))
                                    .font(NieNieTypography.caption)
                                    .fontWeight(.semibold)
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.85)
                            }
                            .frame(maxWidth: .infinity, minHeight: 30)
                            .padding(.horizontal, 7)
                            .foregroundStyle(active ? palette.accentGoldInk : palette.inkPrimary)
                            .background(
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .fill(active ? palette.accentGold : palette.surfaceElevated)
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .strokeBorder(
                                        active ? palette.accentGold : presetAccent.opacity(0.38),
                                        lineWidth: active ? 1.0 : 0.75
                                    )
                            )
                        }
                        .buttonStyle(NieNieGoldPillButtonStyle())
                        .accessibilityIdentifier("ipad.playlist.\(preset.rawValue)")
                    }
                }
            }

            NieNieHairlineDivider()

            // 7. 4-Studio Quick Pads
            VStack(alignment: .leading, spacing: 6) {
                Text(NieNieL10n.Studios.sectionTitle(language))
                    .font(NieNieTypography.microLabel)
                    .foregroundStyle(palette.inkMuted)

                LazyVGrid(
                    columns: [
                        GridItem(.flexible(), spacing: 6),
                        GridItem(.flexible(), spacing: 6)
                    ],
                    spacing: 6
                ) {
                    ForEach(StudioEnvironment.allCases) { env in
                        let active = viewModel.studio == env
                        Button {
                            viewModel.selectStudio(env)
                        } label: {
                            HStack(spacing: 5) {
                                Image(systemName: env.systemImage)
                                    .font(.system(size: 11, weight: .semibold))
                                Text(env.title(isChinese: isZH))
                                    .font(NieNieTypography.caption)
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.8)
                            }
                            .frame(maxWidth: .infinity, minHeight: 32)
                            .padding(.horizontal, 7)
                            .foregroundStyle(active ? palette.accentGoldInk : palette.inkPrimary)
                            .background(
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .fill(active ? palette.accentGold : palette.surfaceElevated)
                            )
                        }
                        .buttonStyle(NieNieGoldPillButtonStyle())
                    }
                }
            }

            NieNieHairlineDivider()

            // 7. Quick Specimen Switcher (Free + Unlocked Favorites)
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(NieNieL10n.Vault.title(language))
                        .font(NieNieTypography.microLabel)
                        .foregroundStyle(palette.inkMuted)
                    Spacer()
                    Button {
                        viewModel.presentSheet(.specimenVault)
                    } label: {
                        Text("\(viewModel.unlockedCount)/\(NieNieCatalog.specimens.count)")
                            .nienieMeterReadout(size: .unit, color: palette.accentGoldText)
                    }
                    .buttonStyle(.plain)
                }

                LazyVGrid(
                    columns: [
                        GridItem(.flexible(), spacing: 6),
                        GridItem(.flexible(), spacing: 6)
                    ],
                    spacing: 6
                ) {
                    ForEach(quickSpecimens) { item in
                        let active = item.id == specimen.id
                        Button {
                            viewModel.selectSpecimen(item)
                        } label: {
                            HStack(spacing: 6) {
                                NieNieSpecimenOrb(
                                    primaryHex: item.primaryHex,
                                    innerHex: item.innerHex,
                                    size: 16
                                )
                                Text(item.shortName(isChinese: isZH))
                                    .font(NieNieTypography.caption)
                                    .foregroundStyle(palette.inkPrimary)
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.85)
                                Spacer(minLength: 0)
                            }
                            .padding(.horizontal, 8)
                            .padding(.vertical, 6)
                            .background(
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .fill(palette.surfaceElevated)
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .strokeBorder(
                                        active ? palette.accentGold : palette.hairline,
                                        lineWidth: active ? 1.0 : 0.7
                                    )
                            )
                        }
                        .buttonStyle(NieNieGoldPillButtonStyle())
                    }
                }
            }

            NieNieHairlineDivider()

            // 8. Hardware Keyboard Shortcut Footer
            HStack(spacing: 6) {
                Image(systemName: "keyboard")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(palette.inkMuted)
                Text("Space · R · Tab · ⌘1-4")
                    .nienieMeterReadout(size: .unit, color: palette.inkMuted)
            }
        }
    }

    private func materialDNABar(label: String, value: Double, tint: Color) -> some View {
        let clamped = value.isFinite ? min(max(value, 0.0), 1.0) : 0.0
        let pct = Int((clamped * 100.0).rounded())
        return HStack(spacing: 7) {
            Text(label)
                .font(NieNieTypography.microLabel)
                .foregroundStyle(palette.inkSecondary)
                .lineLimit(1)
                .minimumScaleFactor(0.85)
                .frame(width: isZH ? 32 : 58, alignment: .leading)

            GeometryReader { proxy in
                let width = max(1, proxy.size.width)
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(palette.surfaceSubtle)
                    Capsule()
                        .fill(tint)
                        .frame(width: max(4, width * CGFloat(clamped)))
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 5)

            Text("\(pct)%")
                .nienieMeterReadout(size: .unit, color: palette.inkPrimary)
                .frame(width: 30, alignment: .trailing)
        }
    }
}

// MARK: - Hidden iPad / External Keyboard Shortcut Bridge

private struct NieNieKeyboardShortcutBridge: View {
    @ObservedObject var viewModel: NieNieViewModel

    var body: some View {
        Group {
            Button("") { viewModel.handleKeyboardPrimaryAction() }
                .keyboardShortcut(.space, modifiers: [])
            Button("") { viewModel.handleKeyboardResetSpecimen() }
                .keyboardShortcut("r", modifiers: [])
            Button("") { viewModel.handleKeyboardCycleTool() }
                .keyboardShortcut(.tab, modifiers: [])
            Button("") { viewModel.handleKeyboardSelectStudio(index: 0) }
                .keyboardShortcut("1", modifiers: .command)
            Button("") { viewModel.handleKeyboardSelectStudio(index: 1) }
                .keyboardShortcut("2", modifiers: .command)
            Button("") { viewModel.handleKeyboardSelectStudio(index: 2) }
                .keyboardShortcut("3", modifiers: .command)
            Button("") { viewModel.handleKeyboardSelectStudio(index: 3) }
                .keyboardShortcut("4", modifiers: .command)
            Button("") { viewModel.presentSheet(.specimenVault) }
                .keyboardShortcut("v", modifiers: .command)
            Button("") { viewModel.presentSheet(.crushSummary) }
                .keyboardShortcut("s", modifiers: .command)
            Button("") { viewModel.presentSheet(.audioGraphicsSettings) }
                .keyboardShortcut(",", modifiers: .command)
        }
        .frame(width: 0, height: 0)
        .opacity(0.001)
        .allowsHitTesting(false)
    }
}

// MARK: - Shared Tactile Visual Components (Reused Across HUD & Overlay Sheets)

struct NieNieSpecimenOrb: View {
    let primaryHex: UInt32
    let innerHex: UInt32
    let size: CGFloat

    var body: some View {
        Circle()
            .fill(
                RadialGradient(
                    colors: [
                        Color(nienieHex: innerHex),
                        Color(nienieHex: primaryHex)
                    ],
                    center: .topLeading,
                    startRadius: size * 0.08,
                    endRadius: size * 0.72
                )
            )
            .overlay {
                Circle()
                    .strokeBorder(Color.white.opacity(0.28), lineWidth: 0.75)
            }
            .frame(width: size, height: size)
    }
}

struct NieNieSpectrogramCanvas: View {
    let snapshot: ASMRSpectrumSnapshot
    let palette: NieNiePalette

    var body: some View {
        Canvas { context, size in
            let count = max(1, ASMRSpectrumSnapshot.bandCount)
            let gap: CGFloat = 2.0
            let barWidth = max(1.5, (size.width - CGFloat(count - 1) * gap) / CGFloat(count))
            let muted = snapshot.isMuted

            for index in 0..<count {
                let rawValue = index < snapshot.bands.count ? snapshot.bands[index] : 0.0
                let clamped = rawValue.isFinite ? min(max(rawValue, 0.0), 1.0) : 0.0
                let displayHeight = muted
                    ? max(2.0, size.height * 0.08)
                    : max(3.0, size.height * CGFloat(0.10 + clamped * 0.90))
                let x = CGFloat(index) * (barWidth + gap)
                let y = size.height - displayHeight
                let rect = CGRect(x: x, y: y, width: barWidth, height: displayHeight)
                let barPath = Path(roundedRect: rect, cornerRadius: barWidth * 0.45)

                let barColor: Color
                if muted {
                    barColor = palette.meterMuted.opacity(0.35)
                } else if clamped > 0.78 {
                    barColor = palette.accentGold
                } else if index >= count / 2 {
                    barColor = palette.frostCyan
                } else {
                    barColor = palette.frostCyan.opacity(0.76)
                }
                context.fill(barPath, with: .color(barColor))
            }
        }
    }
}

struct NieNieStereoPanIndicator: View {
    let pan: Double
    let isMuted: Bool
    let palette: NieNiePalette
    let language: NieNieLanguage

    private var normalizedPan: CGFloat {
        let safe = pan.isFinite ? min(max(pan, -1.0), 1.0) : 0.0
        return CGFloat((safe + 1.0) * 0.5)
    }

    var body: some View {
        HStack(spacing: 4) {
            if isMuted {
                Image(systemName: "speaker.slash.fill")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(palette.rubyCoral)
            } else {
                Text("L")
                    .nienieMeterReadout(size: .unit, color: palette.meterMuted)
                GeometryReader { proxy in
                    let trackW = max(12, proxy.size.width)
                    let dotX = max(3, min(trackW - 3, trackW * normalizedPan))
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(palette.meterMuted.opacity(0.32))
                            .frame(height: 3)
                        Circle()
                            .fill(palette.accentGold)
                            .frame(width: 7, height: 7)
                            .position(x: dotX, y: proxy.size.height * 0.5)
                    }
                }
                .frame(width: 34, height: 12)
                Text("R")
                    .nienieMeterReadout(size: .unit, color: palette.meterMuted)
            }
        }
    }
}

struct NieNieStereoEarBars: View {
    let leftLevel: Double
    let rightLevel: Double
    let palette: NieNiePalette
    let language: NieNieLanguage

    private func clamped(_ value: Double) -> CGFloat {
        let safe = value.isFinite ? min(max(value, 0.0), 1.0) : 0.0
        return CGFloat(safe)
    }

    var body: some View {
        VStack(spacing: 5) {
            earRow(label: NieNieL10n.Acoustics.leftEar(language), level: clamped(leftLevel))
            earRow(label: NieNieL10n.Acoustics.rightEar(language), level: clamped(rightLevel))
        }
    }

    private func earRow(label: String, level: CGFloat) -> some View {
        HStack(spacing: 8) {
            Text(label)
                .nienieMeterReadout(size: .unit, color: palette.meterMuted)
                .frame(width: 38, alignment: .leading)

            GeometryReader { proxy in
                let width = max(1, proxy.size.width)
                ZStack(alignment: .leading) {
                    Capsule().fill(palette.meterMuted.opacity(0.24))
                    Capsule()
                        .fill(level > 0.78 ? palette.accentGold : palette.frostCyan)
                        .frame(width: max(3, width * level))
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 5)

            Text("\(Int((level * 100).rounded()))%")
                .nienieMeterReadout(size: .unit, color: palette.meterInk)
                .frame(width: 30, alignment: .trailing)
        }
    }
}
