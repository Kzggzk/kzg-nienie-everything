import CoreGraphics
import Foundation
import SwiftUI
import UIKit
import UniformTypeIdentifiers

// MARK: - Transferable PNG Deliverable

/// Transferable 1080×1350 ASMR Monograph PNG wrapper for SwiftUI `ShareLink` and system share sheets.
public struct NieNieMonographPNGItem: Transferable, Sendable {
    public let data: Data
    public let filename: String

    public init(data: Data, filename: String) {
        self.data = data
        self.filename = filename
    }

    public static var transferRepresentation: some TransferRepresentation {
        DataRepresentation(exportedContentType: .png) { item in
            item.data
        }
        .suggestedFileName { item in
            let trimmed = item.filename.trimmingCharacters(in: .whitespacesAndNewlines)
            let base = trimmed.isEmpty ? "nienie_monograph" : trimmed
            return base.lowercased().hasSuffix(".png") ? base : "\(base).png"
        }
    }
}

// MARK: - Publication-Grade 1080×1350 ASMR Session Monograph & Markdown Renderer

public enum NieNieCardRenderer {
    public static let cardSize = CGSize(width: 1080.0, height: 1350.0)

    // MARK: - Public Image & PNG API

    @MainActor
    public static func renderSessionCardPNG(
        record: CompletedCrushRecord,
        specimen: ASMRSpecimen,
        language: NieNieLanguage,
        isDarkTheme: Bool,
        eqPreset: BinauralEQPreset = .standardMacro,
        stereoBalance: Double = 0.0
    ) -> Data? {
        guard let image = renderSessionCardImage(
            record: record,
            specimen: specimen,
            language: language,
            isDarkTheme: isDarkTheme,
            eqPreset: eqPreset,
            stereoBalance: stereoBalance
        ) else {
            return nil
        }
        return image.pngData()
    }

    @MainActor
    public static func renderSessionCardImage(
        record: CompletedCrushRecord,
        specimen: ASMRSpecimen,
        language: NieNieLanguage,
        isDarkTheme: Bool,
        eqPreset: BinauralEQPreset = .standardMacro,
        stereoBalance: Double = 0.0
    ) -> UIImage? {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1.0
        format.opaque = true
        format.preferredRange = .standard

        let colors = MonographPalette(isDark: isDarkTheme)
        let isZH = language.isChinese
        let clampedBalance = stereoBalance.isFinite ? min(1.0, max(-1.0, stereoBalance)) : 0.0

        let renderer = UIGraphicsImageRenderer(size: cardSize, format: format)
        return renderer.image { rendererContext in
            let ctx = rendererContext.cgContext
            drawPaperBackdrop(in: ctx, colors: colors, specimen: specimen)
            drawMuseumFrameAndFiligree(in: ctx, colors: colors)
            drawMasthead(in: ctx, colors: colors, record: record, specimen: specimen, isZH: isZH)
            drawSpecimenHeader(in: ctx, colors: colors, specimen: specimen, isZH: isZH)
            drawTingleMedallion(in: ctx, colors: colors, record: record, language: language)
            drawAcousticWaveformPanel(
                in: ctx,
                colors: colors,
                record: record,
                specimen: specimen,
                language: language,
                isZH: isZH,
                eqPreset: eqPreset
            )
            drawTelemetryGrid(in: ctx, colors: colors, record: record, language: language, isZH: isZH)
            drawBinauralBalanceAndEQStrip(
                in: ctx,
                colors: colors,
                language: language,
                isZH: isZH,
                eqPreset: eqPreset,
                stereoBalance: clampedBalance
            )
            drawAcousticNotesAndPhysicalDNA(in: ctx, colors: colors, specimen: specimen, isZH: isZH)
            drawProvenanceAndStudioSeal(in: ctx, colors: colors, record: record, language: language, isZH: isZH)
        }
    }

    // MARK: - Public Markdown Journal API

    public static func renderSingleSessionMarkdown(
        record: CompletedCrushRecord,
        specimen: ASMRSpecimen,
        language: NieNieLanguage,
        eqPreset: BinauralEQPreset = .standardMacro
    ) -> String {
        let isZH = language.isChinese
        let isoTimestamp = formatISO8601(record.createdAt)
        let displayTimestamp = formatDisplayDateTime(record.createdAt, isZH: isZH)
        let primaryTitle = specimen.name(isChinese: isZH)
        let secondaryTitle = specimen.name(isChinese: isZH == false)
        let familyTitle = specimen.family.title(isChinese: isZH)
        let toolTitle = record.tool.title(isChinese: isZH)
        let studioTitle = record.studio.title(isChinese: isZH)
        let profileTitle = specimen.acousticProfile.title(isChinese: isZH)
        let eqTitle = eqPreset.title(isChinese: isZH)
        let frequencyBand = specimen.acousticProfile.dominantFrequencyBandLabel
        let durationLabel = formatDuration(record.durationSeconds, isZH: isZH)
        let notes = normalizedNotes(for: specimen, isZH: isZH)

        var lines: [String] = []
        lines.append("---")
        lines.append("app: \"NieNie Everything\"")
        lines.append("type: \"asmr_session_monograph\"")
        lines.append("title: \"\(yamlEscaped("\(primaryTitle) · \(secondaryTitle)"))\"")
        lines.append("specimen_id: \"\(yamlEscaped(specimen.id))\"")
        lines.append("specimen: \"\(yamlEscaped(primaryTitle))\"")
        lines.append("family: \"\(yamlEscaped(specimen.family.rawValue))\"")
        lines.append("tier: \"\(specimen.isFree ? "free" : "vault")\"")
        lines.append("acoustic_profile: \"\(yamlEscaped(specimen.acousticProfile.rawValue))\"")
        lines.append("eq_preset: \"\(yamlEscaped(eqPreset.rawValue))\"")
        lines.append("frequency_band: \"\(yamlEscaped(frequencyBand))\"")
        lines.append("tool: \"\(yamlEscaped(record.tool.rawValue))\"")
        lines.append("studio: \"\(yamlEscaped(record.studio.rawValue))\"")
        lines.append("tingle_score: \(record.tingleScore)")
        lines.append("combo_peak: \(record.comboPeak)")
        lines.append("cracks: \(record.crackCount)")
        lines.append("slices: \(record.slicesCompleted)")
        lines.append("duration_seconds: \(String(format: "%.1f", record.durationSeconds))")
        lines.append("favorite: \(record.isPinnedFavorite ? "true" : "false")")
        lines.append("recorded_at: \"\(isoTimestamp)\"")
        lines.append("tags: [nienie, asmr, \(specimen.family.rawValue), \(specimen.acousticProfile.rawValue), \(eqPreset.rawValue)]")
        lines.append("---")
        lines.append("")
        lines.append("# \(primaryTitle) · \(secondaryTitle)")
        lines.append("")
        lines.append("> \(specimen.subtitle(isChinese: isZH))")
        lines.append("")

        if isZH {
            lines.append("## 声学遥测纪要")
            lines.append("")
            lines.append("| 指标 | 数值 |")
            lines.append("| :--- | :--- |")
            lines.append("| 颅内评分 | **\(record.tingleScore) / 100** |")
            lines.append("| 峰值连击 | \(record.comboPeak)× |")
            lines.append("| 碎裂 / 切片 | \(record.crackCount) 裂 · \(record.slicesCompleted) 切 |")
            lines.append("| 解压时长 | \(durationLabel) |")
            lines.append("| 触感工具 | \(toolTitle) |")
            lines.append("| 声学台面 | \(studioTitle) |")
            lines.append("| 材质系列 | \(familyTitle) |")
            lines.append("| 声学模型 | \(profileTitle) (`\(frequencyBand)`) |")
            lines.append("| \(NieNieL10n.Monograph.eqProfileLabel(language)) | \(eqTitle) (`\(eqPreset.rawValue)`) |")
            lines.append("| 记录时间 | \(displayTimestamp) |")
            lines.append("")
            lines.append("## 声学质地风味")
            lines.append("")
            for note in notes {
                lines.append("- \(note)")
            }
            lines.append("")
            lines.append("## 标本物理属性")
            lines.append("")
            lines.append("| 属性 | 指数 |")
            lines.append("| :--- | :---: |")
            lines.append("| 硬度 (Hardness) | \(Int((specimen.hardness * 100.0).rounded()))% |")
            lines.append("| 脆度 (Brittleness) | \(Int((specimen.brittleness * 100.0).rounded()))% |")
            lines.append("| 水润 (Wetness) | \(Int((specimen.wetness * 100.0).rounded()))% |")
            lines.append("")
            lines.append("---")
            lines.append("*由「捏捏万物 · 3D 双耳声学棚」离线生成 · 零追踪*")
        } else {
            lines.append("## Acoustic Telemetry")
            lines.append("")
            lines.append("| Metric | Value |")
            lines.append("| :--- | :--- |")
            lines.append("| Tingle Score | **\(record.tingleScore) / 100** |")
            lines.append("| Combo Peak | \(record.comboPeak)x |")
            lines.append("| Cracks / Slices | \(record.crackCount) cracks · \(record.slicesCompleted) slices |")
            lines.append("| Duration | \(durationLabel) |")
            lines.append("| Tool Technique | \(toolTitle) |")
            lines.append("| Studio Soundstage | \(studioTitle) |")
            lines.append("| Specimen Family | \(familyTitle) |")
            lines.append("| Acoustic Model | \(profileTitle) (`\(frequencyBand)`) |")
            lines.append("| \(NieNieL10n.Monograph.eqProfileLabel(language)) | \(eqTitle) (`\(eqPreset.rawValue)`) |")
            lines.append("| Recorded At | \(displayTimestamp) |")
            lines.append("")
            lines.append("## ASMR Acoustic Notes")
            lines.append("")
            for note in notes {
                lines.append("- \(note)")
            }
            lines.append("")
            lines.append("## Physical Material DNA")
            lines.append("")
            lines.append("| Property | Index |")
            lines.append("| :--- | :---: |")
            lines.append("| Hardness | \(Int((specimen.hardness * 100.0).rounded()))% |")
            lines.append("| Brittleness | \(Int((specimen.brittleness * 100.0).rounded()))% |")
            lines.append("| Wetness | \(Int((specimen.wetness * 100.0).rounded()))% |")
            lines.append("")
            lines.append("---")
            lines.append("*Generated offline by NieNie Everything · 3D Binaural ASMR Studio*")
        }

        return lines.joined(separator: "\n") + "\n"
    }

