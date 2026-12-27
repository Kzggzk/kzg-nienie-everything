import SwiftUI
import UIKit

// MARK: - Unified Sheet Router (All 9 Flagship Sheets)

public struct NieNieSheetRouterView: View {
    public let sheet: ActiveNieNieSheet
    @ObservedObject public var viewModel: NieNieViewModel

    public init(sheet: ActiveNieNieSheet, viewModel: NieNieViewModel) {
        self.sheet = sheet
        self.viewModel = viewModel
    }

    public var body: some View {
        switch sheet {
        case .specimenVault:
            SpecimenVaultSheet(viewModel: viewModel)
        case .vaultPaywall:
            VaultPaywallSheet(viewModel: viewModel)
        case .studioPicker:
            StudioPickerSheet(viewModel: viewModel)
        case .audioGraphicsSettings:
            AudioGraphicsSettingsSheet(viewModel: viewModel)
        case .crushSummary:
            CrushSummarySheet(viewModel: viewModel)
        case .exportCard:
            ExportCardSheet(viewModel: viewModel)
        case .historyJar:
            HistoryJarSheet(viewModel: viewModel)
        case .achievements:
            AchievementsSheet(viewModel: viewModel)
        case .changelog:
            ChangelogSheet(viewModel: viewModel)
        }
    }
}

// MARK: - Shared Sheet Shell Helper

private struct NieNieSheetScaffold<Content: View>: View {
    let title: String
    let rootIdentifier: String
    let onClose: () -> Void
    let content: Content

    @Environment(\.nieniePalette) private var palette
    @Environment(\.nienieLanguage) private var language

    init(
        title: String,
        rootIdentifier: String,
        onClose: @escaping () -> Void,
        @ViewBuilder content: () -> Content
    ) {
        self.title = title
        self.rootIdentifier = rootIdentifier
        self.onClose = onClose
        self.content = content()
    }

    var body: some View {
        NavigationStack {
            ZStack {
                palette.canvas
                    .ignoresSafeArea()

                content
            }
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier(rootIdentifier)
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: onClose) {
                        Text(NieNieL10n.Brand.close(language))
                            .font(NieNieTypography.hudPill)
                            .foregroundStyle(palette.accentGoldText)
                    }
                    .accessibilityIdentifier("sheet.close.button")
                }
            }
        }
    }
}

// MARK: - 1. 34-Specimen Artisan Vault Sheet

private enum VaultFilterSelection: Hashable {
    case all
    case free
    case pro
    case family(SpecimenFamily)
}

public struct SpecimenVaultSheet: View {
    @ObservedObject var viewModel: NieNieViewModel
    @Environment(\.nieniePalette) private var palette
    @Environment(\.nienieLanguage) private var language
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    @State private var selectedFilter: VaultFilterSelection

    public init(viewModel: NieNieViewModel) {
        self._viewModel = ObservedObject(wrappedValue: viewModel)
        self._selectedFilter = State(initialValue: Self.resolvedFilter(from: viewModel.initialVaultFilterRaw))
    }

    private var isZH: Bool { language.isChinese }

    private var trimmedQuery: String {
        viewModel.vaultSearchQuery.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var filteredSpecimens: [ASMRSpecimen] {
        switch selectedFilter {
        case .all:
            return NieNieCatalog.searchSpecimens(query: viewModel.vaultSearchQuery)
        case .free:
            return NieNieCatalog.searchSpecimens(
                query: viewModel.vaultSearchQuery,
                freeOnly: true
            )
        case .pro:
            return NieNieCatalog.searchSpecimens(
                query: viewModel.vaultSearchQuery,
                proOnly: true
            )
        case .family(let family):
            return NieNieCatalog.searchSpecimens(
                query: viewModel.vaultSearchQuery,
                family: family
            )
        }
    }

    private var gridColumns: [GridItem] {
        let count = horizontalSizeClass == .regular ? 3 : 2
        return Array(repeating: GridItem(.flexible(), spacing: 12), count: count)
    }

    private static func resolvedFilter(from raw: String) -> VaultFilterSelection {
        let normalized = raw.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        switch normalized {
        case "free":
            return .free
        case "pro":
            return .pro
        case "all", "":
            return .all
        default:
            if let family = SpecimenFamily.allCases.first(where: { $0.rawValue.lowercased() == normalized }) {
                return .family(family)
            }
            return .all
        }
    }

    public var body: some View {
        NieNieSheetScaffold(
            title: NieNieL10n.Vault.title(language),
            rootIdentifier: "sheet.vault.root",
            onClose: { viewModel.dismissSheet() }
        ) {
            ScrollView(.vertical, showsIndicators: false) {
                VStack(alignment: .leading, spacing: 13) {
                    VaultHeaderCard(viewModel: viewModel)

                    // Live Bilingual Search Bar
                    HStack(spacing: 8) {
                        Image(systemName: "magnifyingglass")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(palette.inkMuted)

                        TextField(
                            NieNieL10n.Vault.searchPlaceholder(language),
                            text: $viewModel.vaultSearchQuery
                        )
                        .font(NieNieTypography.body)
                        .foregroundStyle(palette.inkPrimary)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled(true)
                        .submitLabel(.search)
                        .accessibilityIdentifier("vault.search.field")

                        if trimmedQuery.isEmpty == false {
                            Text(NieNieL10n.Vault.searchResultCount(filteredSpecimens.count, language))
                                .nienieMeterReadout(size: .unit, color: palette.accentGoldText)

                            Button {
                                viewModel.vaultSearchQuery = ""
                            } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundStyle(palette.inkMuted)
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel(NieNieL10n.Vault.clearSearch(language))
                            .accessibilityIdentifier("vault.search.clear")
                        }
                    }
                    .padding(.horizontal, 12)
                    .frame(minHeight: 42)
                    .background(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(palette.surfaceElevated)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .strokeBorder(
                                trimmedQuery.isEmpty ? palette.hairline : palette.goldHairline,
                                lineWidth: 0.85
                            )
                    )

                    VaultFilterChipStrip(
                        selectedFilter: $selectedFilter,
                        palette: palette,
                        language: language
                    )

                    VaultPlaylistsStrip(viewModel: viewModel)

                    if filteredSpecimens.isEmpty {
                        NieNieStudioCard(cornerRadius: 16, padding: 20) {
                            VStack(spacing: 10) {
                                Image(systemName: "magnifyingglass")
                                    .font(.system(size: 24, weight: .medium))
                                    .foregroundStyle(palette.inkMuted)
                                Text(NieNieL10n.Vault.noSearchResults(language))
                                    .font(NieNieTypography.caption)
                                    .foregroundStyle(palette.inkSecondary)
                                    .multilineTextAlignment(.center)
                                Button {
                                    viewModel.vaultSearchQuery = ""
                                    selectedFilter = .all
                                } label: {
                                    Text(NieNieL10n.Vault.clearSearch(language))
                                        .font(NieNieTypography.caption)
                                        .fontWeight(.semibold)
                                        .foregroundStyle(palette.accentGoldText)
                                        .padding(.horizontal, 14)
                                        .padding(.vertical, 7)
                                        .background(Capsule().fill(palette.surfaceElevated))
                                        .overlay(Capsule().strokeBorder(palette.goldHairline, lineWidth: 0.8))
                                }
                                .buttonStyle(NieNieGoldPillButtonStyle())
                            }
                            .frame(maxWidth: .infinity)
                        }
                    } else {
                        LazyVGrid(columns: gridColumns, spacing: 12) {
                            ForEach(filteredSpecimens) { specimen in
                                SpecimenVaultGridCell(
                                    specimen: specimen,
                                    viewModel: viewModel
                                )
                            }
                        }
                    }

                    Text(NieNieL10n.IAP.oneTimePurchaseNote(language))
                        .font(NieNieTypography.caption)
                        .foregroundStyle(palette.inkMuted)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.top, 6)
                        .padding(.bottom, 16)
                }
                .padding(.horizontal, 16)
                .padding(.top, 10)
            }
        }
        .onChange(of: viewModel.initialVaultFilterRaw) { _, nextRaw in
            selectedFilter = Self.resolvedFilter(from: nextRaw)
        }
    }
}

private struct VaultHeaderCard: View {
    @ObservedObject var viewModel: NieNieViewModel
    @Environment(\.nieniePalette) private var palette
    @Environment(\.nienieLanguage) private var language

    private var isZH: Bool { language.isChinese }
    private var totalCount: Int { max(1, NieNieCatalog.specimens.count) }
    private var isAllUnlocked: Bool {
        viewModel.entitlements.allAccessVaultUnlocked || viewModel.unlockedCount >= totalCount
    }
    private var progressFraction: CGFloat {
        CGFloat(min(1.0, max(0.0, Double(viewModel.unlockedCount) / Double(totalCount))))
    }