    public static func renderJournalMarkdown(
        records: [CompletedCrushRecord],
        language: NieNieLanguage
    ) -> String {
        let isZH = language.isChinese
        let nowISO = formatISO8601(Date())

        let sorted = records.sorted { lhs, rhs in
            if lhs.createdAt != rhs.createdAt {
                return lhs.createdAt > rhs.createdAt
            }
            return lhs.id.uuidString < rhs.id.uuidString
        }

        let sessionCount = sorted.count
        let averageTingle: Int
        let bestTingle: Int
        let peakCombo: Int
        let totalCracks: Int
        let totalSlices: Int
        let totalDuration: Double
        let uniqueSpecimenCount: Int
        let pinnedRecords: [CompletedCrushRecord]

        if sorted.isEmpty {
            averageTingle = 0
            bestTingle = 0
            peakCombo = 0
            totalCracks = 0
            totalSlices = 0
            totalDuration = 0.0
            uniqueSpecimenCount = 0
            pinnedRecords = []
        } else {
            let tingleSum = sorted.reduce(0) { $0 + $1.tingleScore }
            averageTingle = Int((Double(tingleSum) / Double(sessionCount)).rounded())
            bestTingle = sorted.reduce(0) { max($0, $1.tingleScore) }
            peakCombo = sorted.reduce(0) { max($0, $1.comboPeak) }
            totalCracks = sorted.reduce(0) { $0 + $1.crackCount }
            totalSlices = sorted.reduce(0) { $0 + $1.slicesCompleted }
            totalDuration = sorted.reduce(0.0) { $0 + $1.durationSeconds }
            uniqueSpecimenCount = Set(sorted.map { $0.specimenID }).count
            pinnedRecords = sorted.filter { $0.isPinnedFavorite }
        }

        var lines: [String] = []
        lines.append("---")
        lines.append("app: \"NieNie Everything\"")
        lines.append("type: \"asmr_sound_journal\"")
        lines.append("title: \"\(isZH ? "捏捏万物 · 双耳 ASMR 解压日志" : "NieNie Everything · Binaural ASMR Sound Journal")\"")
        lines.append("session_count: \(sessionCount)")
        lines.append("unique_specimens: \(uniqueSpecimenCount)")
        lines.append("average_tingle_score: \(averageTingle)")
        lines.append("best_tingle_score: \(bestTingle)")
        lines.append("best_combo: \(peakCombo)")
        lines.append("total_cracks: \(totalCracks)")
        lines.append("total_slices: \(totalSlices)")
        lines.append("total_duration_seconds: \(String(format: "%.1f", totalDuration))")
        lines.append("exported_at: \"\(nowISO)\"")
        lines.append("tags: [nienie, asmr, journal]")
        lines.append("---")
        lines.append("")

        if isZH {
            lines.append("# 捏捏万物 · 双耳 ASMR 解压日志")
            lines.append("")
            if sorted.isEmpty {
                lines.append("> 尚无已完成的标本解压记录。完成一次 3D 捏碎、切片或爆破后，声学遥测数据将自动归档于此。")
                lines.append("")
                lines.append("---")
                lines.append("*由「捏捏万物 · 3D 双耳声学棚」离线导出*")
                return lines.joined(separator: "\n") + "\n"
            }

            lines.append("## 声学档案总览")
            lines.append("")
            lines.append("| 汇总指标 | 数值 |")
            lines.append("| :--- | :--- |")
            lines.append("| 累计解压次数 | \(sessionCount) 次 |")
            lines.append("| 体验标本种类 | \(uniqueSpecimenCount) / \(NieNieCatalog.specimens.count) |")
            lines.append("| 平均 / 最高颅内评分 | \(averageTingle) / \(bestTingle) 分 |")
            lines.append("| 历史最高连击 | \(peakCombo)× |")
            lines.append("| 累计碎裂 / 切片 | \(totalCracks) 裂 · \(totalSlices) 切 |")
            lines.append("| 累计沉浸时长 | \(formatDuration(totalDuration, isZH: true)) |")
            lines.append("")

            if pinnedRecords.isEmpty == false {
                lines.append("## 精选收藏记录")
                lines.append("")
                for fav in pinnedRecords.prefix(12) {
                    let spec = NieNieCatalog.resolvedSpecimen(id: fav.specimenID)
                    lines.append(
                        "- **\(spec.nameZH)**（\(fav.tool.titleZH) · \(fav.studio.titleZH)）— 颅内 `\(fav.tingleScore)/100`，连击 `\(fav.comboPeak)×`（\(formatDisplayDateTime(fav.createdAt, isZH: true))）"
                    )
                }
                lines.append("")
            }

            lines.append("## 完整解压明细")
            lines.append("")
            lines.append("| 时间 | 标本 | 工具 | 声学台面 | 颅内评分 | 峰值连击 | 碎裂/切片 | 时长 | 收藏 |")
            lines.append("| :--- | :--- | :--- | :--- | :---: | :---: | :---: | :---: | :---: |")
            for rec in sorted {
                let spec = NieNieCatalog.resolvedSpecimen(id: rec.specimenID)
                let dateText = formatCompactDate(rec.createdAt)
                let favMark = rec.isPinnedFavorite ? "已收藏" : "—"
                lines.append(
                    "| \(dateText) | \(markdownCell(spec.nameZH)) | \(markdownCell(rec.tool.shortTitleZH)) | \(markdownCell(rec.studio.titleZH)) | \(rec.tingleScore)/100 | \(rec.comboPeak)× | \(rec.crackCount)/\(rec.slicesCompleted) | \(formatDuration(rec.durationSeconds, isZH: true)) | \(favMark) |"
                )
            }
            lines.append("")
            lines.append("---")
            lines.append("*由「捏捏万物 · 3D 双耳声学棚」离线导出 · 零追踪*")
        } else {
            lines.append("# NieNie Everything · Binaural ASMR Sound Journal")
            lines.append("")
            if sorted.isEmpty {
                lines.append("> No completed tactile ASMR sessions recorded yet. Crush, slice, carve, or pop your first 3D specimen to archive acoustic telemetry here.")
                lines.append("")
                lines.append("---")
                lines.append("*Exported offline from NieNie Everything · 3D Binaural ASMR Studio*")
                return lines.joined(separator: "\n") + "\n"
            }

            lines.append("## Studio Overview")
            lines.append("")
            lines.append("| Summary Metric | Value |")
            lines.append("| :--- | :--- |")
            lines.append("| Completed Sessions | \(sessionCount) |")
            lines.append("| Unique Specimens Explored | \(uniqueSpecimenCount) / \(NieNieCatalog.specimens.count) |")
            lines.append("| Average / Peak Tingle Score | \(averageTingle) / \(bestTingle) |")
            lines.append("| All-Time Combo Peak | \(peakCombo)x |")
            lines.append("| Total Cracks / Slices | \(totalCracks) cracks · \(totalSlices) slices |")
            lines.append("| Total Listening Duration | \(formatDuration(totalDuration, isZH: false)) |")
            lines.append("")

            if pinnedRecords.isEmpty == false {
                lines.append("## Pinned Favorites")
                lines.append("")
                for fav in pinnedRecords.prefix(12) {
                    let spec = NieNieCatalog.resolvedSpecimen(id: fav.specimenID)
                    lines.append(
                        "- **\(spec.nameEN)** (\(fav.tool.titleEN) · \(fav.studio.titleEN)) — Tingle `\(fav.tingleScore)/100`, Combo `\(fav.comboPeak)x` (\(formatDisplayDateTime(fav.createdAt, isZH: false)))"
                    )
                }
                lines.append("")
            }

            lines.append("## Session Archive")
            lines.append("")
            lines.append("| Date | Specimen | Tool | Studio | Tingle | Combo | Cracks/Slices | Duration | Pinned |")
            lines.append("| :--- | :--- | :--- | :--- | :---: | :---: | :---: | :---: | :---: |")
            for rec in sorted {
                let spec = NieNieCatalog.resolvedSpecimen(id: rec.specimenID)
                let dateText = formatCompactDate(rec.createdAt)
                let favMark = rec.isPinnedFavorite ? "Pinned" : "-"
                lines.append(
                    "| \(dateText) | \(markdownCell(spec.nameEN)) | \(markdownCell(rec.tool.shortTitleEN)) | \(markdownCell(rec.studio.titleEN)) | \(rec.tingleScore)/100 | \(rec.comboPeak)x | \(rec.crackCount)/\(rec.slicesCompleted) | \(formatDuration(rec.durationSeconds, isZH: false)) | \(favMark) |"
                )
            }
            lines.append("")
            lines.append("---")
            lines.append("*Exported offline from NieNie Everything · 3D Binaural ASMR Studio*")
        }

        return lines.joined(separator: "\n") + "\n"
    }

    // MARK: - CoreGraphics Monograph Drawing Layers

    @MainActor
    private static func drawPaperBackdrop(
        in ctx: CGContext,
        colors: MonographPalette,
        specimen: ASMRSpecimen
    ) {
        let bounds = CGRect(origin: .zero, size: cardSize)
        ctx.setFillColor(colors.canvas.cgColor)
        ctx.fill(bounds)

        // Subtle gallery vignette / top-left key light wash
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        let specimenTint = uiColor(hex: specimen.primaryHex, alpha: colors.isDark ? 0.11 : 0.08)
        let ambientMid = uiColor(hex: specimen.innerHex, alpha: colors.isDark ? 0.04 : 0.03)
        let clearTint = colors.canvas.withAlphaComponent(0.0)

        if let glowGradient = CGGradient(
            colorsSpace: colorSpace,
            colors: [specimenTint.cgColor, ambientMid.cgColor, clearTint.cgColor] as CFArray,
            locations: [0.0, 0.45, 1.0]
        ) {
            ctx.drawRadialGradient(
                glowGradient,
                startCenter: CGPoint(x: 260.0, y: 270.0),
                startRadius: 20.0,
                endCenter: CGPoint(x: 260.0, y: 270.0),
                endRadius: 680.0,
                options: [.drawsAfterEndLocation]
            )
        }

        // Subtle warm champagne key rim near the Tingle Medallion
        let goldGlow = colors.accentGold.withAlphaComponent(colors.isDark ? 0.09 : 0.06)
        if let goldGradient = CGGradient(
            colorsSpace: colorSpace,
            colors: [goldGlow.cgColor, clearTint.cgColor] as CFArray,
            locations: [0.0, 1.0]
        ) {
            ctx.drawRadialGradient(
                goldGradient,
                startCenter: CGPoint(x: 882.0, y: 294.0),
                startRadius: 10.0,
                endCenter: CGPoint(x: 882.0, y: 294.0),
                endRadius: 340.0,
                options: [.drawsAfterEndLocation]
            )
        }

        // Fine archival studio grid rules (extremely delicate 3% opacity)
        ctx.saveGState()
        ctx.setStrokeColor(colors.inkPrimary.withAlphaComponent(colors.isDark ? 0.025 : 0.022).cgColor)
        ctx.setLineWidth(1.0)
        var x: CGFloat = 108.0
        while x < cardSize.width - 72.0 {
            ctx.move(to: CGPoint(x: x, y: 54.0))
            ctx.addLine(to: CGPoint(x: x, y: cardSize.height - 54.0))
            x += 108.0
        }
        ctx.strokePath()
        ctx.restoreGState()
    }

    @MainActor
    private static func drawMuseumFrameAndFiligree(
        in ctx: CGContext,
        colors: MonographPalette
    ) {
        let outerRect = CGRect(x: 34.0, y: 34.0, width: cardSize.width - 68.0, height: cardSize.height - 68.0)
        let innerRect = CGRect(x: 46.0, y: 46.0, width: cardSize.width - 92.0, height: cardSize.height - 92.0)

        ctx.saveGState()
        ctx.setStrokeColor(colors.goldHairline.cgColor)
        ctx.setLineWidth(1.6)
        ctx.stroke(outerRect)

        ctx.setStrokeColor(colors.hairline.cgColor)
        ctx.setLineWidth(0.9)
        ctx.stroke(innerRect)

        // Four precision champagne-gold corner filigrees
        let arm: CGFloat = 46.0
        let inset: CGFloat = 34.0
        let innerCornerOffset: CGFloat = 14.0
        let diamondRadius: CGFloat = 4.5

        let corners: [(CGPoint, CGFloat, CGFloat)] = [
            (CGPoint(x: inset, y: inset), 1.0, 1.0),
            (CGPoint(x: cardSize.width - inset, y: inset), -1.0, 1.0),
            (CGPoint(x: inset, y: cardSize.height - inset), 1.0, -1.0),
            (CGPoint(x: cardSize.width - inset, y: cardSize.height - inset), -1.0, -1.0)
        ]

        ctx.setStrokeColor(colors.accentGold.cgColor)
        ctx.setFillColor(colors.accentGold.cgColor)
        ctx.setLineCap(.square)

        for (origin, sx, sy) in corners {
            // Primary L-bracket
            ctx.setLineWidth(2.6)
            ctx.beginPath()
            ctx.move(to: CGPoint(x: origin.x, y: origin.y + sy * arm))
            ctx.addLine(to: origin)
            ctx.addLine(to: CGPoint(x: origin.x + sx * arm, y: origin.y))
            ctx.strokePath()

            // Secondary nested L-bracket
            let innerOrigin = CGPoint(x: origin.x + sx * innerCornerOffset, y: origin.y + sy * innerCornerOffset)
            ctx.setLineWidth(1.2)
            ctx.beginPath()
            ctx.move(to: CGPoint(x: innerOrigin.x, y: innerOrigin.y + sy * 22.0))
            ctx.addLine(to: innerOrigin)
            ctx.addLine(to: CGPoint(x: innerOrigin.x + sx * 22.0, y: innerOrigin.y))
            ctx.strokePath()

            // Corner filigree diamond accent
            let dc = CGPoint(x: origin.x + sx * 8.0, y: origin.y + sy * 8.0)
            ctx.beginPath()
            ctx.move(to: CGPoint(x: dc.x, y: dc.y - diamondRadius))
            ctx.addLine(to: CGPoint(x: dc.x + diamondRadius, y: dc.y))
            ctx.addLine(to: CGPoint(x: dc.x, y: dc.y + diamondRadius))
            ctx.addLine(to: CGPoint(x: dc.x - diamondRadius, y: dc.y))
            ctx.closePath()
            ctx.fillPath()
        }
        ctx.restoreGState()
    }

    @MainActor
    private static func drawMasthead(
        in ctx: CGContext,
        colors: MonographPalette,
        record: CompletedCrushRecord,
        specimen: ASMRSpecimen,
        isZH: Bool
    ) {
        let catalogIndex = (NieNieCatalog.specimens.firstIndex(where: { $0.id == specimen.id }) ?? 0) + 1
        let catalogNo = String(format: "%02d / %02d", catalogIndex, NieNieCatalog.specimens.count)

        let leftTitle = isZH
            ? "捏捏万物  ·  声学标本纪要  NO.\(catalogNo)"
            : "NIENIE EVERYTHING  ·  ACOUSTIC MONOGRAPH  NO.\(catalogNo)"
        let rightStamp = formatMonographDate(record.createdAt)

        drawText(
            leftTitle,
            in: CGRect(x: 84.0, y: 78.0, width: 640.0, height: 28.0),
            font: monoFont(size: 15.0, weight: .semibold),
            color: colors.accentGoldText,
            alignment: .left,
            kern: 1.6
        )

        drawText(
            rightStamp,
            in: CGRect(x: 724.0, y: 78.0, width: 272.0, height: 28.0),
            font: monoFont(size: 15.0, weight: .medium),
            color: colors.inkMuted,
            alignment: .right,
            kern: 1.0
        )

        // Subtle catalog edition subtitle line
        let editionLine = isZH
            ? "44.1 kHz 实时双耳空间物理拟音档案"
            : "44.1 kHz BINAURAL SPATIAL FOLEY ARCHIVE"
        drawText(
            editionLine,
            in: CGRect(x: 84.0, y: 108.0, width: 620.0, height: 24.0),
            font: sansFont(size: 13.0, weight: .medium),
            color: colors.inkMuted,
            alignment: .left,
            kern: isZH ? 1.0 : 1.4
        )

        let favoriteTag = record.isPinnedFavorite
            ? (isZH ? "典藏星标记录" : "PINNED ARCHIVE")
            : (isZH ? "棚拍级 1080×1350" : "STUDIO EDITION 1080×1350")
        drawText(
            favoriteTag,
            in: CGRect(x: 700.0, y: 108.0, width: 296.0, height: 24.0),
            font: monoFont(size: 12.5, weight: .medium),
            color: record.isPinnedFavorite ? colors.accentGoldText : colors.inkMuted,
            alignment: .right,
            kern: 0.9
        )

        // Architectural hairline divider
        drawHairline(
            in: ctx,
            from: CGPoint(x: 84.0, y: 146.0),
            to: CGPoint(x: 996.0, y: 146.0),
            color: colors.goldHairline,
            width: 1.2
        )
    }

    @MainActor
    private static func drawSpecimenHeader(
        in ctx: CGContext,
        colors: MonographPalette,
        specimen: ASMRSpecimen,
        isZH: Bool
    ) {
        // Row 1: Family Pill + Free/Vault Emblem + Frequency Band Pill
        let familyTint = uiColor(hex: specimen.family.accentHex, alpha: 1.0)
        let familyText = specimen.family.title(isChinese: isZH)
        let tierText = specimen.isFree
            ? (isZH ? "免费典藏" : "FREE EDITION")
            : (isZH ? "尊享典藏库" : "ARTISAN VAULT")
        let tierColor = specimen.isFree ? colors.mintJade : colors.accentGold
        let freqText = specimen.acousticProfile.dominantFrequencyBandLabel

        var cursorX: CGFloat = 84.0
        let pillY: CGFloat = 176.0
        let pillH: CGFloat = 38.0

        cursorX = drawBadgePill(
            in: ctx,
            origin: CGPoint(x: cursorX, y: pillY),
            height: pillH,
            title: familyText,
            dotColor: familyTint,
            textColor: colors.inkPrimary,
            fillColor: colors.surfaceElevated,
            strokeColor: familyTint.withAlphaComponent(colors.isDark ? 0.55 : 0.45),
            font: sansFont(size: 14.5, weight: .semibold)
        )
        cursorX += 12.0

        cursorX = drawBadgePill(
            in: ctx,
            origin: CGPoint(x: cursorX, y: pillY),
            height: pillH,
            title: tierText,
            dotColor: tierColor,
            textColor: specimen.isFree ? colors.mintJadeText : colors.accentGoldText,
            fillColor: tierColor.withAlphaComponent(colors.isDark ? 0.16 : 0.11),
            strokeColor: tierColor.withAlphaComponent(0.45),
            font: sansFont(size: 14.0, weight: .semibold)
        )
        cursorX += 12.0

        _ = drawBadgePill(
            in: ctx,
            origin: CGPoint(x: cursorX, y: pillY),
            height: pillH,
            title: freqText,
            dotColor: nil,
            textColor: colors.frostCyanText,
            fillColor: colors.frostCyan.withAlphaComponent(colors.isDark ? 0.14 : 0.10),
            strokeColor: colors.frostCyan.withAlphaComponent(0.38),
            font: monoFont(size: 13.5, weight: .semibold)
        )

        // Row 2: Procedural Tactile Material Orb + Primary Serif Specimen Title
        let orbCenter = CGPoint(x: 118.0, y: 274.0)
        drawSpecimenOrb(in: ctx, center: orbCenter, radius: 34.0, specimen: specimen, colors: colors)

        let titleX: CGFloat = 172.0
        let titleMaxWidth: CGFloat = 562.0

        let primaryName = specimen.name(isChinese: isZH)
        let complementaryName = specimen.name(isChinese: isZH == false)
        let titleFontSize = fittedFontSize(
            for: primaryName,
            maxWidth: titleMaxWidth,
            preferredSize: isZH ? 46.0 : 42.0,
            minSize: 30.0,
            makeFont: { serifFont(size: $0, weight: .bold) }
        )

        drawText(
            primaryName,
            in: CGRect(x: titleX, y: 236.0, width: titleMaxWidth, height: 58.0),
            font: serifFont(size: titleFontSize, weight: .bold),
            color: colors.inkPrimary,
            alignment: .left,
            kern: isZH ? 1.2 : 0.2
        )

        // Bilingual complementary subtitle (`Frosted Emerald Grape · 冻果脆汁`)
        let bilingualSub = "\(complementaryName)  ·  \(specimen.acousticProfile.title(isChinese: isZH))"
        let subFontSize = fittedFontSize(
            for: bilingualSub,
            maxWidth: titleMaxWidth,
            preferredSize: 20.0,
            minSize: 15.0,
            makeFont: { serifFont(size: $0, weight: .medium) }
        )
        drawText(
            bilingualSub,
            in: CGRect(x: titleX, y: 298.0, width: titleMaxWidth, height: 30.0),
            font: serifFont(size: subFontSize, weight: .medium),
            color: colors.accentGoldText,
            alignment: .left,
            kern: 0.4
        )

        // Row 3: Curated editorial description (up to 2 lines cleanly spaced)
        drawParagraph(
            specimen.subtitle(isChinese: isZH),
            in: CGRect(x: 84.0, y: 344.0, width: 650.0, height: 64.0),
            font: sansFont(size: 18.0, weight: .regular),
            color: colors.inkSecondary,
            lineSpacing: 6.0
        )
    }

    @MainActor
    private static func drawTingleMedallion(
        in ctx: CGContext,
        colors: MonographPalette,
        record: CompletedCrushRecord,
        language: NieNieLanguage
    ) {
        let center = CGPoint(x: 882.0, y: 292.0)
        let outerRadius: CGFloat = 108.0
        let trackRadius: CGFloat = 88.0
        let tickInnerRadius: CGFloat = 68.0
        let tickOuterRadius: CGFloat = 74.0
        let fraction = CGFloat(min(100, max(0, record.tingleScore))) / 100.0

        ctx.saveGState()

        // Medallion backing disc
        let discRect = CGRect(
            x: center.x - outerRadius,
            y: center.y - outerRadius,
            width: outerRadius * 2.0,
            height: outerRadius * 2.0
        )
        ctx.setFillColor(colors.card.cgColor)
        ctx.fillEllipse(in: discRect)

        ctx.setStrokeColor(colors.goldHairline.cgColor)
        ctx.setLineWidth(1.5)
        ctx.strokeEllipse(in: discRect)

        // Engraved 36-tick inner studio dial ring
        ctx.setStrokeColor(colors.goldHairline.withAlphaComponent(0.45).cgColor)
        for i in 0..<36 {
            let angle = (CGFloat(i) / 36.0) * .pi * 2.0 - (.pi / 2.0)
            let isQuarter = (i % 9 == 0)
            let r0 = isQuarter ? tickInnerRadius - 3.0 : tickInnerRadius
            ctx.setLineWidth(isQuarter ? 1.8 : 1.0)
            ctx.beginPath()
            ctx.move(to: CGPoint(x: center.x + cos(angle) * r0, y: center.y + sin(angle) * r0))
            ctx.addLine(to: CGPoint(x: center.x + cos(angle) * tickOuterRadius, y: center.y + sin(angle) * tickOuterRadius))
            ctx.strokePath()
        }

        // Background track ring
        ctx.setStrokeColor(colors.surfaceSubtle.cgColor)
        ctx.setLineWidth(11.0)
        ctx.beginPath()
        ctx.addArc(center: center, radius: trackRadius, startAngle: 0.0, endAngle: .pi * 2.0, clockwise: false)
        ctx.strokePath()

        // Active golden score arc
        let startAngle = -CGFloat.pi / 2.0
        let endAngle = startAngle + (fraction * .pi * 2.0)

        if fraction > 0.005 {
            ctx.setStrokeColor(colors.accentGold.cgColor)
            ctx.setLineWidth(11.0)
            ctx.setLineCap(.round)
            ctx.beginPath()
            ctx.addArc(center: center, radius: trackRadius, startAngle: startAngle, endAngle: endAngle, clockwise: false)
            ctx.strokePath()

            // Specular tip pearl on progress arc end
            let tipX = center.x + cos(endAngle) * trackRadius
            let tipY = center.y + sin(endAngle) * trackRadius
            let pearlRect = CGRect(x: tipX - 4.5, y: tipY - 4.5, width: 9.0, height: 9.0)
            ctx.setFillColor(colors.isDark ? colors.inkPrimary.cgColor : colors.card.cgColor)
            ctx.fillEllipse(in: pearlRect)
        }

        ctx.restoreGState()

        // Center Hero Score Readout
        drawText(
            "\(record.tingleScore)",
            in: CGRect(x: center.x - 66.0, y: center.y - 42.0, width: 132.0, height: 64.0),
            font: monoFont(size: 56.0, weight: .bold),
            color: colors.inkPrimary,
            alignment: .center,
            kern: -1.0
        )

        drawText(
            "/ 100",
            in: CGRect(x: center.x - 50.0, y: center.y + 20.0, width: 100.0, height: 22.0),
            font: monoFont(size: 16.0, weight: .medium),
            color: colors.inkMuted,
            alignment: .center,
            kern: 0.6
        )

        let label = NieNieL10n.Export.tingleScoreLabel(language)
        drawText(
            label,
            in: CGRect(x: center.x - 108.0, y: center.y + outerRadius + 10.0, width: 216.0, height: 22.0),
            font: monoFont(size: 13.0, weight: .semibold),
            color: colors.accentGoldText,
            alignment: .center,
            kern: language.isChinese ? 2.0 : 1.4
        )
    }