    var body: some View {
        NieNieStudioCard(cornerRadius: 18, padding: 14, borderColor: palette.goldHairline) {
            VStack(alignment: .leading, spacing: 11) {
                HStack(alignment: .firstTextBaseline) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(
                            isZH
                                ? "12 款永久免费 · 22 款尊享 ($0.99/件)"
                                : "12 Free · 22 Pro ($0.99 each)"
                        )
                        .font(NieNieTypography.bodyMedium)
                        .foregroundStyle(palette.inkPrimary)

                        Text(
                            NieNieL10n.Vault.unlockedProgress(
                                viewModel.unlockedCount,
                                totalCount,
                                language
                            )
                        )
                        .nienieMeterReadout(size: .secondary, color: palette.accentGoldText)
                    }

                    Spacer()

                    if isAllUnlocked {
                        NieNieCategoryBadge(
                            NieNieL10n.Vault.ownedBadge(language),
                            systemImage: "checkmark.seal.fill",
                            tint: palette.mintJadeText
                        )
                    } else {
                        NieNieCategoryBadge(
                            NieNieL10n.IAP.vaultPassValueTag(language),
                            systemImage: "sparkles",
                            tint: palette.accentGoldText
                        )
                    }
                }

                // Unlocked progress bar
                GeometryReader { proxy in
                    let width = max(1, proxy.size.width)
                    ZStack(alignment: .leading) {
                        Capsule().fill(palette.surfaceSubtle)
                        Capsule()
                            .fill(isAllUnlocked ? palette.mintJade : palette.accentGold)
                            .frame(width: max(8, width * progressFraction))
                    }
                }
                .frame(maxWidth: .infinity)
                .frame(height: 6)

                if isAllUnlocked {
                    Text(NieNieL10n.IAP.alreadyUnlocked(language))
                        .font(NieNieTypography.caption)
                        .foregroundStyle(palette.mintJadeText)
                } else {
                    HStack(spacing: 8) {
                        NieNieGoldPill(
                            isZH
                                ? "解锁全部 22 款尊享 (\(viewModel.formattedAllAccessPrice()))"
                                : "Unlock All 22 Pro (\(viewModel.formattedAllAccessPrice()))",
                            systemImage: "crown.fill",
                            variant: .primary,
                            isDisabled: viewModel.isStoreBusy,
                            fullWidth: true
                        ) {
                            Task {
                                await viewModel.purchaseAllAccessVault()
                            }
                        }
                        .accessibilityIdentifier("vault.unlock.all")

                        Button {
                            Task {
                                await viewModel.restorePurchases()
                            }
                        } label: {
                            Text(NieNieL10n.IAP.restorePurchases(language))
                                .font(NieNieTypography.caption)
                                .fontWeight(.semibold)
                                .foregroundStyle(palette.inkSecondary)
                                .lineLimit(1)
                                .minimumScaleFactor(0.85)
                                .padding(.horizontal, 12)
                                .frame(minHeight: 44)
                                .background(Capsule().fill(palette.surfaceElevated))
                                .overlay(Capsule().strokeBorder(palette.hairline, lineWidth: 0.75))
                        }
                        .buttonStyle(NieNieGoldPillButtonStyle())
                        .disabled(viewModel.isStoreBusy)
                        .accessibilityIdentifier("vault.restore.button")
                    }
                }

                if let errorMsg = viewModel.storeErrorMessage, errorMsg.isEmpty == false {
                    Text(errorMsg)
                        .font(NieNieTypography.caption)
                        .foregroundStyle(palette.rubyCoral)
                }
            }
        }
    }
}

private struct VaultFilterChipStrip: View {
    @Binding var selectedFilter: VaultFilterSelection
    let palette: NieNiePalette
    let language: NieNieLanguage

    private var isZH: Bool { language.isChinese }

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 7) {
                chip(
                    title: NieNieL10n.Vault.allFilter(language),
                    filter: .all,
                    identifier: "vault.filter.all"
                )
                chip(
                    title: NieNieL10n.Vault.freeFilter(language),
                    filter: .free,
                    identifier: "vault.filter.free"
                )
                chip(
                    title: NieNieL10n.Vault.proFilter(language),
                    filter: .pro,
                    identifier: "vault.filter.pro"
                )

                ForEach(SpecimenFamily.allCases) { family in
                    chip(
                        title: family.shortTitle(isChinese: isZH),
                        systemImage: family.systemImage,
                        filter: .family(family),
                        identifier: "vault.filter.\(family.rawValue)"
                    )
                }
            }
            .padding(.vertical, 2)
        }
    }

    private func chip(
        title: String,
        systemImage: String? = nil,
        filter: VaultFilterSelection,
        identifier: String
    ) -> some View {
        let isSelected = selectedFilter == filter
        return Button {
            withAnimation(NieNieSpring.tactileSnap) {
                selectedFilter = filter
            }
        } label: {
            HStack(spacing: 4) {
                if let systemImage {
                    Image(systemName: systemImage)
                        .font(.system(size: 11, weight: .semibold))
                }
                Text(title)
                    .font(NieNieTypography.caption)
                    .fontWeight(.semibold)
                    .lineLimit(1)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .foregroundStyle(isSelected ? palette.accentGoldInk : palette.inkSecondary)
            .background(
                Capsule().fill(isSelected ? palette.accentGold : palette.surfaceElevated)
            )
            .overlay(
                Capsule().strokeBorder(
                    isSelected ? palette.accentGold : palette.hairline,
                    lineWidth: 0.75
                )
            )
        }
        .buttonStyle(NieNieGoldPillButtonStyle())
        .accessibilityIdentifier(identifier)
    }
}

private struct VaultPlaylistsStrip: View {
    @ObservedObject var viewModel: NieNieViewModel
    @Environment(\.nieniePalette) private var palette
    @Environment(\.nienieLanguage) private var language

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                Image(systemName: "sparkles.rectangle.stack.fill")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(palette.accentGoldText)
                Text(NieNieL10n.Playlist.sectionTitle(language))
                    .font(NieNieTypography.microLabel)
                    .foregroundStyle(palette.inkSecondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
                Spacer(minLength: 4)
                if let active = viewModel.activePlaylist {
                    HStack(spacing: 4) {
                        Circle()
                            .fill(Color(nienieHex: active.accentHex))
                            .frame(width: 6, height: 6)
                        Text(NieNieL10n.Playlist.activeBadge(language))
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundStyle(palette.accentGoldText)
                            .lineLimit(1)
                            .minimumScaleFactor(0.85)
                    }
                    .padding(.horizontal, 7)
                    .padding(.vertical, 3)
                    .background(Capsule().fill(palette.surfaceElevated))
                }
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(ASMRPlaylistPreset.allCases) { preset in
                        let isActive = viewModel.activePlaylist == preset
                        let accent = Color(nienieHex: preset.accentHex)

                        Button {
                            viewModel.startPlaylist(preset)
                        } label: {
                            VStack(alignment: .leading, spacing: 7) {
                                HStack(spacing: 6) {
                                    Image(systemName: preset.symbolName)
                                        .font(.system(size: 12, weight: .semibold))
                                        .foregroundStyle(accent)
                                        .frame(width: 26, height: 26)
                                        .background(
                                            Circle().fill(accent.opacity(palette.isDark ? 0.22 : 0.16))
                                        )

                                    Spacer(minLength: 4)

                                    if isActive {
                                        HStack(spacing: 3) {
                                            Image(systemName: "waveform")
                                                .font(.system(size: 9, weight: .bold))
                                            Text(NieNieL10n.Playlist.activeBadge(language))
                                                .font(.system(size: 9.5, weight: .semibold))
                                                .lineLimit(1)
                                                .minimumScaleFactor(0.85)
                                        }
                                        .foregroundStyle(Color(nienieHex: 0x0E0D10))
                                        .padding(.horizontal, 7)
                                        .padding(.vertical, 3)
                                        .background(Capsule().fill(accent))
                                    } else {
                                        Image(systemName: "play.circle.fill")
                                            .font(.system(size: 16, weight: .semibold))
                                            .foregroundStyle(accent.opacity(0.86))
                                    }
                                }

                                VStack(alignment: .leading, spacing: 3) {
                                    Text(preset.title(language))
                                        .font(NieNieTypography.bodyMedium)
                                        .fontWeight(.semibold)
                                        .foregroundStyle(palette.inkPrimary)
                                        .lineLimit(1)
                                        .minimumScaleFactor(0.85)

                                    Text(preset.subtitle(language))
                                        .font(NieNieTypography.microLabel)
                                        .foregroundStyle(palette.inkSecondary)
                                        .lineLimit(2)
                                        .minimumScaleFactor(0.85)
                                        .multilineTextAlignment(.leading)
                                }

                                HStack(spacing: 6) {
                                    Text(NieNieL10n.Playlist.tracksCount(preset.specimenIDs.count, language))
                                        .font(.system(size: 10, weight: .semibold, design: .monospaced))
                                        .foregroundStyle(palette.inkPrimary)
                                        .lineLimit(1)
                                        .minimumScaleFactor(0.85)
                                        .padding(.horizontal, 7)
                                        .padding(.vertical, 3)
                                        .background(Capsule().fill(palette.surfaceElevated))
                                        .overlay(
                                            Capsule().strokeBorder(accent.opacity(0.36), lineWidth: 0.7)
                                        )

                                    Spacer(minLength: 0)
                                }
                            }
                            .padding(11)
                            .frame(width: 186)
                            .frame(minHeight: 112, alignment: .topLeading)
                            .background {
                                RoundedRectangle(cornerRadius: 15, style: .continuous)
                                    .fill(palette.card)
                                    .overlay {
                                        LinearGradient(
                                            colors: [
                                                accent.opacity(
                                                    isActive
                                                        ? (palette.isDark ? 0.24 : 0.16)
                                                        : (palette.isDark ? 0.12 : 0.08)
                                                ),
                                                Color.clear
                                            ],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                        .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
                                    }
                            }
                            .overlay {
                                RoundedRectangle(cornerRadius: 15, style: .continuous)
                                    .strokeBorder(
                                        accent.opacity(isActive ? 0.92 : 0.45),
                                        lineWidth: isActive ? 1.4 : 0.95
                                    )
                            }
                        }
                        .buttonStyle(NieNieGoldPillButtonStyle())
                        .accessibilityIdentifier("vault.playlist.\(preset.rawValue)")
                    }
                }
                .padding(.vertical, 2)
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("vault.playlists.strip")
    }
}

private struct SpecimenVaultGridCell: View {
    let specimen: ASMRSpecimen
    @ObservedObject var viewModel: NieNieViewModel

    @Environment(\.nieniePalette) private var palette
    @Environment(\.nienieLanguage) private var language

    private var isZH: Bool { language.isChinese }
    private var isUnlocked: Bool { viewModel.isSpecimenUnlocked(specimen) }
    private var isActive: Bool { viewModel.selectedSpecimen.id == specimen.id }
    private var isFavorite: Bool { viewModel.entitlements.favoriteSpecimenIDs.contains(specimen.id) }