    @MainActor
    private static func drawAcousticWaveformPanel(
        in ctx: CGContext,
        colors: MonographPalette,
        record: CompletedCrushRecord,
        specimen: ASMRSpecimen,
        language: NieNieLanguage,
        isZH: Bool,
        eqPreset: BinauralEQPreset
    ) {
        let panelRect = CGRect(x: 84.0, y: 442.0, width: 912.0, height: 274.0)
        drawRoundedPanel(
            in: ctx,
            rect: panelRect,
            radius: 22.0,
            fill: colors.meterWellSurface,
            stroke: colors.goldHairline,
            lineWidth: 1.4
        )

        // Header bar inside recessed studio condenser well
        let headerLeft = NieNieL10n.Export.acousticSignatureLabel(language)
        drawText(
            headerLeft,
            in: CGRect(x: panelRect.minX + 28.0, y: panelRect.minY + 18.0, width: 470.0, height: 24.0),
            font: monoFont(size: 14.0, weight: .semibold),
            color: colors.meterMuted,
            alignment: .left,
            kern: isZH ? 1.4 : 1.3
        )

        let profileBadge = "\(specimen.acousticProfile.title(isChinese: isZH))  ·  \(specimen.acousticProfile.dominantFrequencyBandLabel)"
        drawText(
            profileBadge,
            in: CGRect(x: panelRect.maxX - 420.0, y: panelRect.minY + 18.0, width: 392.0, height: 24.0),
            font: monoFont(size: 14.0, weight: .semibold),
            color: uiColor(hex: 0xE6BC76, alpha: 1.0),
            alignment: .right,
            kern: 0.6
        )

        // Inner spectrogram plot area
        let plotRect = CGRect(
            x: panelRect.minX + 64.0,
            y: panelRect.minY + 56.0,
            width: panelRect.width - 128.0,
            height: 166.0
        )
        let baselineY = plotRect.minY + plotRect.height * 0.72

        // Subtle horizontal dB reference gridlines
        ctx.saveGState()
        let gridColor = uiColor(hex: 0xF4F1EA, alpha: 0.08).cgColor
        ctx.setStrokeColor(gridColor)
        ctx.setLineWidth(1.0)
        let gridFractions: [CGFloat] = [0.08, 0.30, 0.52, 0.72, 0.92]
        for frac in gridFractions {
            let gy = plotRect.minY + plotRect.height * frac
            ctx.move(to: CGPoint(x: plotRect.minX, y: gy))
            ctx.addLine(to: CGPoint(x: plotRect.maxX, y: gy))
        }
        ctx.strokePath()

        // Center stereo axis dashed rule (C)
        let centerX = plotRect.midX
        ctx.setStrokeColor(uiColor(hex: 0xD8A85C, alpha: 0.28).cgColor)
        ctx.setLineWidth(1.0)
        ctx.setLineDash(phase: 0.0, lengths: [4.0, 4.0])
        ctx.move(to: CGPoint(x: centerX, y: plotRect.minY))
        ctx.addLine(to: CGPoint(x: centerX, y: plotRect.maxY))
        ctx.strokePath()
        ctx.setLineDash(phase: 0.0, lengths: [])

        // Baseline crisp rule
        ctx.setStrokeColor(uiColor(hex: 0xF4F1EA, alpha: 0.18).cgColor)
        ctx.setLineWidth(1.2)
        ctx.move(to: CGPoint(x: plotRect.minX, y: baselineY))
        ctx.addLine(to: CGPoint(x: plotRect.maxX, y: baselineY))
        ctx.strokePath()
        ctx.restoreGState()

        // Stereo L / R Binaural Axis Markers
        let leftCyan = uiColor(hex: 0x78C7D4, alpha: 1.0)
        let rightGold = uiColor(hex: 0xD8A85C, alpha: 1.0)

        drawText(
            "L",
            in: CGRect(x: panelRect.minX + 18.0, y: baselineY - 26.0, width: 32.0, height: 26.0),
            font: monoFont(size: 18.0, weight: .bold),
            color: leftCyan,
            alignment: .center,
            kern: 0.0
        )
        drawText(
            isZH ? "左耳" : "EAR",
            in: CGRect(x: panelRect.minX + 12.0, y: baselineY + 2.0, width: 44.0, height: 18.0),
            font: monoFont(size: 10.5, weight: .medium),
            color: colors.meterMuted,
            alignment: .center,
            kern: 0.4
        )

        drawText(
            "R",
            in: CGRect(x: panelRect.maxX - 50.0, y: baselineY - 26.0, width: 32.0, height: 26.0),
            font: monoFont(size: 18.0, weight: .bold),
            color: rightGold,
            alignment: .center,
            kern: 0.0
        )
        drawText(
            isZH ? "右耳" : "EAR",
            in: CGRect(x: panelRect.maxX - 56.0, y: baselineY + 2.0, width: 44.0, height: 18.0),
            font: monoFont(size: 10.5, weight: .medium),
            color: colors.meterMuted,
            alignment: .center,
            kern: 0.4
        )

        // Generate 24 physically-shaped acoustic signature bars
        let bars = acousticSignatureBars24(specimen: specimen, record: record, eqPreset: eqPreset)
        let barCount = bars.count
        let slotWidth = plotRect.width / CGFloat(barCount)
        let barWidth = max(10.0, slotWidth * 0.54)
        let maxUpHeight = (baselineY - plotRect.minY) - 10.0
        let maxDownHeight = (plotRect.maxY - baselineY) - 6.0

        let specimenGlow = blendedDisplayColor(hex: specimen.primaryHex)

        ctx.saveGState()
        for idx in 0..<barCount {
            let amp = CGFloat(bars[idx])
            let t = CGFloat(idx) / CGFloat(max(1, barCount - 1))
            let barX = plotRect.minX + CGFloat(idx) * slotWidth + (slotWidth - barWidth) * 0.5

            // Interpolate smoothly from Left Frost Cyan -> Specimen Accent -> Right Champagne Gold
            let barColor: UIColor
            if t < 0.5 {
                barColor = interpolateColor(from: leftCyan, to: specimenGlow, t: t * 2.0)
            } else {
                barColor = interpolateColor(from: specimenGlow, to: rightGold, t: (t - 0.5) * 2.0)
            }

            // Primary upward acoustic energy bar
            let upHeight = max(8.0, amp * maxUpHeight)
            let upRect = CGRect(x: barX, y: baselineY - upHeight, width: barWidth, height: upHeight)
            let upPath = UIBezierPath(
                roundedRect: upRect,
                byRoundingCorners: [.topLeft, .topRight],
                cornerRadii: CGSize(width: barWidth * 0.42, height: barWidth * 0.42)
            )
            ctx.setFillColor(barColor.withAlphaComponent(0.92).cgColor)
            ctx.addPath(upPath.cgPath)
            ctx.fillPath()

            // Peak-hold precision cap floating 5pt above active bar
            let capY = max(plotRect.minY + 2.0, baselineY - upHeight - 6.5)
            let capRect = CGRect(x: barX + 1.0, y: capY, width: barWidth - 2.0, height: 2.5)
            ctx.setFillColor(uiColor(hex: 0xF4F1EA, alpha: 0.72).cgColor)
            ctx.fill(capRect)

            // Subtle lower binaural mirror reflection
            let downHeight = max(4.0, amp * maxDownHeight * 0.78)
            let downRect = CGRect(x: barX, y: baselineY + 2.0, width: barWidth, height: downHeight)
            let downPath = UIBezierPath(
                roundedRect: downRect,
                byRoundingCorners: [.bottomLeft, .bottomRight],
                cornerRadii: CGSize(width: barWidth * 0.35, height: barWidth * 0.35)
            )
            ctx.setFillColor(barColor.withAlphaComponent(0.28).cgColor)
            ctx.addPath(downPath.cgPath)
            ctx.fillPath()
        }
        ctx.restoreGState()

        // Bottom frequency ticks & binaural axis legend
        let freqLabels = ["80 Hz", "250 Hz", "1 kHz", "3.5 kHz", "8 kHz", "14 kHz"]
        let stepW = plotRect.width / CGFloat(freqLabels.count - 1)
        for (idx, label) in freqLabels.enumerated() {
            let lx = plotRect.minX + CGFloat(idx) * stepW
            let align: NSTextAlignment = idx == 0 ? .left : (idx == freqLabels.count - 1 ? .right : .center)
            let rectX: CGFloat
            if idx == 0 {
                rectX = lx
            } else if idx == freqLabels.count - 1 {
                rectX = lx - 86.0
            } else {
                rectX = lx - 43.0
            }
            drawText(
                label,
                in: CGRect(x: rectX, y: panelRect.maxY - 34.0, width: 86.0, height: 20.0),
                font: monoFont(size: 12.0, weight: .medium),
                color: colors.meterMuted,
                alignment: align,
                kern: 0.4
            )
        }
    }

    @MainActor
    private static func drawTelemetryGrid(
        in ctx: CGContext,
        colors: MonographPalette,
        record: CompletedCrushRecord,
        language: NieNieLanguage,
        isZH: Bool
    ) {
        let gridY: CGFloat = 736.0
        let tileHeight: CGFloat = 140.0
        let gap: CGFloat = 16.0
        let totalWidth: CGFloat = 912.0
        let tileWidth = (totalWidth - gap * 3.0) / 4.0

        let cracksSlicesPrimary: String
        let cracksSlicesSub: String
        if record.slicesCompleted > 0 && record.crackCount > 0 {
            cracksSlicesPrimary = "\(record.crackCount) / \(record.slicesCompleted)"
            cracksSlicesSub = isZH ? "裂纹 · 切片" : "CRACKS · SLICES"
        } else if record.slicesCompleted > 0 {
            cracksSlicesPrimary = "\(record.slicesCompleted)"
            cracksSlicesSub = isZH ? "薄刃切片数" : "CLEAN SLICES"
        } else {
            cracksSlicesPrimary = "\(record.crackCount)"
            cracksSlicesSub = isZH ? "脆裂纹总数" : "FRACTURE CRACKS"
        }

        let metrics: [(label: String, value: String, sub: String, accent: UIColor, isMono: Bool)] = [
            (
                label: NieNieL10n.Export.comboPeakLabel(language),
                value: "\(record.comboPeak)×",
                sub: isZH ? "最高连续脉冲" : "PEAK FLOW",
                accent: colors.accentGold,
                isMono: true
            ),
            (
                label: isZH ? "碎裂 / 切片" : "CRACKS / SLICES",
                value: cracksSlicesPrimary,
                sub: cracksSlicesSub,
                accent: colors.frostCyan,
                isMono: true
            ),
            (
                label: NieNieL10n.Export.durationLabel(language),
                value: formatDuration(record.durationSeconds, isZH: isZH),
                sub: isZH ? "沉浸声学时长" : "SESSION TIME",
                accent: colors.mintJade,
                isMono: true
            ),
            (
                label: isZH ? "触感技法" : "TOOL TECHNIQUE",
                value: record.tool.title(isChinese: isZH),
                sub: record.tool.actionVerb(isChinese: isZH).uppercased(),
                accent: colors.rubyCoral,
                isMono: false
            )
        ]

        for (index, metric) in metrics.enumerated() {
            let x = 84.0 + CGFloat(index) * (tileWidth + gap)
            let rect = CGRect(x: x, y: gridY, width: tileWidth, height: tileHeight)

            drawRoundedPanel(
                in: ctx,
                rect: rect,
                radius: 18.0,
                fill: colors.card,
                stroke: colors.hairline,
                lineWidth: 1.1
            )

            // Precision top accent bar inside card
            let accentRect = CGRect(x: rect.minX + 20.0, y: rect.minY + 18.0, width: 32.0, height: 3.0)
            ctx.setFillColor(metric.accent.cgColor)
            let accentPath = UIBezierPath(roundedRect: accentRect, cornerRadius: 1.5)
            ctx.addPath(accentPath.cgPath)
            ctx.fillPath()

            // Metric overline label
            drawText(
                metric.label,
                in: CGRect(x: rect.minX + 20.0, y: rect.minY + 30.0, width: tileWidth - 40.0, height: 22.0),
                font: monoFont(size: 12.5, weight: .semibold),
                color: colors.inkMuted,
                alignment: .left,
                kern: isZH ? 0.8 : 0.9
            )

            // Main tabular metric value (auto-fitted so long tool names never clip)
            let maxValWidth = tileWidth - 40.0
            let valFont: UIFont
            if metric.isMono {
                let size = fittedFontSize(
                    for: metric.value,
                    maxWidth: maxValWidth,
                    preferredSize: 34.0,
                    minSize: 22.0,
                    makeFont: { monoFont(size: $0, weight: .bold) }
                )
                valFont = monoFont(size: size, weight: .bold)
            } else {
                let size = fittedFontSize(
                    for: metric.value,
                    maxWidth: maxValWidth,
                    preferredSize: isZH ? 28.0 : 24.0,
                    minSize: 17.0,
                    makeFont: { serifFont(size: $0, weight: .semibold) }
                )
                valFont = serifFont(size: size, weight: .semibold)
            }

            drawText(
                metric.value,
                in: CGRect(x: rect.minX + 20.0, y: rect.minY + 56.0, width: maxValWidth, height: 42.0),
                font: valFont,
                color: colors.inkPrimary,
                alignment: .left,
                kern: metric.isMono ? -0.4 : 0.2
            )

            // Footer micro-caption
            drawText(
                metric.sub,
                in: CGRect(x: rect.minX + 20.0, y: rect.maxY - 30.0, width: maxValWidth, height: 20.0),
                font: monoFont(size: 11.5, weight: .medium),
                color: colors.inkMuted,
                alignment: .left,
                kern: 0.6
            )
        }
    }

    @MainActor
    private static func drawBinauralBalanceAndEQStrip(
        in ctx: CGContext,
        colors: MonographPalette,
        language: NieNieLanguage,
        isZH: Bool,
        eqPreset: BinauralEQPreset,
        stereoBalance: Double
    ) {
        let stripRect = CGRect(x: 84.0, y: 892.0, width: 912.0, height: 66.0)
        drawRoundedPanel(
            in: ctx,
            rect: stripRect,
            radius: 16.0,
            fill: colors.meterWellSurface,
            stroke: colors.goldHairline,
            lineWidth: 1.2
        )

        let clampedBalance = stereoBalance.isFinite ? min(1.0, max(-1.0, stereoBalance)) : 0.0
        let normalized = CGFloat((clampedBalance + 1.0) * 0.5)
        let leftCyan = uiColor(hex: 0x78C7D4, alpha: 1.0)
        let rightGold = uiColor(hex: 0xE6BC76, alpha: 1.0)
        let meterInk = uiColor(hex: 0xF4F1EA, alpha: 1.0)

        // Left: Binaural Stereo L/R Balance Meter (`L ───●─── R`)
        let fieldLabel = NieNieL10n.Monograph.binauralBalance(language)
        let fieldFontSize = fittedFontSize(
            for: fieldLabel,
            maxWidth: 134.0,
            preferredSize: 12.5,
            minSize: 10.5,
            makeFont: { monoFont(size: $0, weight: .semibold) }
        )
        drawText(
            fieldLabel,
            in: CGRect(x: stripRect.minX + 24.0, y: stripRect.midY - 9.0, width: 134.0, height: 18.0),
            font: monoFont(size: fieldFontSize, weight: .semibold),
            color: colors.meterMuted,
            alignment: .left,
            kern: isZH ? 0.6 : 0.5
        )

        let leftTitle = NieNieL10n.Monograph.leftChannel(language)
        drawText(
            leftTitle,
            in: CGRect(x: stripRect.minX + 162.0, y: stripRect.midY - 9.5, width: 50.0, height: 19.0),
            font: monoFont(size: 12.0, weight: .bold),
            color: leftCyan,
            alignment: .right,
            kern: 0.3
        )

        let trackX = stripRect.minX + 222.0
        let trackWidth: CGFloat = 188.0
        let trackCenterX = trackX + trackWidth * 0.5
        let trackMidY = stripRect.midY
        let trackRect = CGRect(x: trackX, y: trackMidY - 3.0, width: trackWidth, height: 6.0)

        ctx.saveGState()
        // Recessed balance rail track
        let trackPath = UIBezierPath(roundedRect: trackRect, cornerRadius: 3.0)
        ctx.setFillColor(uiColor(hex: 0xF4F1EA, alpha: 0.14).cgColor)
        ctx.addPath(trackPath.cgPath)
        ctx.fillPath()

        // 9 calibrated tick graduations (-1.0 ... +1.0)
        for tickIndex in 0...8 {
            let frac = CGFloat(tickIndex) / 8.0
            let tx = trackX + frac * trackWidth
            let isCenter = (tickIndex == 4)
            let halfH: CGFloat = isCenter ? 10.0 : 5.5
            ctx.setStrokeColor(
                uiColor(hex: isCenter ? 0xD8A85C : 0xF4F1EA, alpha: isCenter ? 0.55 : 0.22).cgColor
            )
            ctx.setLineWidth(isCenter ? 1.4 : 0.9)
            ctx.beginPath()
            ctx.move(to: CGPoint(x: tx, y: trackMidY - halfH))
            ctx.addLine(to: CGPoint(x: tx, y: trackMidY + halfH))
            ctx.strokePath()
        }

        // Calibrated stereo deflection span from center to indicator pearl
        let knobX = trackX + normalized * trackWidth
        let knobTint: UIColor
        if clampedBalance < -0.04 {
            knobTint = leftCyan
        } else if clampedBalance > 0.04 {
            knobTint = rightGold
        } else {
            knobTint = uiColor(hex: 0xD8A85C, alpha: 1.0)
        }

        if abs(knobX - trackCenterX) > 2.0 {
            let spanX = min(trackCenterX, knobX)
            let spanW = abs(knobX - trackCenterX)
            let spanRect = CGRect(x: spanX, y: trackMidY - 3.0, width: spanW, height: 6.0)
            let spanPath = UIBezierPath(roundedRect: spanRect, cornerRadius: 3.0)
            ctx.setFillColor(knobTint.withAlphaComponent(0.85).cgColor)
            ctx.addPath(spanPath.cgPath)
            ctx.fillPath()
        }

        // Precision stereo balance indicator pearl
        let haloRect = CGRect(x: knobX - 10.0, y: trackMidY - 10.0, width: 20.0, height: 20.0)
        ctx.setFillColor(knobTint.withAlphaComponent(0.26).cgColor)
        ctx.fillEllipse(in: haloRect)

        let coreRect = CGRect(x: knobX - 6.0, y: trackMidY - 6.0, width: 12.0, height: 12.0)
        ctx.setFillColor(knobTint.cgColor)
        ctx.fillEllipse(in: coreRect)

        let specRect = CGRect(x: knobX - 2.2, y: trackMidY - 2.2, width: 4.4, height: 4.4)
        ctx.setFillColor(meterInk.cgColor)
        ctx.fillEllipse(in: specRect)
        ctx.restoreGState()

        let rightTitle = NieNieL10n.Monograph.rightChannel(language)
        drawText(
            rightTitle,
            in: CGRect(x: trackX + trackWidth + 10.0, y: stripRect.midY - 9.5, width: 50.0, height: 19.0),
            font: monoFont(size: 12.0, weight: .bold),
            color: rightGold,
            alignment: .left,
            kern: 0.3
        )

        let balancePct = Int((abs(clampedBalance) * 100.0).rounded())
        let balanceReadout: String
        if balancePct < 4 {
            balanceReadout = "C 0%"
        } else if clampedBalance < 0.0 {
            balanceReadout = "L\(balancePct)%"
        } else {
            balanceReadout = "R\(balancePct)%"
        }
        drawText(
            balanceReadout,
            in: CGRect(x: stripRect.minX + 472.0, y: stripRect.midY - 9.0, width: 54.0, height: 18.0),
            font: monoFont(size: 12.0, weight: .semibold),
            color: meterInk,
            alignment: .right,
            kern: 0.2
        )

        // Vertical architectural divider between Binaural Meter and EQ Badge
        let splitX = stripRect.minX + 542.0
        drawHairline(
            in: ctx,
            from: CGPoint(x: splitX, y: stripRect.minY + 14.0),
            to: CGPoint(x: splitX, y: stripRect.maxY - 14.0),
            color: uiColor(hex: 0xD8A85C, alpha: 0.32),
            width: 1.0
        )

        // Right: Active EQ Preset Badge
        let eqLabel = NieNieL10n.Monograph.eqProfileLabel(language)
        let eqLabelFontSize = fittedFontSize(
            for: eqLabel,
            maxWidth: 102.0,
            preferredSize: 12.0,
            minSize: 10.0,
            makeFont: { monoFont(size: $0, weight: .semibold) }
        )
        drawText(
            eqLabel,
            in: CGRect(x: splitX + 18.0, y: stripRect.midY - 9.0, width: 102.0, height: 18.0),
            font: monoFont(size: eqLabelFontSize, weight: .semibold),
            color: colors.meterMuted,
            alignment: .left,
            kern: 0.4
        )

        let eqAccent = eqPresetAccentColor(for: eqPreset)
        let eqTag = eqPresetCurveTag(for: eqPreset)
        let eqPillRect = CGRect(
            x: splitX + 126.0,
            y: stripRect.midY - 17.0,
            width: 222.0,
            height: 34.0
        )
        drawRoundedPanel(
            in: ctx,
            rect: eqPillRect,
            radius: 17.0,
            fill: eqAccent.withAlphaComponent(0.18),
            stroke: eqAccent.withAlphaComponent(0.68),
            lineWidth: 1.2
        )

        let eqDotRect = CGRect(x: eqPillRect.minX + 13.0, y: eqPillRect.midY - 4.5, width: 9.0, height: 9.0)
        ctx.saveGState()
        ctx.setFillColor(eqAccent.cgColor)
        ctx.fillEllipse(in: eqDotRect)
        ctx.restoreGState()

        let eqTitle = eqPreset.title(isChinese: isZH)
        let eqTitleMaxW: CGFloat = 134.0
        let eqTitleSize = fittedFontSize(
            for: eqTitle,
            maxWidth: eqTitleMaxW,
            preferredSize: 14.5,
            minSize: 11.5,
            makeFont: { sansFont(size: $0, weight: .semibold) }
        )
        drawText(
            eqTitle,
            in: CGRect(x: eqPillRect.minX + 29.0, y: eqPillRect.midY - 10.0, width: eqTitleMaxW, height: 20.0),
            font: sansFont(size: eqTitleSize, weight: .semibold),
            color: meterInk,
            alignment: .left,
            kern: 0.2
        )

        drawText(
            eqTag,
            in: CGRect(x: eqPillRect.maxX - 58.0, y: eqPillRect.midY - 8.0, width: 46.0, height: 16.0),
            font: monoFont(size: 10.5, weight: .bold),
            color: eqAccent,
            alignment: .right,
            kern: 0.5
        )
    }