    var body: some View {
        NieNieStudioCard(
            cornerRadius: 16,
            padding: 11,
            borderColor: isActive ? palette.accentGold : palette.hairline
        ) {
            VStack(alignment: .leading, spacing: 8) {
                // Top Visual Emblem & Status Badge
                ZStack(alignment: .topTrailing) {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color(nienieHex: specimen.primaryHex, alpha: palette.isDark ? 0.36 : 0.24),
                                    Color(nienieHex: specimen.innerHex, alpha: palette.isDark ? 0.16 : 0.12)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .overlay {
                            RadialGradient(
                                colors: [
                                    Color.white.opacity(palette.isDark ? 0.12 : 0.24),
                                    Color.clear
                                ],
                                center: .topLeading,
                                startRadius: 4,
                                endRadius: 72
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 70)
                        .overlay {
                            ZStack(alignment: .bottomTrailing) {
                                ZStack(alignment: .topLeading) {
                                    NieNieSpecimenOrb(
                                        primaryHex: specimen.primaryHex,
                                        innerHex: specimen.innerHex,
                                        size: 44
                                    )
                                    .shadow(
                                        color: Color(nienieHex: specimen.primaryHex, alpha: 0.34),
                                        radius: 6,
                                        x: 0,
                                        y: 3
                                    )

                                    Ellipse()
                                        .fill(
                                            LinearGradient(
                                                colors: [
                                                    Color.white.opacity(0.62),
                                                    Color.white.opacity(0.0)
                                                ],
                                                startPoint: .top,
                                                endPoint: .bottom
                                            )
                                        )
                                        .frame(width: 17, height: 9)
                                        .rotationEffect(.degrees(-28))
                                        .offset(x: 7, y: 6)
                                }

                                Image(systemName: specimen.family.systemImage)
                                    .font(.system(size: 9, weight: .bold))
                                    .foregroundStyle(palette.inkPrimary)
                                    .frame(width: 18, height: 18)
                                    .background(Circle().fill(palette.card.opacity(0.92)))
                                    .overlay(
                                        Circle().strokeBorder(palette.goldHairline, lineWidth: 0.75)
                                    )
                                    .offset(x: 4, y: 3)
                            }
                        }
                        .overlay(alignment: .topLeading) {
                            statusBadge
                                .padding(6)
                        }
                        .onTapGesture {
                            if isUnlocked {
                                viewModel.selectSpecimen(specimen)
                            } else {
                                viewModel.presentPaywall(for: specimen)
                            }
                        }

                    Button {
                        viewModel.toggleFavoriteSpecimen(specimen.id)
                    } label: {
                        Image(systemName: isFavorite ? "star.fill" : "star")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(isFavorite ? palette.accentGold : palette.inkMuted)
                            .frame(width: 28, height: 28)
                            .background(Circle().fill(palette.card.opacity(0.82)))
                    }
                    .buttonStyle(.plain)
                    .padding(5)
                }

                // Specimen Title & Primary Tool
                VStack(alignment: .leading, spacing: 3) {
                    Text(specimen.name(isChinese: isZH))
                        .font(NieNieTypography.bodyMedium)
                        .foregroundStyle(palette.inkPrimary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.84)

                    HStack(spacing: 4) {
                        Image(systemName: specimen.primaryTool.systemImage)
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundStyle(palette.accentGoldText)
                        Text(specimen.primaryTool.shortTitle(isChinese: isZH))
                            .font(NieNieTypography.microLabel)
                            .foregroundStyle(palette.inkSecondary)
                            .lineLimit(1)
                        Spacer(minLength: 0)
                        Text(specimen.family.shortTitle(isChinese: isZH))
                            .font(NieNieTypography.microLabel)
                            .foregroundStyle(palette.inkMuted)
                            .lineLimit(1)
                    }
                }

                // 3 ASMR Acoustic Tags
                HStack(spacing: 4) {
                    ForEach(Array(specimen.asmrNotes(isChinese: isZH).prefix(3)), id: \.self) { note in
                        Text(note)
                            .font(.system(size: 10, weight: .medium))
                            .foregroundStyle(palette.inkSecondary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.75)
                            .padding(.horizontal, 5)
                            .padding(.vertical, 2)
                            .background(Capsule().fill(palette.surfaceElevated))
                    }
                }

                Spacer(minLength: 0)

                // Footer Action Row
                if isUnlocked {
                    Button {
                        viewModel.selectSpecimen(specimen)
                    } label: {
                        Text(
                            isActive
                                ? NieNieL10n.Brand.active(language)
                                : NieNieL10n.Vault.selectSpecimen(language)
                        )
                        .font(NieNieTypography.caption)
                        .fontWeight(.semibold)
                        .foregroundStyle(isActive ? palette.accentGoldInk : palette.inkPrimary)
                        .frame(maxWidth: .infinity, minHeight: 34)
                        .background(
                            Capsule().fill(isActive ? palette.accentGold : palette.surfaceElevated)
                        )
                    }
                    .buttonStyle(NieNieGoldPillButtonStyle())
                    .accessibilityIdentifier("vault.select.\(specimen.id)")
                } else {
                    HStack(spacing: 6) {
                        Button {
                            viewModel.startTrialPreview(for: specimen)
                        } label: {
                            Text(NieNieL10n.Vault.tryFiveSeconds(language))
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundStyle(palette.frostCyanText)
                                .lineLimit(1)
                                .minimumScaleFactor(0.74)
                                .padding(.horizontal, 4)
                                .frame(maxWidth: .infinity, minHeight: 34)
                                .background(Capsule().fill(palette.frostCyan.opacity(0.14)))
                                .overlay(
                                    Capsule().strokeBorder(palette.frostCyan.opacity(0.32), lineWidth: 0.75)
                                )
                        }
                        .buttonStyle(NieNieGoldPillButtonStyle())
                        .accessibilityIdentifier("vault.try.\(specimen.id)")

                        Button {
                            Task {
                                await viewModel.purchaseSpecimen(specimen)
                            }
                        } label: {
                            Text(viewModel.formattedPrice(for: specimen))
                                .nienieMeterReadout(size: .unit, color: palette.accentGoldInk)
                                .frame(maxWidth: .infinity, minHeight: 34)
                                .background(Capsule().fill(palette.accentGold))
                        }
                        .buttonStyle(NieNieGoldPillButtonStyle())
                        .disabled(viewModel.isStoreBusy)
                        .accessibilityIdentifier("vault.buy.\(specimen.id)")
                    }
                }
            }
        }
    }

    @ViewBuilder
    private var statusBadge: some View {
        if specimen.isFree {
            Text(NieNieL10n.Vault.freeBadge(language))
                .font(.system(size: 10, weight: .semibold))
                .foregroundStyle(palette.mintJadeText)
                .padding(.horizontal, 6)
                .padding(.vertical, 2)
                .background(Capsule().fill(palette.card.opacity(0.88)))
        } else if isUnlocked {
            Text(NieNieL10n.Vault.ownedBadge(language))
                .font(.system(size: 10, weight: .semibold))
                .foregroundStyle(palette.mintJadeText)
                .padding(.horizontal, 6)
                .padding(.vertical, 2)
                .background(Capsule().fill(palette.card.opacity(0.88)))
        } else {
            Text(viewModel.formattedPrice(for: specimen))
                .nienieMeterReadout(size: .unit, color: palette.accentGoldText)
                .padding(.horizontal, 6)
                .padding(.vertical, 2)
                .background(Capsule().fill(palette.card.opacity(0.88)))
        }
    }
}

// MARK: - 2. StoreKit 2 Vault Paywall Sheet

public struct VaultPaywallSheet: View {
    @ObservedObject var viewModel: NieNieViewModel
    @Environment(\.nieniePalette) private var palette
    @Environment(\.nienieLanguage) private var language

    private var isZH: Bool { language.isChinese }

    private var targetSpecimen: ASMRSpecimen {
        if let explicit = viewModel.paywallTargetSpecimen {
            return explicit
        }
        if viewModel.selectedSpecimen.isFree == false {
            return viewModel.selectedSpecimen
        }
        return NieNieCatalog.premiumSpecimens.first ?? NieNieCatalog.defaultSpecimen
    }

    public var body: some View {
        NieNieSheetScaffold(
            title: isZH ? "匠心标本解锁" : "Artisan Specimen Vault",
            rootIdentifier: "sheet.paywall.root",
            onClose: { viewModel.dismissSheet() }
        ) {
            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 14) {
                    // Hero Specimen Preview Card
                    NieNieStudioCard(cornerRadius: 20, padding: 18, borderColor: palette.goldHairline) {
                        VStack(spacing: 12) {
                            ZStack {
                                Circle()
                                    .fill(Color(nienieHex: targetSpecimen.primaryHex, alpha: 0.22))
                                    .frame(width: 96, height: 96)
                                NieNieSpecimenOrb(
                                    primaryHex: targetSpecimen.primaryHex,
                                    innerHex: targetSpecimen.innerHex,
                                    size: 72
                                )
                            }

                            VStack(spacing: 4) {
                                Text(targetSpecimen.name(isChinese: isZH))
                                    .font(NieNieTypography.specimenTitle)
                                    .foregroundStyle(palette.inkPrimary)
                                    .multilineTextAlignment(.center)

                                Text(targetSpecimen.subtitle(isChinese: isZH))
                                    .font(NieNieTypography.caption)
                                    .foregroundStyle(palette.inkSecondary)
                                    .multilineTextAlignment(.center)
                            }

                            // 3 ASMR Acoustic Traits
                            HStack(spacing: 6) {
                                ForEach(Array(targetSpecimen.asmrNotes(isChinese: isZH).prefix(3)), id: \.self) { trait in
                                    NieNieCategoryBadge(
                                        trait,
                                        systemImage: "waveform",
                                        tint: palette.frostCyanText
                                    )
                                }
                            }

                            NieNieHairlineDivider()

                            // Tactile Material Meters
                            HStack(spacing: 16) {
                                materialStat(
                                    label: NieNieL10n.Vault.hardness(language),
                                    value: targetSpecimen.hardness
                                )
                                materialStat(
                                    label: NieNieL10n.Vault.brittleness(language),
                                    value: targetSpecimen.brittleness
                                )
                                materialStat(
                                    label: NieNieL10n.Vault.wetness(language),
                                    value: targetSpecimen.wetness
                                )
                            }
                        }
                    }

                    // 5s Free Try First
                    NieNieGoldPill(
                        isZH ? "先免费试捏 5 秒体验质感" : "5s Free Try First",
                        systemImage: "hand.tap.fill",
                        variant: .secondary,
                        isDisabled: viewModel.isStoreBusy,
                        fullWidth: true
                    ) {
                        viewModel.startTrialPreview(for: targetSpecimen)
                    }
                    .accessibilityIdentifier("paywall.try.button")

                    // Single Specimen Unlock ($0.99)
                    NieNieGoldPill(
                        isZH
                            ? "单件永久解锁 — \(viewModel.formattedPrice(for: targetSpecimen))"
                            : "Unlock This Specimen — \(viewModel.formattedPrice(for: targetSpecimen))",
                        systemImage: "lock.open.fill",
                        variant: .secondary,
                        isDisabled: viewModel.isStoreBusy,
                        fullWidth: true
                    ) {
                        Task {
                            await viewModel.purchaseSpecimen(targetSpecimen)
                        }
                    }
                    .accessibilityIdentifier("paywall.buy.single")

                    // Complete 22-Specimen Artisan Vault ($4.99 Save 77%)
                    NieNieStudioCard(cornerRadius: 18, padding: 14, borderColor: palette.accentGold) {
                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                Text(NieNieL10n.IAP.vaultPassTitle(language))
                                    .font(NieNieTypography.bodyMedium)
                                    .foregroundStyle(palette.inkPrimary)
                                Spacer()
                                NieNieCategoryBadge(
                                    NieNieL10n.IAP.vaultPassValueTag(language),
                                    tint: palette.accentGoldText
                                )
                            }

                            Text(NieNieL10n.IAP.vaultPassSubtitle(language))
                                .font(NieNieTypography.caption)
                                .foregroundStyle(palette.inkSecondary)

                            NieNieGoldPill(
                                isZH
                                    ? "全套 22 款典藏库买断 — \(viewModel.formattedAllAccessPrice()) (省 77%)"
                                    : "Complete 22-Specimen Artisan Vault — \(viewModel.formattedAllAccessPrice()) (Save 77%)",
                                systemImage: "crown.fill",
                                variant: .primary,
                                isDisabled: viewModel.isStoreBusy,
                                fullWidth: true
                            ) {
                                Task {
                                    await viewModel.purchaseAllAccessVault()
                                }
                            }
                            .accessibilityIdentifier("paywall.buy.all")
                        }
                    }

                    if viewModel.isStoreBusy {
                        HStack(spacing: 8) {
                            ProgressView()
                            Text(NieNieL10n.IAP.purchasing(language))
                                .font(NieNieTypography.caption)
                                .foregroundStyle(palette.inkSecondary)
                        }
                    }

                    if let errorMsg = viewModel.storeErrorMessage, errorMsg.isEmpty == false {
                        Text(errorMsg)
                            .font(NieNieTypography.caption)
                            .foregroundStyle(palette.rubyCoral)
                            .multilineTextAlignment(.center)
                    }

                    // Restore Purchases
                    Button {
                        Task {
                            await viewModel.restorePurchases()
                        }
                    } label: {
                        Text(NieNieL10n.IAP.restorePurchases(language))
                            .font(NieNieTypography.bodyMedium)
                            .foregroundStyle(palette.accentGoldText)
                            .frame(minHeight: 44)
                    }
                    .disabled(viewModel.isStoreBusy)
                    .accessibilityIdentifier("paywall.restore")

                    // Honest Non-Consumable One-Time Purchase Disclosure
                    Text(
                        isZH
                            ? "一次性非消耗型买断，无任何自动续费订阅，无广告。全部 12 款初始标本永久免费畅玩，支持同 Apple 账户跨设备恢复购买。"
                            : "Honest one-time non-consumable purchase. Zero auto-renewing subscriptions and zero ads. All 12 starter specimens remain free forever, and purchases restore across your devices."
                    )
                    .font(NieNieTypography.caption)
                    .foregroundStyle(palette.inkMuted)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 8)
                    .padding(.bottom, 16)
                }
                .padding(.horizontal, 16)
                .padding(.top, 10)
            }
        }
    }

    private func materialStat(label: String, value: Double) -> some View {
        let pct = Int((min(1.0, max(0.0, value.isFinite ? value : 0.0)) * 100.0).rounded())
        return VStack(spacing: 2) {
            Text("\(pct)%")
                .nienieMeterReadout(size: .primary, color: palette.inkPrimary)
            Text(label)
                .font(NieNieTypography.microLabel)
                .foregroundStyle(palette.inkMuted)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - 3. Studio Environment Picker Sheet

public struct StudioPickerSheet: View {
    @ObservedObject var viewModel: NieNieViewModel
    @Environment(\.nieniePalette) private var palette
    @Environment(\.nienieLanguage) private var language

    private var isZH: Bool { language.isChinese }

    public var body: some View {
        NieNieSheetScaffold(
            title: NieNieL10n.Studios.sectionTitle(language),
            rootIdentifier: "sheet.studio.root",
            onClose: { viewModel.dismissSheet() }
        ) {
            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 12) {
                    Text(
                        isZH
                            ? "四座声学台面全部永久免费切换，实时联动光影材质与双耳空间底噪。"
                            : "All 4 acoustic studio surfaces are free forever, shaping both 3D lighting and binaural room acoustics."
                    )
                    .font(NieNieTypography.caption)
                    .foregroundStyle(palette.inkSecondary)
                    .frame(maxWidth: .infinity, alignment: .leading)

                    ForEach(StudioEnvironment.allCases) { env in
                        let isSelected = viewModel.studio == env
                        Button {
                            viewModel.selectStudio(env)
                            viewModel.dismissSheet()
                        } label: {
                            NieNieStudioCard(
                                cornerRadius: 16,
                                padding: 14,
                                borderColor: isSelected ? palette.accentGold : palette.hairline
                            ) {
                                HStack(spacing: 14) {
                                    ZStack {
                                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                                            .fill(Color(nienieHex: env.backdropHex))
                                            .frame(width: 54, height: 54)
                                            .overlay {
                                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                                    .strokeBorder(palette.goldHairline, lineWidth: 0.75)
                                            }
                                        Image(systemName: env.systemImage)
                                            .font(.system(size: 20, weight: .semibold))
                                            .foregroundStyle(palette.accentGold)
                                    }

                                    VStack(alignment: .leading, spacing: 4) {
                                        HStack(spacing: 6) {
                                            Text(env.title(isChinese: isZH))
                                                .font(NieNieTypography.sectionSerif)
                                                .foregroundStyle(palette.inkPrimary)

                                            NieNieCategoryBadge(
                                                NieNieL10n.Brand.free(language),
                                                tint: palette.mintJadeText
                                            )
                                        }

                                        Text(env.subtitle(isChinese: isZH))
                                            .font(NieNieTypography.caption)
                                            .foregroundStyle(palette.inkSecondary)
                                            .multilineTextAlignment(.leading)

                                        Text("\(Int(env.keyLightKelvin.rounded()))K")
                                            .nienieMeterReadout(size: .unit, color: palette.inkMuted)
                                    }

                                    Spacer(minLength: 4)

                                    Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                                        .font(.system(size: 20, weight: .semibold))
                                        .foregroundStyle(isSelected ? palette.accentGold : palette.inkMuted)
                                }
                            }
                        }
                        .buttonStyle(NieNieGoldPillButtonStyle())
                        .accessibilityIdentifier("studio.option.\(env.rawValue)")
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 10)
                .padding(.bottom, 20)
            }
        }
    }
}

// MARK: - 4. Audio, Binaural & Graphics Settings Sheet

public struct AudioGraphicsSettingsSheet: View {
    @ObservedObject var viewModel: NieNieViewModel
    @Environment(\.nieniePalette) private var palette
    @Environment(\.nienieLanguage) private var language

    @State private var showResetConfirmation: Bool = false

    private var isZH: Bool { language.isChinese }

    public var body: some View {
        NieNieSheetScaffold(
            title: NieNieL10n.Settings.title(language),
            rootIdentifier: "sheet.settings.root",
            onClose: { viewModel.dismissSheet() }
        ) {
            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 14) {
                    SettingsBinauralMonitorCard(viewModel: viewModel)

                    SettingsAudioFadersCard(viewModel: viewModel)

                    SettingsAudioTactileTogglesCard(viewModel: viewModel)

                    SettingsThermalQualityCard(viewModel: viewModel)

                    SettingsAppearanceLanguageCard(viewModel: viewModel)

                    SettingsLinksAndDataCard(
                        viewModel: viewModel,
                        showResetConfirmation: $showResetConfirmation
                    )
                }
                .padding(.horizontal, 16)
                .padding(.top, 10)
                .padding(.bottom, 24)
            }
        }
        .alert(
            NieNieL10n.Settings.resetConfirmTitle(language),
            isPresented: $showResetConfirmation
        ) {
            Button(NieNieL10n.Brand.cancel(language), role: .cancel) {}
            Button(NieNieL10n.Brand.reset(language), role: .destructive) {
                viewModel.resetAllProgress(preservePurchases: true)
            }
        } message: {
            Text(NieNieL10n.Settings.resetConfirmBody(language))
        }
    }
}

private struct SettingsBinauralMonitorCard: View {
    @ObservedObject var viewModel: NieNieViewModel
    @Environment(\.nieniePalette) private var palette
    @Environment(\.nienieLanguage) private var language

    private var isZH: Bool { language.isChinese }

    private var peakHzLabel: String {
        let hz = viewModel.spectrum.peakFrequencyHz
        guard hz.isFinite, hz > 1.0 else { return "—" }
        if hz >= 1000.0 {
            return String(format: "%.1f kHz", locale: Locale(identifier: "en_US_POSIX"), hz / 1000.0)
        }
        return "\(Int(hz.rounded())) Hz"
    }

    var body: some View {
        NieNieStudioCard(cornerRadius: 18, padding: 14, borderColor: palette.goldHairline) {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(NieNieL10n.Acoustics.sectionTitle(language))
                            .font(NieNieTypography.sectionSerif)
                            .foregroundStyle(palette.inkPrimary)
                        Text(NieNieL10n.Acoustics.headphonesTip(language))
                            .font(NieNieTypography.caption)
                            .foregroundStyle(palette.inkSecondary)
                    }
                    Spacer()
                    Text(peakHzLabel)
                        .nienieMeterReadout(size: .secondary, color: palette.frostCyanText)
                }