    private static func eqPresetAccentColor(for preset: BinauralEQPreset) -> UIColor {
        switch preset {
        case .standardMacro:
            return uiColor(hex: 0xE6BC76, alpha: 1.0)
        case .ultraCloseWhisper:
            return uiColor(hex: 0xB89EE8, alpha: 1.0)
        case .subZeroCrisp:
            return uiColor(hex: 0x78C7D4, alpha: 1.0)
        case .deepRelaxBass:
            return uiColor(hex: 0x6EE0A8, alpha: 1.0)
        }
    }

    private static func eqPresetCurveTag(for preset: BinauralEQPreset) -> String {
        switch preset {
        case .standardMacro:
            return "REF"
        case .ultraCloseWhisper:
            return "AIR+"
        case .subZeroCrisp:
            return "HI-Q"
        case .deepRelaxBass:
            return "LOW+"
        }
    }

    @MainActor
    private static func drawAcousticNotesAndPhysicalDNA(
        in ctx: CGContext,
        colors: MonographPalette,
        specimen: ASMRSpecimen,
        isZH: Bool
    ) {
        let sectionY: CGFloat = 976.0
        let label = isZH ? "ASMR 声学质地风味" : "ASMR ACOUSTIC NOTES"
        drawText(
            label,
            in: CGRect(x: 84.0, y: sectionY, width: 420.0, height: 20.0),
            font: monoFont(size: 13.0, weight: .semibold),
            color: colors.accentGoldText,
            alignment: .left,
            kern: isZH ? 1.4 : 1.3
        )

        let notes = normalizedNotes(for: specimen, isZH: isZH)
        let chipCount = max(1, min(3, notes.count))
        let gap: CGFloat = 16.0
        let chipWidth = (912.0 - gap * CGFloat(chipCount - 1)) / CGFloat(chipCount)
        let chipY: CGFloat = sectionY + 26.0
        let chipHeight: CGFloat = 46.0
        let dotColors: [UIColor] = [colors.accentGold, colors.frostCyan, colors.mintJade]

        for idx in 0..<chipCount {
            let x = 84.0 + CGFloat(idx) * (chipWidth + gap)
            let rect = CGRect(x: x, y: chipY, width: chipWidth, height: chipHeight)
            drawRoundedPanel(
                in: ctx,
                rect: rect,
                radius: 23.0,
                fill: colors.surfaceElevated,
                stroke: colors.goldHairline.withAlphaComponent(0.65),
                lineWidth: 1.1
            )

            // Tactile diamond bullet
            let dotC = CGPoint(x: rect.minX + 24.0, y: rect.midY)
            let dr: CGFloat = 4.8
            ctx.saveGState()
            ctx.setFillColor(dotColors[idx % dotColors.count].cgColor)
            ctx.beginPath()
            ctx.move(to: CGPoint(x: dotC.x, y: dotC.y - dr))
            ctx.addLine(to: CGPoint(x: dotC.x + dr, y: dotC.y))
            ctx.addLine(to: CGPoint(x: dotC.x, y: dotC.y + dr))
            ctx.addLine(to: CGPoint(x: dotC.x - dr, y: dotC.y))
            ctx.closePath()
            ctx.fillPath()
            ctx.restoreGState()

            let textWidth = chipWidth - 54.0
            let chipFontSize = fittedFontSize(
                for: notes[idx],
                maxWidth: textWidth,
                preferredSize: 19.0,
                minSize: 14.5,
                makeFont: { sansFont(size: $0, weight: .semibold) }
            )
            drawText(
                notes[idx],
                in: CGRect(x: rect.minX + 40.0, y: rect.midY - 12.0, width: textWidth, height: 24.0),
                font: sansFont(size: chipFontSize, weight: .semibold),
                color: colors.inkPrimary,
                alignment: .left,
                kern: 0.3
            )
        }

        // Physical Material DNA Micro-Gauges (Hardness / Brittleness / Wetness)
        let gaugeY: CGFloat = chipY + chipHeight + 16.0
        let gaugeGap: CGFloat = 24.0
        let gaugeW = (912.0 - gaugeGap * 2.0) / 3.0
        let gauges: [(title: String, value: Double, tint: UIColor)] = [
            (isZH ? "硬度 HARDNESS" : "HARDNESS", specimen.hardness, colors.accentGold),
            (isZH ? "脆度 BRITTLENESS" : "BRITTLENESS", specimen.brittleness, colors.rubyCoral),
            (isZH ? "水润 WETNESS" : "WETNESS", specimen.wetness, colors.frostCyan)
        ]

        for (idx, gauge) in gauges.enumerated() {
            let gx = 84.0 + CGFloat(idx) * (gaugeW + gaugeGap)
            let clamped = min(1.0, max(0.0, gauge.value.isFinite ? gauge.value : 0.0))
            let pct = Int((clamped * 100.0).rounded())

            drawText(
                gauge.title,
                in: CGRect(x: gx, y: gaugeY, width: gaugeW - 60.0, height: 18.0),
                font: monoFont(size: 12.0, weight: .semibold),
                color: colors.inkMuted,
                alignment: .left,
                kern: 0.7
            )
            drawText(
                "\(pct)%",
                in: CGRect(x: gx + gaugeW - 60.0, y: gaugeY, width: 60.0, height: 18.0),
                font: monoFont(size: 13.0, weight: .bold),
                color: colors.inkSecondary,
                alignment: .right,
                kern: 0.3
            )

            let trackRect = CGRect(x: gx, y: gaugeY + 22.0, width: gaugeW, height: 6.0)
            let trackPath = UIBezierPath(roundedRect: trackRect, cornerRadius: 3.0)
            ctx.setFillColor(colors.surfaceSubtle.cgColor)
            ctx.addPath(trackPath.cgPath)
            ctx.fillPath()

            if clamped > 0.005 {
                let fillW = max(6.0, gaugeW * CGFloat(clamped))
                let fillRect = CGRect(x: gx, y: gaugeY + 22.0, width: fillW, height: 6.0)
                let fillPath = UIBezierPath(roundedRect: fillRect, cornerRadius: 3.0)
                ctx.setFillColor(gauge.tint.cgColor)
                ctx.addPath(fillPath.cgPath)
                ctx.fillPath()
            }
        }
    }

    @MainActor
    private static func drawProvenanceAndStudioSeal(
        in ctx: CGContext,
        colors: MonographPalette,
        record: CompletedCrushRecord,
        language: NieNieLanguage,
        isZH: Bool
    ) {
        let dividerY: CGFloat = 1112.0
        drawHairline(
            in: ctx,
            from: CGPoint(x: 84.0, y: dividerY),
            to: CGPoint(x: 996.0, y: dividerY),
            color: colors.goldHairline,
            width: 1.2
        )

        // Left Provenance Block
        let provLabel = isZH
            ? "声学影棚台面溯源  ·  STUDIO PROVENANCE"
            : "STUDIO SURFACE PROVENANCE"
        drawText(
            provLabel,
            in: CGRect(x: 84.0, y: 1132.0, width: 720.0, height: 20.0),
            font: monoFont(size: 13.0, weight: .semibold),
            color: colors.accentGoldText,
            alignment: .left,
            kern: 1.2
        )

        let studioName = record.studio.title(isChinese: isZH)
        let kelvin = Int(record.studio.keyLightKelvin.rounded())
        let studioHeadline = "\(studioName)  ·  \(kelvin)K"
        drawText(
            studioHeadline,
            in: CGRect(x: 84.0, y: 1158.0, width: 730.0, height: 32.0),
            font: serifFont(size: 25.0, weight: .semibold),
            color: colors.inkPrimary,
            alignment: .left,
            kern: 0.4
        )

        drawParagraph(
            record.studio.subtitle(isChinese: isZH),
            in: CGRect(x: 84.0, y: 1194.0, width: 740.0, height: 46.0),
            font: sansFont(size: 15.5, weight: .regular),
            color: colors.inkSecondary,
            lineSpacing: 4.0
        )

        let footerText = "\(NieNieL10n.Export.footerCredit(language))  ·  com.kzg.nienie"
        drawText(
            footerText,
            in: CGRect(x: 84.0, y: 1248.0, width: 740.0, height: 22.0),
            font: monoFont(size: 12.5, weight: .medium),
            color: colors.inkMuted,
            alignment: .left,
            kern: 0.7
        )

        // Right Crimson Studio Stamp Seal (`捏捏`)
        let sealRect = CGRect(x: 874.0, y: 1138.0, width: 122.0, height: 122.0)
        drawCrimsonStudioSeal(in: ctx, rect: sealRect, colors: colors)
    }

    @MainActor
    private static func drawCrimsonStudioSeal(
        in ctx: CGContext,
        rect: CGRect,
        colors: MonographPalette
    ) {
        let sealRed = colors.sealCrimson
        ctx.saveGState()

        // Slight authentic hand-stamped gallery angle (-2.2 degrees)
        let center = CGPoint(x: rect.midX, y: rect.midY)
        ctx.translateBy(x: center.x, y: center.y)
        ctx.rotate(by: -0.038)
        ctx.translateBy(x: -center.x, y: -center.y)

        // Subtle cinnabar ink wash
        let outerPath = UIBezierPath(roundedRect: rect, cornerRadius: 14.0)
        ctx.setFillColor(sealRed.withAlphaComponent(colors.isDark ? 0.14 : 0.08).cgColor)
        ctx.addPath(outerPath.cgPath)
        ctx.fillPath()

        // Outer carved vermilion stamp rim
        ctx.setStrokeColor(sealRed.cgColor)
        ctx.setLineWidth(3.8)
        ctx.addPath(outerPath.cgPath)
        ctx.strokePath()

        // Inner fine carved hairline
        let innerRect = rect.insetBy(dx: 7.5, dy: 7.5)
        let innerPath = UIBezierPath(roundedRect: innerRect, cornerRadius: 9.0)
        ctx.setLineWidth(1.2)
        ctx.setStrokeColor(sealRed.withAlphaComponent(0.75).cgColor)
        ctx.addPath(innerPath.cgPath)
        ctx.strokePath()

        // Subtle vertical divider line inside chop seal
        ctx.setLineWidth(0.9)
        ctx.setStrokeColor(sealRed.withAlphaComponent(0.32).cgColor)
        ctx.move(to: CGPoint(x: rect.midX, y: innerRect.minY + 10.0))
        ctx.addLine(to: CGPoint(x: rect.midX, y: innerRect.maxY - 26.0))
        ctx.strokePath()

        // Paired `捏` `捏` calligraphic serif characters
        let charFont = serifFont(size: 40.0, weight: .bold)
        drawText(
            "捏",
            in: CGRect(x: innerRect.minX + 4.0, y: innerRect.minY + 14.0, width: innerRect.width * 0.5 - 4.0, height: 50.0),
            font: charFont,
            color: sealRed,
            alignment: .center,
            kern: 0.0
        )
        drawText(
            "捏",
            in: CGRect(x: rect.midX, y: innerRect.minY + 14.0, width: innerRect.width * 0.5 - 4.0, height: 50.0),
            font: charFont,
            color: sealRed,
            alignment: .center,
            kern: 0.0
        )

        // Subtle studio chop mark caption below characters
        drawText(
            "ATELIER",
            in: CGRect(x: innerRect.minX, y: innerRect.maxY - 24.0, width: innerRect.width, height: 16.0),
            font: monoFont(size: 10.5, weight: .bold),
            color: sealRed.withAlphaComponent(0.85),
            alignment: .center,
            kern: 2.0
        )

        ctx.restoreGState()
    }