                VStack(spacing: 8) {
                    NieNieSpectrogramCanvas(
                        snapshot: viewModel.spectrum,
                        palette: palette
                    )
                    .frame(maxWidth: .infinity)
                    .frame(height: 52)

                    NieNieStereoEarBars(
                        leftLevel: viewModel.spectrum.leftLevel,
                        rightLevel: viewModel.spectrum.rightLevel,
                        palette: palette,
                        language: language
                    )
                }
                .padding(10)
                .background(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(palette.meterWellSurface)
                )

                NieNieHairlineDivider()

                // 4-Mode Binaural Acoustic EQ Preset Selector
                VStack(alignment: .leading, spacing: 7) {
                    HStack {
                        Text(NieNieL10n.Acoustics.eqSectionTitle(language))
                            .font(NieNieTypography.microLabel)
                            .foregroundStyle(palette.inkMuted)
                        Spacer()
                        Text(isZH ? viewModel.eqPreset.titleZH : viewModel.eqPreset.titleEN)
                            .font(NieNieTypography.microLabel)
                            .foregroundStyle(palette.accentGoldText)
                    }

                    LazyVGrid(
                        columns: [
                            GridItem(.flexible(), spacing: 8),
                            GridItem(.flexible(), spacing: 8)
                        ],
                        spacing: 8
                    ) {
                        ForEach(BinauralEQPreset.allCases) { preset in
                            let isSelected = viewModel.eqPreset == preset
                            Button {
                                viewModel.setEQPreset(preset)
                            } label: {
                                HStack(spacing: 6) {
                                    Image(systemName: preset.systemImage)
                                        .font(.system(size: 12, weight: .semibold))
                                    Text(isZH ? preset.titleZH : preset.titleEN)
                                        .font(NieNieTypography.caption)
                                        .fontWeight(.semibold)
                                        .lineLimit(1)
                                        .minimumScaleFactor(0.82)
                                }
                                .frame(maxWidth: .infinity, minHeight: 38)
                                .padding(.horizontal, 10)
                                .foregroundStyle(
                                    isSelected ? palette.accentGoldInk : palette.inkPrimary
                                )
                                .background(
                                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                                        .fill(isSelected ? palette.accentGold : palette.surfaceElevated)
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                                        .strokeBorder(
                                            isSelected ? palette.accentGold : palette.hairline,
                                            lineWidth: 0.8
                                        )
                                )
                            }
                            .buttonStyle(NieNieGoldPillButtonStyle())
                            .accessibilityIdentifier("settings.eq.\(preset.rawValue)")
                        }
                    }

                    Text(isZH ? viewModel.eqPreset.subtitleZH : viewModel.eqPreset.subtitleEN)
                        .font(NieNieTypography.caption)
                        .foregroundStyle(palette.inkSecondary)
                        .lineLimit(2)
                }

                NieNieGoldPill(
                    language.isChinese ? "试听双耳脉冲" : "Preview Binaural Pulse",
                    systemImage: "waveform.path.ecg",
                    variant: .secondary,
                    fullWidth: true
                ) {
                    viewModel.previewBinauralPulse()
                }
                .accessibilityIdentifier("settings.binaural.preview")
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("settings.binaural.card")
    }
}

private struct SettingsAudioFadersCard: View {
    @ObservedObject var viewModel: NieNieViewModel
    @Environment(\.nieniePalette) private var palette
    @Environment(\.nienieLanguage) private var language

    var body: some View {
        NieNieStudioCard(cornerRadius: 16, padding: 14) {
            VStack(spacing: 12) {
                faderRow(
                    title: NieNieL10n.Acoustics.asmrVolume(language),
                    value: Binding(
                        get: { viewModel.audioSettings.asmrVolume },
                        set: { viewModel.setASMRVolume($0) }
                    )
                )

                NieNieHairlineDivider()

                faderRow(
                    title: NieNieL10n.Acoustics.roomAmbience(language),
                    value: Binding(
                        get: { viewModel.audioSettings.roomAmbienceVolume },
                        set: { viewModel.setRoomAmbienceVolume($0) }
                    )
                )

                NieNieHairlineDivider()

                faderRow(
                    title: NieNieL10n.Acoustics.binauralWidth(language),
                    value: Binding(
                        get: { viewModel.audioSettings.binauralWidth },
                        set: { viewModel.setBinauralWidth($0) }
                    )
                )

                NieNieHairlineDivider()

                faderRow(
                    title: NieNieL10n.Acoustics.earProximity(language),
                    value: Binding(
                        get: { viewModel.audioSettings.earProximityBoost },
                        set: { viewModel.setEarProximityBoost($0) }
                    )
                )
            }
        }
    }

    private func faderRow(title: String, value: Binding<Double>) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(title)
                    .font(NieNieTypography.bodyMedium)
                    .foregroundStyle(palette.inkPrimary)
                Spacer()
                Text("\(Int((min(1.0, max(0.0, value.wrappedValue)) * 100.0).rounded()))%")
                    .nienieMeterReadout(size: .secondary, color: palette.accentGoldText)
            }
            Slider(value: value, in: 0.0...1.0)
                .tint(palette.accentGold)
        }
    }
}

private struct SettingsAudioTactileTogglesCard: View {
    @ObservedObject var viewModel: NieNieViewModel
    @Environment(\.nieniePalette) private var palette
    @Environment(\.nienieLanguage) private var language

    var body: some View {
        NieNieStudioCard(cornerRadius: 16, padding: 14) {
            VStack(spacing: 11) {
                Toggle(
                    isOn: Binding(
                        get: { viewModel.audioSettings.mixWithOtherAudio },
                        set: { viewModel.setMixWithOtherAudio($0) }
                    )
                ) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(NieNieL10n.Acoustics.mixWithMusic(language))
                            .font(NieNieTypography.bodyMedium)
                            .foregroundStyle(palette.inkPrimary)
                        Text(NieNieL10n.Acoustics.mixWithMusicDetail(language))
                            .font(NieNieTypography.caption)
                            .foregroundStyle(palette.inkSecondary)
                    }
                }
                .tint(palette.accentGold)
                .accessibilityIdentifier("settings.audio.mix")

                NieNieHairlineDivider()

                Toggle(
                    isOn: Binding(
                        get: { viewModel.audioSettings.muted },
                        set: { viewModel.setAudioMuted($0) }
                    )
                ) {
                    Text(NieNieL10n.Acoustics.muteAudio(language))
                        .font(NieNieTypography.bodyMedium)
                        .foregroundStyle(palette.inkPrimary)
                }
                .tint(palette.accentGold)

                NieNieHairlineDivider()

                Toggle(
                    isOn: Binding(
                        get: { viewModel.hapticsEnabled },
                        set: { viewModel.setHapticsEnabled($0) }
                    )
                ) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(NieNieL10n.Settings.hapticsToggle(language))
                            .font(NieNieTypography.bodyMedium)
                            .foregroundStyle(palette.inkPrimary)
                        Text(NieNieL10n.Settings.hapticsDetail(language))
                            .font(NieNieTypography.caption)
                            .foregroundStyle(palette.inkSecondary)
                    }
                }
                .tint(palette.accentGold)

                NieNieHairlineDivider()

                Toggle(
                    isOn: Binding(
                        get: { viewModel.slowMoOnShatter },
                        set: { viewModel.setSlowMoOnShatter($0) }
                    )
                ) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(NieNieL10n.Settings.slowMoToggle(language))
                            .font(NieNieTypography.bodyMedium)
                            .foregroundStyle(palette.inkPrimary)
                        Text(NieNieL10n.Settings.slowMoDetail(language))
                            .font(NieNieTypography.caption)
                            .foregroundStyle(palette.inkSecondary)
                    }
                }
                .tint(palette.accentGold)
                .accessibilityIdentifier("settings.slowmo.toggle")

                NieNieHairlineDivider()

                Toggle(
                    isOn: Binding(
                        get: { viewModel.endlessFlowEnabled },
                        set: { viewModel.setEndlessFlowEnabled($0) }
                    )
                ) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(NieNieL10n.Settings.endlessFlowToggle(language))
                            .font(NieNieTypography.bodyMedium)
                            .foregroundStyle(palette.inkPrimary)
                        Text(NieNieL10n.Settings.endlessFlowDetail(language))
                            .font(NieNieTypography.caption)
                            .foregroundStyle(palette.inkSecondary)
                    }
                }
                .tint(palette.accentGold)
                .accessibilityIdentifier("settings.endless.toggle")

                NieNieHairlineDivider()

                Toggle(
                    isOn: Binding(
                        get: { viewModel.showSpectrogram },
                        set: { viewModel.setShowSpectrogram($0) }
                    )
                ) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(NieNieL10n.Settings.spectrogramToggle(language))
                            .font(NieNieTypography.bodyMedium)
                            .foregroundStyle(palette.inkPrimary)
                        Text(NieNieL10n.Settings.spectrogramDetail(language))
                            .font(NieNieTypography.caption)
                            .foregroundStyle(palette.inkSecondary)
                    }
                }
                .tint(palette.accentGold)
            }
        }
    }
}

private struct SettingsThermalQualityCard: View {
    @ObservedObject var viewModel: NieNieViewModel
    @Environment(\.nieniePalette) private var palette
    @Environment(\.nienieLanguage) private var language

    private var isZH: Bool { language.isChinese }

    var body: some View {
        NieNieStudioCard(cornerRadius: 16, padding: 14) {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text(NieNieL10n.Settings.graphicsSection(language))
                        .font(NieNieTypography.sectionSerif)
                        .foregroundStyle(palette.inkPrimary)
                    Spacer()
                    if viewModel.isThermalThrottled {
                        NieNieCategoryBadge(
                            isZH ? "护温已介入" : "Thermal Guard",
                            systemImage: "thermometer.medium",
                            tint: palette.rubyCoral
                        )
                    }
                }

                VStack(spacing: 8) {
                    ForEach(GraphicsQualityTier.allCases) { tier in
                        let isSelected = viewModel.qualityTier == tier
                        Button {
                            viewModel.setQualityTier(tier)
                        } label: {
                            HStack(spacing: 10) {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(tier.title(isChinese: isZH))
                                        .font(NieNieTypography.bodyMedium)
                                        .foregroundStyle(palette.inkPrimary)
                                    Text(tier.subtitle(isChinese: isZH))
                                        .font(NieNieTypography.caption)
                                        .foregroundStyle(palette.inkSecondary)
                                        .multilineTextAlignment(.leading)
                                }
                                Spacer()
                                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                                    .font(.system(size: 18, weight: .semibold))
                                    .foregroundStyle(isSelected ? palette.accentGold : palette.inkMuted)
                            }
                            .padding(10)
                            .background(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .fill(palette.surfaceElevated)
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .strokeBorder(
                                        isSelected ? palette.accentGold : palette.hairline,
                                        lineWidth: isSelected ? 1.0 : 0.75
                                    )
                            )
                        }
                        .buttonStyle(NieNieGoldPillButtonStyle())
                        .accessibilityIdentifier("settings.quality.\(tier.rawValue)")
                    }
                }
            }
        }
    }
}

private struct SettingsAppearanceLanguageCard: View {
    @ObservedObject var viewModel: NieNieViewModel
    @Environment(\.nieniePalette) private var palette
    @Environment(\.nienieLanguage) private var language

    var body: some View {
        NieNieStudioCard(cornerRadius: 16, padding: 14) {
            VStack(alignment: .leading, spacing: 12) {
                Text(NieNieL10n.Settings.appearanceSection(language))
                    .font(NieNieTypography.sectionSerif)
                    .foregroundStyle(palette.inkPrimary)

                HStack(spacing: 8) {
                    ForEach(NieNieThemeMode.allCases) { mode in
                        let isSelected = viewModel.themeMode == mode
                        Button {
                            viewModel.setThemeMode(mode)
                        } label: {
                            HStack(spacing: 5) {
                                Image(systemName: mode.symbolName)
                                    .font(.system(size: 12, weight: .semibold))
                                Text(mode.shortTitle(for: language))
                                    .font(NieNieTypography.caption)
                                    .fontWeight(.semibold)
                            }
                            .frame(maxWidth: .infinity, minHeight: 38)
                            .foregroundStyle(isSelected ? palette.accentGoldInk : palette.inkPrimary)
                            .background(
                                Capsule().fill(isSelected ? palette.accentGold : palette.surfaceElevated)
                            )
                        }
                        .buttonStyle(NieNieGoldPillButtonStyle())
                        .accessibilityIdentifier("settings.theme.\(mode.rawValue)")
                    }
                }

                NieNieHairlineDivider()

                Button {
                    viewModel.setLanguage(viewModel.language.toggled)
                } label: {
                    HStack {
                        Text(NieNieL10n.Settings.language(language))
                            .font(NieNieTypography.bodyMedium)
                            .foregroundStyle(palette.inkPrimary)
                        Spacer()
                        Text(viewModel.language.displayName)
                            .font(NieNieTypography.caption)
                            .foregroundStyle(palette.accentGoldText)
                        Image(systemName: "arrow.left.arrow.right")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(palette.accentGoldText)
                    }
                    .frame(minHeight: 36)
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("settings.lang.toggle")
            }
        }
    }
}

private struct SettingsLinksAndDataCard: View {
    @ObservedObject var viewModel: NieNieViewModel
    @Binding var showResetConfirmation: Bool

    @Environment(\.nieniePalette) private var palette
    @Environment(\.nienieLanguage) private var language

    private var unlockedAchievementsCount: Int {
        viewModel.achievements.filter { $0.isUnlocked }.count
    }

    var body: some View {
        NieNieStudioCard(cornerRadius: 16, padding: 14) {
            VStack(spacing: 11) {
                Button {
                    viewModel.presentSheet(.achievements)
                } label: {
                    HStack {
                        Label(NieNieL10n.Achievements.title(language), systemImage: "trophy.fill")
                            .font(NieNieTypography.bodyMedium)
                            .foregroundStyle(palette.inkPrimary)
                        Spacer()
                        Text("\(unlockedAchievementsCount)/\(max(16, viewModel.achievements.count))")
                            .nienieMeterReadout(size: .secondary, color: palette.accentGoldText)
                        Image(systemName: "chevron.right")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(palette.inkMuted)
                    }
                    .frame(minHeight: 36)
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("settings.achievements.open")

                NieNieHairlineDivider()

                Button {
                    viewModel.presentSheet(.changelog)
                } label: {
                    HStack {
                        Label(NieNieL10n.Settings.changelogButton(language), systemImage: "clock.arrow.circlepath")
                            .font(NieNieTypography.bodyMedium)
                            .foregroundStyle(palette.inkPrimary)
                        Spacer()
                        Text("v\(viewModel.changelog.first?.version ?? "2.92")")
                            .nienieMeterReadout(size: .secondary, color: palette.inkMuted)
                        Image(systemName: "chevron.right")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(palette.inkMuted)
                    }
                    .frame(minHeight: 36)
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("settings.changelog.open")

                NieNieHairlineDivider()

                Button {
                    Task {
                        await viewModel.restorePurchases()
                    }
                } label: {
                    HStack {
                        Label(NieNieL10n.IAP.restorePurchases(language), systemImage: "arrow.clockwise.circle")
                            .font(NieNieTypography.bodyMedium)
                            .foregroundStyle(palette.accentGoldText)
                        Spacer()
                    }
                    .frame(minHeight: 36)
                }
                .buttonStyle(.plain)
                .disabled(viewModel.isStoreBusy)

                NieNieHairlineDivider()

                Button {
                    showResetConfirmation = true
                } label: {
                    HStack {
                        Label(NieNieL10n.Settings.resetProgress(language), systemImage: "trash")
                            .font(NieNieTypography.bodyMedium)
                            .foregroundStyle(palette.rubyCoral)
                        Spacer()
                    }
                    .frame(minHeight: 36)
                }
                .buttonStyle(.plain)

                NieNieHairlineDivider()

                HStack(spacing: 6) {
                    Image(systemName: "hand.raised.fill")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(palette.mintJadeText)
                    Text(NieNieL10n.Settings.privacyBadge(language))
                        .font(NieNieTypography.caption)
                        .foregroundStyle(palette.inkMuted)
                    Spacer()
                }
            }
        }
    }
}

// MARK: - 5. Crush Summary Sheet

public struct CrushSummarySheet: View {
    @ObservedObject var viewModel: NieNieViewModel
    @Environment(\.nieniePalette) private var palette
    @Environment(\.nienieLanguage) private var language

    private var isZH: Bool { language.isChinese }

    private var activeRecord: CompletedCrushRecord {
        if let latest = viewModel.latestRecord {
            return latest
        }
        return CompletedCrushRecord(
            specimenID: viewModel.selectedSpecimen.id,
            toolRawValue: viewModel.activeTool.rawValue,
            studioRawValue: viewModel.studio.rawValue,
            tingleScore: max(viewModel.session.tingleScore, 84),
            comboPeak: max(viewModel.session.comboCount, 1),
            crackCount: max(viewModel.session.crackCount, 1),
            slicesCompleted: viewModel.session.slicesCompleted,
            durationSeconds: max(viewModel.session.elapsedSeconds, 4.0)
        )
    }

    private var specimen: ASMRSpecimen {
        NieNieCatalog.resolvedSpecimen(id: activeRecord.specimenID)
    }

    public var body: some View {
        NieNieSheetScaffold(
            title: NieNieL10n.HUD.complete(language),
            rootIdentifier: "sheet.summary.root",
            onClose: { viewModel.dismissSheet() }
        ) {
            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 14) {
                    // Tingle Score Medallion Card
                    NieNieStudioCard(cornerRadius: 20, padding: 18, borderColor: palette.goldHairline) {
                        VStack(spacing: 14) {
                            HStack(spacing: 8) {
                                NieNieSpecimenOrb(
                                    primaryHex: specimen.primaryHex,
                                    innerHex: specimen.innerHex,
                                    size: 26
                                )
                                Text(specimen.name(isChinese: isZH))
                                    .font(NieNieTypography.specimenTitle)
                                    .foregroundStyle(palette.inkPrimary)
                            }

                            ZStack {
                                Circle()
                                    .stroke(palette.surfaceSubtle, lineWidth: 9)
                                    .frame(width: 122, height: 122)

                                Circle()
                                    .trim(from: 0, to: CGFloat(activeRecord.tingleScore) / 100.0)
                                    .stroke(
                                        palette.accentGold,
                                        style: StrokeStyle(lineWidth: 9, lineCap: .round)
                                    )
                                    .rotationEffect(.degrees(-90))
                                    .frame(width: 122, height: 122)

                                VStack(spacing: 2) {
                                    Text(TactilePhysicsEngine.formatScore(activeRecord.tingleScore))
                                        .nienieMeterReadout(size: .hero, color: palette.inkPrimary)
                                    Text(NieNieL10n.Export.tingleScoreLabel(language))
                                        .font(NieNieTypography.microLabel)
                                        .foregroundStyle(palette.accentGoldText)
                                }
                            }

                            HStack(spacing: 6) {
                                ForEach(Array(specimen.asmrNotes(isChinese: isZH).prefix(3)), id: \.self) { note in
                                    NieNieCategoryBadge(note, tint: palette.frostCyanText)
                                }
                            }
                        }
                        .frame(maxWidth: .infinity)
                    }

                    // 4-Metric Telemetry Breakdown
                    LazyVGrid(
                        columns: [
                            GridItem(.flexible(), spacing: 10),
                            GridItem(.flexible(), spacing: 10)
                        ],
                        spacing: 10
                    ) {
                        summaryMetricTile(
                            label: NieNieL10n.Export.comboPeakLabel(language),
                            value: "×\(activeRecord.comboPeak)",
                            icon: "bolt.fill"
                        )
                        summaryMetricTile(
                            label: NieNieL10n.Export.cracksLabel(language),
                            value: "\(activeRecord.crackCount) / \(activeRecord.slicesCompleted)",
                            icon: "sparkles"
                        )
                        summaryMetricTile(
                            label: NieNieL10n.Export.durationLabel(language),
                            value: TactilePhysicsEngine.formatDuration(activeRecord.durationSeconds),
                            icon: "timer"
                        )
                        summaryMetricTile(
                            label: NieNieL10n.Export.studioLabel(language),
                            value: activeRecord.studio.title(isChinese: isZH),
                            icon: activeRecord.studio.systemImage
                        )
                    }

                    // Primary Share 1080x1350 ASMR Card CTA
                    NieNieGoldPill(
                        isZH ? "生成 1080×1350 声学海报卡" : "Share 1080×1350 ASMR Card",
                        systemImage: "photo.artframe",
                        variant: .primary,
                        fullWidth: true
                    ) {
                        viewModel.presentSheet(.exportCard)
                    }
                    .accessibilityIdentifier("summary.export.button")

                    NieNieGoldPill(
                        NieNieL10n.Brand.playAgain(language),
                        systemImage: "arrow.clockwise",
                        variant: .secondary,
                        fullWidth: true
                    ) {
                        viewModel.resetCurrentSpecimen()
                        viewModel.dismissSheet()
                    }
                    .accessibilityIdentifier("summary.fresh.button")
                }
                .padding(.horizontal, 16)
                .padding(.top, 10)
                .padding(.bottom, 20)
            }
        }
    }