    // MARK: - 24-Bar Acoustic Signature Generator (Uniquely Shaped by AcousticProfile)

    private static func acousticSignatureBars24(
        specimen: ASMRSpecimen,
        record: CompletedCrushRecord,
        eqPreset: BinauralEQPreset = .standardMacro
    ) -> [Double] {
        let baseProfile: [Double]
        switch specimen.acousticProfile {
        case .crystalIce:
            // Sparse sub-bass, sharp shimmering crystal spikes in upper harmonics
            baseProfile = [
                0.14, 0.18, 0.22, 0.19, 0.26, 0.31,
                0.24, 0.35, 0.42, 0.30, 0.48, 0.55,
                0.40, 0.68, 0.86, 0.52, 0.94, 0.64,
                0.98, 0.72, 0.91, 0.79, 0.88, 0.62
            ]
        case .frozenFruit:
            // Dual-stage signature: juicy hydraulic mid-low body + icy rime crackle spikes
            baseProfile = [
                0.34, 0.46, 0.58, 0.72, 0.80, 0.74,
                0.62, 0.50, 0.44, 0.52, 0.46, 0.38,
                0.49, 0.60, 0.71, 0.56, 0.84, 0.95,
                0.68, 0.92, 0.82, 0.76, 0.64, 0.48
            ]
        case .sugarGlass:
            // Ultra-brittle glass shimmer: crisp transient spikes climbing to high treble
            baseProfile = [
                0.12, 0.16, 0.20, 0.28, 0.22, 0.34,
                0.42, 0.36, 0.52, 0.44, 0.64, 0.50,
                0.76, 0.88, 0.62, 0.92, 0.78, 0.97,
                0.70, 0.94, 0.85, 0.90, 0.74, 0.58
            ]
        case .wetHoneycomb:
            // Lush viscous warm low-mid belly with soft wax snaps
            baseProfile = [
                0.48, 0.64, 0.78, 0.88, 0.94, 0.89,
                0.82, 0.74, 0.66, 0.58, 0.52, 0.48,
                0.42, 0.38, 0.44, 0.34, 0.30, 0.26,
                0.24, 0.21, 0.18, 0.16, 0.14, 0.12
            ]
        case .powderyChalk:
            // Deep bass block fracture foundation + airy sifting powder shimmer shelf
            baseProfile = [
                0.86, 0.94, 0.88, 0.76, 0.62, 0.46,
                0.34, 0.28, 0.26, 0.30, 0.35, 0.42,
                0.48, 0.56, 0.64, 0.72, 0.78, 0.82,
                0.84, 0.79, 0.74, 0.68, 0.60, 0.50
            ]
        case .crispyBakery:
            // Multi-layered flaky pastry crackle clustered actively across mids & upper-mids
            baseProfile = [
                0.22, 0.30, 0.40, 0.54, 0.48, 0.68,
                0.82, 0.64, 0.88, 0.74, 0.92, 0.70,
                0.86, 0.95, 0.72, 0.89, 0.78, 0.84,
                0.66, 0.72, 0.56, 0.48, 0.38, 0.28
            ]
        case .soapCarving:
            // Smooth sculptural harmonics & silky curling blade glide
            baseProfile = [
                0.18, 0.22, 0.27, 0.33, 0.40, 0.48,
                0.56, 0.64, 0.72, 0.79, 0.85, 0.90,
                0.92, 0.90, 0.86, 0.80, 0.73, 0.65,
                0.56, 0.48, 0.40, 0.33, 0.26, 0.20
            ]
        case .granularSand:
            // Silky dense granular shear plateau across mid-upper bands
            baseProfile = [
                0.26, 0.32, 0.38, 0.45, 0.52, 0.60,
                0.68, 0.74, 0.78, 0.82, 0.84, 0.86,
                0.85, 0.83, 0.80, 0.77, 0.73, 0.68,
                0.62, 0.55, 0.48, 0.40, 0.33, 0.26
            ]
        case .crispBotanical:
            // Woody Hinoki board knock in bass + brisk fibrous botanical snap in mid
            baseProfile = [
                0.56, 0.78, 0.86, 0.68, 0.42, 0.34,
                0.44, 0.58, 0.74, 0.88, 0.94, 0.82,
                0.76, 0.84, 0.66, 0.54, 0.46, 0.38,
                0.34, 0.28, 0.24, 0.20, 0.18, 0.15
            ]
        case .airyFoam:
            // Dense micro-bar pore-collapse cloud shimmering rapidly across entire spectrum
            baseProfile = [
                0.38, 0.52, 0.44, 0.64, 0.56, 0.74,
                0.66, 0.82, 0.72, 0.88, 0.78, 0.92,
                0.82, 0.95, 0.84, 0.94, 0.80, 0.90,
                0.76, 0.86, 0.70, 0.80, 0.64, 0.58
            ]
        case .bubblePop:
            // Punchy rhythmic polymer pop impulses with clean quiet valleys
            baseProfile = [
                0.32, 0.66, 0.92, 0.58, 0.28, 0.22,
                0.44, 0.86, 0.96, 0.52, 0.26, 0.38,
                0.76, 0.88, 0.48, 0.24, 0.54, 0.72,
                0.36, 0.22, 0.30, 0.20, 0.16, 0.14
            ]
        case .ceramicMineral:
            // Narrow resonant porcelain/quartz modal bell Q-peaks
            baseProfile = [
                0.16, 0.22, 0.18, 0.30, 0.20, 0.24,
                0.54, 0.28, 0.22, 0.42, 0.92, 0.36,
                0.24, 0.58, 0.96, 0.40, 0.26, 0.64,
                0.94, 0.46, 0.30, 0.86, 0.42, 0.28
            ]
        }

        // Deterministically personalize each bar subtly by specimen ID + session score/combo + active EQ curve
        let seed = stableHash(specimen.id)
        let energyBoost = 0.84 + (Double(record.tingleScore) / 100.0) * 0.16
        let comboTilt = min(0.08, Double(record.comboPeak) * 0.0025)

        return baseProfile.enumerated().map { idx, base in
            let phase = Double((seed &+ UInt64(idx * 37)) % 100) / 100.0
            let microJitter = (phase - 0.5) * 0.08
            let tilt = (Double(idx) / 23.0 - 0.5) * comboTilt
            let eqCurveMultiplier: Double
            switch eqPreset {
            case .standardMacro:
                eqCurveMultiplier = 1.0
            case .ultraCloseWhisper:
                eqCurveMultiplier = (idx >= 14) ? 1.14 : (idx <= 5 ? 0.92 : 1.02)
            case .subZeroCrisp:
                eqCurveMultiplier = (idx >= 16) ? 1.18 : (idx <= 6 ? 0.88 : 1.03)
            case .deepRelaxBass:
                eqCurveMultiplier = (idx <= 7) ? 1.22 : (idx >= 18 ? 0.72 : 0.96)
            }
            let shaped = (base + microJitter + tilt) * energyBoost * eqCurveMultiplier
            return min(0.98, max(0.10, shaped))
        }
    }

    private static func stableHash(_ text: String) -> UInt64 {
        var hash: UInt64 = 14695981039346656037
        for byte in text.utf8 {
            hash ^= UInt64(byte)
            hash = hash &* 1099511628211
        }
        return hash
    }

    // MARK: - Drawing Primitives

    @MainActor
    private static func drawSpecimenOrb(
        in ctx: CGContext,
        center: CGPoint,
        radius: CGFloat,
        specimen: ASMRSpecimen,
        colors: MonographPalette
    ) {
        let rect = CGRect(
            x: center.x - radius,
            y: center.y - radius,
            width: radius * 2.0,
            height: radius * 2.0
        )

        ctx.saveGState()
        ctx.addEllipse(in: rect)
        ctx.clip()

        let colorSpace = CGColorSpaceCreateDeviceRGB()
        let inner = uiColor(hex: specimen.innerHex, alpha: 1.0)
        let primary = uiColor(hex: specimen.primaryHex, alpha: 1.0)
        let deep = interpolateColor(from: primary, to: uiColor(hex: 0x0E0D10, alpha: 1.0), t: 0.42)

        if let gradient = CGGradient(
            colorsSpace: colorSpace,
            colors: [inner.cgColor, primary.cgColor, deep.cgColor] as CFArray,
            locations: [0.0, 0.56, 1.0]
        ) {
            let lightCenter = CGPoint(x: center.x - radius * 0.30, y: center.y - radius * 0.30)
            ctx.drawRadialGradient(
                gradient,
                startCenter: lightCenter,
                startRadius: 2.0,
                endCenter: center,
                endRadius: radius * 1.12,
                options: [.drawsAfterEndLocation]
            )
        }

        // Studio specular frost catchlight
        let specRect = CGRect(
            x: center.x - radius * 0.44,
            y: center.y - radius * 0.48,
            width: radius * 0.34,
            height: radius * 0.22
        )
        ctx.setFillColor(uiColor(hex: specimen.particleHex, alpha: 0.58).cgColor)
        ctx.fillEllipse(in: specRect)
        ctx.restoreGState()

        // Champagne rim border
        ctx.saveGState()
        ctx.setStrokeColor(colors.goldHairline.cgColor)
        ctx.setLineWidth(1.6)
        ctx.strokeEllipse(in: rect)
        ctx.restoreGState()
    }

    @MainActor
    private static func drawBadgePill(
        in ctx: CGContext,
        origin: CGPoint,
        height: CGFloat,
        title: String,
        dotColor: UIColor?,
        textColor: UIColor,
        fillColor: UIColor,
        strokeColor: UIColor,
        font: UIFont
    ) -> CGFloat {
        let attrs: [NSAttributedString.Key: Any] = [.font: font]
        let textSize = (title as NSString).size(withAttributes: attrs)
        let leadingPad: CGFloat = dotColor == nil ? 16.0 : 30.0
        let trailingPad: CGFloat = 16.0
        let width = ceil(textSize.width) + leadingPad + trailingPad
        let rect = CGRect(x: origin.x, y: origin.y, width: width, height: height)

        drawRoundedPanel(
            in: ctx,
            rect: rect,
            radius: height * 0.5,
            fill: fillColor,
            stroke: strokeColor,
            lineWidth: 1.1
        )

        if let dotColor {
            let dotRect = CGRect(x: rect.minX + 13.0, y: rect.midY - 4.5, width: 9.0, height: 9.0)
            ctx.setFillColor(dotColor.cgColor)
            ctx.fillEllipse(in: dotRect)
        }

        drawText(
            title,
            in: CGRect(x: rect.minX + leadingPad, y: rect.midY - textSize.height * 0.5, width: width - leadingPad - trailingPad + 4.0, height: textSize.height + 2.0),
            font: font,
            color: textColor,
            alignment: .left,
            kern: 0.3
        )

        return rect.maxX
    }

    @MainActor
    private static func drawRoundedPanel(
        in ctx: CGContext,
        rect: CGRect,
        radius: CGFloat,
        fill: UIColor,
        stroke: UIColor,
        lineWidth: CGFloat
    ) {
        let path = UIBezierPath(roundedRect: rect, cornerRadius: radius)
        ctx.saveGState()
        ctx.setFillColor(fill.cgColor)
        ctx.addPath(path.cgPath)
        ctx.fillPath()
        ctx.setStrokeColor(stroke.cgColor)
        ctx.setLineWidth(lineWidth)
        ctx.addPath(path.cgPath)
        ctx.strokePath()
        ctx.restoreGState()
    }