    private func summaryMetricTile(label: String, value: String, icon: String) -> some View {
        NieNieStudioCard(cornerRadius: 14, padding: 12) {
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 5) {
                    Image(systemName: icon)
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(palette.accentGoldText)
                    Text(label)
                        .font(NieNieTypography.microLabel)
                        .foregroundStyle(palette.inkMuted)
                }
                Text(value)
                    .nienieMeterReadout(size: .primary, color: palette.inkPrimary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

// MARK: - 6. 1080x1350 Export Monograph Card Sheet

public struct ExportCardSheet: View {
    @ObservedObject var viewModel: NieNieViewModel
    @Environment(\.nieniePalette) private var palette
    @Environment(\.nienieLanguage) private var language

    @State private var cardIsDark: Bool = true
    @State private var hasSyncedInitialTheme: Bool = false
    @State private var previewImage: UIImage?
    @State private var renderedPNGData: Data?

    private var isZH: Bool { language.isChinese }

    private var record: CompletedCrushRecord {
        if let latest = viewModel.latestRecord {
            return latest
        }
        return CompletedCrushRecord(
            specimenID: viewModel.selectedSpecimen.id,
            toolRawValue: viewModel.activeTool.rawValue,
            studioRawValue: viewModel.studio.rawValue,
            tingleScore: max(viewModel.session.tingleScore, 88),
            comboPeak: max(viewModel.session.comboCount, 8),
            crackCount: max(viewModel.session.crackCount, 4),
            slicesCompleted: viewModel.session.slicesCompleted,
            durationSeconds: max(viewModel.session.elapsedSeconds, 12.0)
        )
    }

    private var specimen: ASMRSpecimen {
        NieNieCatalog.resolvedSpecimen(id: record.specimenID)
    }

    private var currentStereoBalance: Double {
        let activePan = viewModel.spectrum.activePan
        let rawPan = abs(activePan) > 0.001 ? activePan : viewModel.session.lastFingerX
        return rawPan.isFinite ? min(1.0, max(-1.0, rawPan)) : 0.0
    }

    public var body: some View {
        NieNieSheetScaffold(
            title: NieNieL10n.Export.title(language),
            rootIdentifier: "sheet.export.root",
            onClose: { viewModel.dismissSheet() }
        ) {
            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 14) {
                    // Dark / Light Poster Card Switch
                    HStack(spacing: 8) {
                        cardThemeButton(
                            title: isZH ? "黑曜暗夜卡" : "Obsidian Dark",
                            dark: true
                        )
                        cardThemeButton(
                            title: isZH ? "卡拉拉浅色卡" : "Carrara Light",
                            dark: false
                        )
                    }
                    .accessibilityElement(children: .contain)
                    .accessibilityIdentifier("export.theme.toggle")

                    // Live 1080x1350 Monograph Card Preview
                    ZStack {
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .fill(palette.card)
                            .aspectRatio(4.0 / 5.0, contentMode: .fit)

                        if let image = previewImage {
                            Image(uiImage: image)
                                .resizable()
                                .scaledToFit()
                                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                                .overlay {
                                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                                        .strokeBorder(palette.goldHairline, lineWidth: 0.9)
                                }
                                .shadow(color: palette.softShadow, radius: 14, x: 0, y: 6)
                        } else {
                            ProgressView()
                        }
                    }
                    .frame(maxWidth: 360)

                    // ShareLink 1080x1350 PNG
                    if let pngData = renderedPNGData {
                        let pngItem = NieNieMonographPNGItem(
                            data: pngData,
                            filename: "NieNie-\(specimen.id)-\(record.tingleScore).png"
                        )
                        ShareLink(
                            item: pngItem,
                            preview: SharePreview(
                                specimen.name(isChinese: isZH),
                                image: Image(systemName: "photo.artframe")
                            )
                        ) {
                            HStack(spacing: 7) {
                                Image(systemName: "square.and.arrow.up")
                                    .font(.system(size: 14, weight: .semibold))
                                Text(NieNieL10n.Export.shareCard(language))
                                    .font(NieNieTypography.buttonLabel)
                            }
                            .frame(maxWidth: .infinity, minHeight: 46)
                            .foregroundStyle(palette.accentGoldInk)
                            .background(Capsule().fill(palette.accentGold))
                        }
                        .accessibilityIdentifier("export.png.button")
                    }

                    // ShareLink Markdown Journal
                    ShareLink(
                        item: NieNieCardRenderer.renderSingleSessionMarkdown(
                            record: record,
                            specimen: specimen,
                            language: viewModel.language,
                            eqPreset: viewModel.eqPreset
                        )
                    ) {
                        HStack(spacing: 7) {
                            Image(systemName: "doc.text")
                                .font(.system(size: 14, weight: .semibold))
                            Text(NieNieL10n.Export.shareMarkdown(language))
                                .font(NieNieTypography.buttonLabel)
                        }
                        .frame(maxWidth: .infinity, minHeight: 46)
                        .foregroundStyle(palette.inkPrimary)
                        .background(Capsule().fill(palette.surfaceElevated))
                        .overlay(Capsule().strokeBorder(palette.goldHairline, lineWidth: 0.85))
                    }
                    .accessibilityIdentifier("export.markdown.button")

                    Text(NieNieL10n.Export.subtitle(language))
                        .font(NieNieTypography.caption)
                        .foregroundStyle(palette.inkMuted)
                }
                .padding(.horizontal, 16)
                .padding(.top, 10)
                .padding(.bottom, 22)
            }
        }
        .onAppear {
            if hasSyncedInitialTheme == false {
                cardIsDark = palette.isDark
                hasSyncedInitialTheme = true
            }
            refreshRenderedCard()
        }
        .onChange(of: cardIsDark) { _, _ in
            refreshRenderedCard()
        }
        .onChange(of: viewModel.latestRecord?.id) { _, _ in
            refreshRenderedCard()
        }
        .onChange(of: viewModel.eqPreset) { _, _ in
            refreshRenderedCard()
        }
    }

    private func cardThemeButton(title: String, dark: Bool) -> some View {
        let isSelected = cardIsDark == dark
        return Button {
            cardIsDark = dark
        } label: {
            Text(title)
                .font(NieNieTypography.caption)
                .fontWeight(.semibold)
                .frame(maxWidth: .infinity, minHeight: 38)
                .foregroundStyle(isSelected ? palette.accentGoldInk : palette.inkPrimary)
                .background(
                    Capsule().fill(isSelected ? palette.accentGold : palette.surfaceElevated)
                )
        }
        .buttonStyle(NieNieGoldPillButtonStyle())
    }

    private func refreshRenderedCard() {
        let currentRecord = record
        let currentSpecimen = specimen
        let balance = currentStereoBalance
        renderedPNGData = NieNieCardRenderer.renderSessionCardPNG(
            record: currentRecord,
            specimen: currentSpecimen,
            language: viewModel.language,
            isDarkTheme: cardIsDark,
            eqPreset: viewModel.eqPreset,
            stereoBalance: balance
        )
        previewImage = NieNieCardRenderer.renderSessionCardImage(
            record: currentRecord,
            specimen: currentSpecimen,
            language: viewModel.language,
            isDarkTheme: cardIsDark,
            eqPreset: viewModel.eqPreset,
            stereoBalance: balance
        )
    }
}

// MARK: - 7. History Jar Sheet

public struct HistoryJarSheet: View {
    @ObservedObject var viewModel: NieNieViewModel
    @Environment(\.nieniePalette) private var palette
    @Environment(\.nienieLanguage) private var language

    private var isZH: Bool { language.isChinese }

    public var body: some View {
        NieNieSheetScaffold(
            title: NieNieL10n.Vault.collectionTitle(language),
            rootIdentifier: "sheet.jar.root",
            onClose: { viewModel.dismissSheet() }
        ) {
            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 14) {
                    // Summary Stats Header
                    NieNieStudioCard(cornerRadius: 18, padding: 14, borderColor: palette.goldHairline) {
                        HStack(spacing: 10) {
                            jarStat(
                                title: NieNieL10n.Vault.totalCrushed(language),
                                value: "\(viewModel.totalCrushes)"
                            )
                            jarStat(
                                title: NieNieL10n.Vault.bestCombo(language),
                                value: "×\(viewModel.bestComboEver)"
                            )
                            jarStat(
                                title: isZH ? "连续天数" : "Streak",
                                value: "\(viewModel.streakDays)d"
                            )
                            jarStat(
                                title: isZH ? "已解锁" : "Vault",
                                value: "\(viewModel.unlockedCount)/\(NieNieCatalog.specimens.count)"
                            )
                        }
                    }

                    // Full Markdown Sound Journal ShareLink
                    ShareLink(item: viewModel.exportJournalMarkdown()) {
                        HStack(spacing: 7) {
                            Image(systemName: "book.pages")
                                .font(.system(size: 14, weight: .semibold))
                            Text(
                                isZH ? "导出完整 Markdown 声学日志" : "Export Full Markdown Sound Journal"
                            )
                            .font(NieNieTypography.hudPill)
                        }
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .foregroundStyle(palette.accentGoldText)
                        .background(Capsule().fill(palette.surfaceElevated))
                        .overlay(Capsule().strokeBorder(palette.goldHairline, lineWidth: 0.85))
                    }
                    .accessibilityIdentifier("jar.export.markdown")

                    if viewModel.crushRecords.isEmpty {
                        NieNieStudioCard(cornerRadius: 16, padding: 20) {
                            VStack(spacing: 8) {
                                Image(systemName: "archivebox")
                                    .font(.system(size: 28, weight: .medium))
                                    .foregroundStyle(palette.inkMuted)
                                Text(NieNieL10n.Vault.noSessionsYet(language))
                                    .font(NieNieTypography.body)
                                    .foregroundStyle(palette.inkSecondary)
                                    .multilineTextAlignment(.center)
                            }
                            .frame(maxWidth: .infinity)
                        }
                    } else {
                        LazyVStack(spacing: 10) {
                            ForEach(viewModel.crushRecords) { record in
                                HistoryJarRecordRow(
                                    record: record,
                                    viewModel: viewModel
                                )
                            }
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 10)
                .padding(.bottom, 22)
            }
        }
    }

    private func jarStat(title: String, value: String) -> some View {
        VStack(spacing: 3) {
            Text(value)
                .nienieMeterReadout(size: .primary, color: palette.inkPrimary)
            Text(title)
                .font(NieNieTypography.microLabel)
                .foregroundStyle(palette.inkMuted)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity)
    }
}

private struct HistoryJarRecordRow: View {
    let record: CompletedCrushRecord
    @ObservedObject var viewModel: NieNieViewModel

    @Environment(\.nieniePalette) private var palette
    @Environment(\.nienieLanguage) private var language

    private var isZH: Bool { language.isChinese }
    private var specimen: ASMRSpecimen { NieNieCatalog.resolvedSpecimen(id: record.specimenID) }

    var body: some View {
        NieNieStudioCard(
            cornerRadius: 15,
            padding: 12,
            borderColor: record.isPinnedFavorite ? palette.goldHairline : palette.hairline
        ) {
            HStack(spacing: 11) {
                Button {
                    viewModel.inspectRecord(record)
                } label: {
                    HStack(spacing: 11) {
                        NieNieSpecimenOrb(
                            primaryHex: specimen.primaryHex,
                            innerHex: specimen.innerHex,
                            size: 36
                        )

                        VStack(alignment: .leading, spacing: 3) {
                            Text(specimen.name(isChinese: isZH))
                                .font(NieNieTypography.bodyMedium)
                                .foregroundStyle(palette.inkPrimary)
                                .lineLimit(1)

                            HStack(spacing: 6) {
                                Text(record.tool.shortTitle(isChinese: isZH))
                                    .font(NieNieTypography.microLabel)
                                    .foregroundStyle(palette.accentGoldText)
                                Text("·")
                                    .foregroundStyle(palette.inkMuted)
                                Text(record.studio.title(isChinese: isZH))
                                    .font(NieNieTypography.microLabel)
                                    .foregroundStyle(palette.inkSecondary)
                                    .lineLimit(1)
                            }
                        }

                        Spacer(minLength: 4)

                        VStack(alignment: .trailing, spacing: 2) {
                            Text("\(record.tingleScore)")
                                .nienieMeterReadout(size: .primary, color: palette.accentGoldText)
                            Text("×\(record.comboPeak)")
                                .nienieMeterReadout(size: .unit, color: palette.inkMuted)
                        }
                    }
                }
                .buttonStyle(.plain)

                Button {
                    viewModel.togglePinRecord(id: record.id)
                } label: {
                    Image(systemName: record.isPinnedFavorite ? "star.fill" : "star")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(record.isPinnedFavorite ? palette.accentGold : palette.inkMuted)
                        .frame(width: 32, height: 32)
                }
                .buttonStyle(.plain)

                Button {
                    viewModel.deleteRecord(id: record.id)
                } label: {
                    Image(systemName: "trash")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(palette.inkMuted)
                        .frame(width: 30, height: 32)
                }
                .buttonStyle(.plain)
            }
        }
    }
}

// MARK: - 8. Achievements Sheet (All 16 ASMR Milestones)

public struct AchievementsSheet: View {
    @ObservedObject var viewModel: NieNieViewModel
    @Environment(\.nieniePalette) private var palette
    @Environment(\.nienieLanguage) private var language

    private var isZH: Bool { language.isChinese }

    private var items: [NieNieAchievementProgress] {
        if viewModel.achievements.isEmpty == false {
            return viewModel.achievements
        }
        return NieNieAchievement.allCases.map { NieNieAchievementProgress(achievement: $0) }
    }

    private var unlockedCount: Int {
        items.filter { $0.isUnlocked }.count
    }

    public var body: some View {
        NieNieSheetScaffold(
            title: NieNieL10n.Achievements.title(language),
            rootIdentifier: "sheet.achievements.root",
            onClose: { viewModel.dismissSheet() }
        ) {
            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 12) {
                    NieNieStudioCard(cornerRadius: 18, padding: 14, borderColor: palette.goldHairline) {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text(NieNieL10n.Achievements.subtitle(language))
                                    .font(NieNieTypography.bodyMedium)
                                    .foregroundStyle(palette.inkPrimary)
                                Spacer()
                                Text(
                                    NieNieL10n.Achievements.unlockedCount(
                                        unlockedCount,
                                        items.count,
                                        language
                                    )
                                )
                                .nienieMeterReadout(size: .secondary, color: palette.accentGoldText)
                            }

                            GeometryReader { proxy in
                                let width = max(1, proxy.size.width)
                                let frac = CGFloat(unlockedCount) / CGFloat(max(1, items.count))
                                ZStack(alignment: .leading) {
                                    Capsule().fill(palette.surfaceSubtle)
                                    Capsule()
                                        .fill(palette.accentGold)
                                        .frame(width: max(6, width * frac))
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .frame(height: 6)
                        }
                    }

                    LazyVStack(spacing: 10) {
                        ForEach(items) { item in
                            AchievementMilestoneRow(item: item, palette: palette, isZH: isZH)
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 10)
                .padding(.bottom, 22)
            }
        }
    }
}

private struct AchievementMilestoneRow: View {
    let item: NieNieAchievementProgress
    let palette: NieNiePalette
    let isZH: Bool

    var body: some View {
        NieNieStudioCard(
            cornerRadius: 15,
            padding: 13,
            borderColor: item.isUnlocked ? palette.goldHairline : palette.hairline
        ) {
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(
                            item.isUnlocked
                                ? palette.accentGold
                                : palette.surfaceElevated
                        )
                        .frame(width: 40, height: 40)

                    Image(systemName: item.achievement.systemImage)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(
                            item.isUnlocked
                                ? palette.accentGoldInk
                                : palette.inkMuted
                        )
                }

                VStack(alignment: .leading, spacing: 5) {
                    HStack {
                        Text(item.achievement.title(isChinese: isZH))
                            .font(NieNieTypography.bodyMedium)
                            .foregroundStyle(palette.inkPrimary)
                        Spacer()
                        Text("\(min(item.currentValue, item.targetValue))/\(item.targetValue)")
                            .nienieMeterReadout(
                                size: .unit,
                                color: item.isUnlocked ? palette.mintJadeText : palette.inkMuted
                            )
                    }

                    Text(item.achievement.subtitle(isChinese: isZH))
                        .font(NieNieTypography.caption)
                        .foregroundStyle(palette.inkSecondary)

                    GeometryReader { proxy in
                        let width = max(1, proxy.size.width)
                        ZStack(alignment: .leading) {
                            Capsule().fill(palette.surfaceSubtle)
                            Capsule()
                                .fill(item.isUnlocked ? palette.mintJade : palette.accentGold)
                                .frame(width: max(4, width * CGFloat(item.progressFraction)))
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 5)
                }
            }
        }
    }
}

// MARK: - 9. Changelog / RSI Evolution Log Sheet

public struct ChangelogSheet: View {
    @ObservedObject var viewModel: NieNieViewModel
    @Environment(\.nieniePalette) private var palette
    @Environment(\.nienieLanguage) private var language

    private var isZH: Bool { language.isChinese }

    private var entries: [NieNieChangelogEntry] {
        viewModel.changelog.isEmpty ? NieNieCatalog.defaultChangelog() : viewModel.changelog
    }

    public var body: some View {
        NieNieSheetScaffold(
            title: NieNieL10n.Changelog.title(language),
            rootIdentifier: "sheet.changelog.root",
            onClose: { viewModel.dismissSheet() }
        ) {
            ScrollView(.vertical, showsIndicators: false) {
                VStack(alignment: .leading, spacing: 14) {
                    Text(NieNieL10n.Changelog.subtitle(language))
                        .font(NieNieTypography.caption)
                        .foregroundStyle(palette.inkSecondary)

                    ForEach(entries) { entry in
                        NieNieStudioCard(cornerRadius: 16, padding: 14, borderColor: palette.goldHairline) {
                            VStack(alignment: .leading, spacing: 10) {
                                HStack {
                                    NieNieCategoryBadge(
                                        "v\(entry.version)",
                                        tint: palette.accentGoldText
                                    )
                                    Spacer()
                                    Text(entry.releaseDateISO)
                                        .nienieMeterReadout(size: .unit, color: palette.inkMuted)
                                }

                                Text(entry.headline(isChinese: isZH))
                                    .font(NieNieTypography.sectionSerif)
                                    .foregroundStyle(palette.inkPrimary)

                                NieNieHairlineDivider()

                                VStack(alignment: .leading, spacing: 7) {
                                    ForEach(entry.highlights(isChinese: isZH), id: \.self) { bullet in
                                        HStack(alignment: .top, spacing: 8) {
                                            Circle()
                                                .fill(palette.accentGold)
                                                .frame(width: 5, height: 5)
                                                .padding(.top, 6)
                                            Text(bullet)
                                                .font(NieNieTypography.caption)
                                                .foregroundStyle(palette.inkSecondary)
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 10)
                .padding(.bottom, 22)
            }
        }
    }
}