    @MainActor
    private static func drawHairline(
        in ctx: CGContext,
        from start: CGPoint,
        to end: CGPoint,
        color: UIColor,
        width: CGFloat
    ) {
        ctx.saveGState()
        ctx.setStrokeColor(color.cgColor)
        ctx.setLineWidth(width)
        ctx.move(to: start)
        ctx.addLine(to: end)
        ctx.strokePath()
        ctx.restoreGState()
    }

    @MainActor
    private static func drawText(
        _ text: String,
        in rect: CGRect,
        font: UIFont,
        color: UIColor,
        alignment: NSTextAlignment,
        kern: CGFloat
    ) {
        let paragraph = NSMutableParagraphStyle()
        paragraph.alignment = alignment
        paragraph.lineBreakMode = .byTruncatingTail

        let attrs: [NSAttributedString.Key: Any] = [
            .font: font,
            .foregroundColor: color,
            .paragraphStyle: paragraph,
            .kern: kern
        ]
        (text as NSString).draw(in: rect, withAttributes: attrs)
    }

    @MainActor
    private static func drawParagraph(
        _ text: String,
        in rect: CGRect,
        font: UIFont,
        color: UIColor,
        lineSpacing: CGFloat
    ) {
        let paragraph = NSMutableParagraphStyle()
        paragraph.alignment = .left
        paragraph.lineSpacing = lineSpacing
        paragraph.lineBreakMode = .byTruncatingTail

        let attrs: [NSAttributedString.Key: Any] = [
            .font: font,
            .foregroundColor: color,
            .paragraphStyle: paragraph
        ]
        (text as NSString).draw(with: rect, options: [.usesLineFragmentOrigin, .truncatesLastVisibleLine], attributes: attrs, context: nil)
    }

    @MainActor
    private static func fittedFontSize(
        for text: String,
        maxWidth: CGFloat,
        preferredSize: CGFloat,
        minSize: CGFloat,
        makeFont: (CGFloat) -> UIFont
    ) -> CGFloat {
        var size = preferredSize
        while size > minSize {
            let font = makeFont(size)
            let measured = (text as NSString).size(withAttributes: [.font: font]).width
            if measured <= maxWidth {
                return size
            }
            size -= 1.5
        }
        return minSize
    }

    // MARK: - Typography & Color Utilities

    @MainActor
    private static func serifFont(size: CGFloat, weight: UIFont.Weight) -> UIFont {
        let base = UIFont.systemFont(ofSize: size, weight: weight)
        if let descriptor = base.fontDescriptor.withDesign(.serif) {
            return UIFont(descriptor: descriptor, size: size)
        }
        return base
    }

    @MainActor
    private static func sansFont(size: CGFloat, weight: UIFont.Weight) -> UIFont {
        UIFont.systemFont(ofSize: size, weight: weight)
    }

    @MainActor
    private static func monoFont(size: CGFloat, weight: UIFont.Weight) -> UIFont {
        let base = UIFont.monospacedSystemFont(ofSize: size, weight: weight)
        if let descriptor = base.fontDescriptor.withDesign(.monospaced) {
            return UIFont(descriptor: descriptor, size: size)
        }
        return base
    }

    private static func uiColor(hex: UInt32, alpha: CGFloat = 1.0) -> UIColor {
        let clampedAlpha: CGFloat = alpha.isFinite ? min(max(alpha, 0.0), 1.0) : 1.0
        let red = CGFloat((hex >> 16) & 0xFF) / 255.0
        let green = CGFloat((hex >> 8) & 0xFF) / 255.0
        let blue = CGFloat(hex & 0xFF) / 255.0
        return UIColor(red: red, green: green, blue: blue, alpha: clampedAlpha)
    }

    private static func blendedDisplayColor(hex: UInt32) -> UIColor {
        let base = uiColor(hex: hex, alpha: 1.0)
        // Lift very dark pigments (like 75% Dark Cacao) slightly so bars always read crisply in the dark condenser well
        var r: CGFloat = 0.0
        var g: CGFloat = 0.0
        var b: CGFloat = 0.0
        var a: CGFloat = 1.0
        base.getRed(&r, green: &g, blue: &b, alpha: &a)
        let luma = 0.2126 * r + 0.7152 * g + 0.0722 * b
        if luma < 0.34 {
            return interpolateColor(from: base, to: uiColor(hex: 0xE6BC76, alpha: 1.0), t: 0.45)
        }
        return base
    }

    private static func interpolateColor(from start: UIColor, to end: UIColor, t: CGFloat) -> UIColor {
        let clamped = min(1.0, max(0.0, t.isFinite ? t : 0.0))
        var r1: CGFloat = 0.0
        var g1: CGFloat = 0.0
        var b1: CGFloat = 0.0
        var a1: CGFloat = 1.0
        var r2: CGFloat = 0.0
        var g2: CGFloat = 0.0
        var b2: CGFloat = 0.0
        var a2: CGFloat = 1.0
        start.getRed(&r1, green: &g1, blue: &b1, alpha: &a1)
        end.getRed(&r2, green: &g2, blue: &b2, alpha: &a2)
        return UIColor(
            red: r1 + (r2 - r1) * clamped,
            green: g1 + (g2 - g1) * clamped,
            blue: b1 + (b2 - b1) * clamped,
            alpha: a1 + (a2 - a1) * clamped
        )
    }

    // MARK: - Formatting Helpers

    private static func normalizedNotes(for specimen: ASMRSpecimen, isZH: Bool) -> [String] {
        let raw = specimen.asmrNotes(isChinese: isZH)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { $0.isEmpty == false }
        if raw.isEmpty == false {
            return Array(raw.prefix(3))
        }
        return isZH ? ["立体脆响", "贴耳微屑", "双耳声场"] : ["Crisp Fracture", "Near-Field Detail", "Binaural Stereo"]
    }

    private static func formatDuration(_ seconds: Double, isZH: Bool) -> String {
        let safe = max(0.1, seconds.isFinite ? seconds : 1.0)
        if safe < 60.0 {
            return String(format: "%.1fs", safe)
        }
        let total = Int(safe.rounded())
        let mins = total / 60
        let secs = total % 60
        return isZH ? "\(mins)分\(secs)秒" : "\(mins)m \(secs)s"
    }

    private static func formatISO8601(_ date: Date) -> String {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime]
        return formatter.string(from: date.timeIntervalSince1970.isFinite ? date : Date())
    }

    private static func formatMonographDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy.MM.dd · HH:mm"
        return formatter.string(from: date.timeIntervalSince1970.isFinite ? date : Date())
    }

    private static func formatCompactDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd HH:mm"
        return formatter.string(from: date.timeIntervalSince1970.isFinite ? date : Date())
    }

    private static func formatDisplayDateTime(_ date: Date, isZH: Bool) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: isZH ? "zh_Hans" : "en_US_POSIX")
        formatter.dateFormat = isZH ? "yyyy年MM月dd日 HH:mm" : "yyyy-MM-dd HH:mm"
        return formatter.string(from: date.timeIntervalSince1970.isFinite ? date : Date())
    }

    private static func yamlEscaped(_ text: String) -> String {
        text
            .replacingOccurrences(of: "\\", with: "\\\\")
            .replacingOccurrences(of: "\"", with: "\\\"")
            .replacingOccurrences(of: "\n", with: " ")
    }

    private static func markdownCell(_ text: String) -> String {
        text
            .replacingOccurrences(of: "|", with: "\\|")
            .replacingOccurrences(of: "\n", with: " ")
    }

    // MARK: - Internal Studio Poster Palette

    private struct MonographPalette {
        let isDark: Bool
        let canvas: UIColor
        let card: UIColor
        let surfaceElevated: UIColor
        let surfaceSubtle: UIColor
        let meterWellSurface: UIColor
        let inkPrimary: UIColor
        let inkSecondary: UIColor
        let inkMuted: UIColor
        let meterMuted: UIColor
        let accentGold: UIColor
        let accentGoldText: UIColor
        let frostCyan: UIColor
        let frostCyanText: UIColor
        let rubyCoral: UIColor
        let mintJade: UIColor
        let mintJadeText: UIColor
        let hairline: UIColor
        let goldHairline: UIColor
        let sealCrimson: UIColor

        init(isDark: Bool) {
            self.isDark = isDark
            if isDark {
                self.canvas = NieNieCardRenderer.uiColor(hex: 0x0E0D10)
                self.card = NieNieCardRenderer.uiColor(hex: 0x18161C)
                self.surfaceElevated = NieNieCardRenderer.uiColor(hex: 0x232029)
                self.surfaceSubtle = NieNieCardRenderer.uiColor(hex: 0x2E2A36)
                self.meterWellSurface = NieNieCardRenderer.uiColor(hex: 0x121015)
                self.inkPrimary = NieNieCardRenderer.uiColor(hex: 0xF4F1EA)
                self.inkSecondary = NieNieCardRenderer.uiColor(hex: 0xC6C0B8)
                self.inkMuted = NieNieCardRenderer.uiColor(hex: 0x9F9890)
                self.meterMuted = NieNieCardRenderer.uiColor(hex: 0xA8A098)
                self.accentGold = NieNieCardRenderer.uiColor(hex: 0xD8A85C)
                self.accentGoldText = NieNieCardRenderer.uiColor(hex: 0xE6BC76)
                self.frostCyan = NieNieCardRenderer.uiColor(hex: 0x78C7D4)
                self.frostCyanText = NieNieCardRenderer.uiColor(hex: 0x8ED5E0)
                self.rubyCoral = NieNieCardRenderer.uiColor(hex: 0xD96857)
                self.mintJade = NieNieCardRenderer.uiColor(hex: 0x68B88E)
                self.mintJadeText = NieNieCardRenderer.uiColor(hex: 0x7ECAA2)
                self.hairline = NieNieCardRenderer.uiColor(hex: 0xF4F1EA, alpha: 0.12)
                self.goldHairline = NieNieCardRenderer.uiColor(hex: 0xD8A85C, alpha: 0.38)
                self.sealCrimson = NieNieCardRenderer.uiColor(hex: 0xC44536)
            } else {
                self.canvas = NieNieCardRenderer.uiColor(hex: 0xF6F3ED)
                self.card = NieNieCardRenderer.uiColor(hex: 0xFFFDF9)
                self.surfaceElevated = NieNieCardRenderer.uiColor(hex: 0xECE6DC)
                self.surfaceSubtle = NieNieCardRenderer.uiColor(hex: 0xE2DAD0)
                self.meterWellSurface = NieNieCardRenderer.uiColor(hex: 0x191614)
                self.inkPrimary = NieNieCardRenderer.uiColor(hex: 0x191614)
                self.inkSecondary = NieNieCardRenderer.uiColor(hex: 0x4E4742)
                self.inkMuted = NieNieCardRenderer.uiColor(hex: 0x615953)
                self.meterMuted = NieNieCardRenderer.uiColor(hex: 0xADA59C)
                self.accentGold = NieNieCardRenderer.uiColor(hex: 0x9F6E24)
                self.accentGoldText = NieNieCardRenderer.uiColor(hex: 0x7A5216)
                self.frostCyan = NieNieCardRenderer.uiColor(hex: 0x2A7B8C)
                self.frostCyanText = NieNieCardRenderer.uiColor(hex: 0x1F606E)
                self.rubyCoral = NieNieCardRenderer.uiColor(hex: 0xB54B3A)
                self.mintJade = NieNieCardRenderer.uiColor(hex: 0x3D7A5A)
                self.mintJadeText = NieNieCardRenderer.uiColor(hex: 0x2D6046)
                self.hairline = NieNieCardRenderer.uiColor(hex: 0x191614, alpha: 0.12)
                self.goldHairline = NieNieCardRenderer.uiColor(hex: 0x9F6E24, alpha: 0.36)
                self.sealCrimson = NieNieCardRenderer.uiColor(hex: 0xA62E24)
            }
        }
    }
}
