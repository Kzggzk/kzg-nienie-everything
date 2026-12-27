import CoreGraphics
import Foundation
import SceneKit
import UIKit
import os

// MARK: - Specimen Surface Styles & Material Presets

/// Physical tactile surface microstructure styles for all 34 ASMR specimens.
public enum SpecimenSurfaceStyle: String, CaseIterable, Hashable, Sendable {
    /// Glistening frosted fruit skin dusted with sparkling rime ice micro-crystals.
    case frostedFruit
    /// Hand-carved translucent cocktail crystal ice with internal frost striations.
    case crystalIce
    /// Ultra-glossy candied sugar glass / caramelized crème brûlée crust.
    case sugarGlaze
    /// Geometric hexagonal beeswax cell lattice holding glistening amber honey pools.
    case honeycombWax
    /// Ultra-matte compacted magnesium-carbonate chalk & velvet pressed powder.
    case chalkPowder
    /// Golden toasted blistered sourdough / laminated pastry crust with flour creases.
    case blisteredCrust
    /// Silky cold-process swirled artisan soap bar with delicate botanical flecks.
    case artisanSoap
    /// Cohesive micro-granular kinetic sand & fine mineral clay grains.
    case kineticSand
    /// Crisp plant epidermis with directional vascular veins and water-turgor pores.
    case crispBotanical
    /// Ultra-porous dry Oasis floral foam cellular sponge matrix.
    case floralFoam
    /// Kiln-fired satin-gloss eggshell porcelain & delicate macaron meringue shell.
    case ceramicGlaze
    /// Angular cleaved quartz / crystal mineral facets & flaky sea-salt prisms.
    case crystalMineral
    /// Translucent glossy LDPE bubble-wrap air film & floam slime membrane.
    case glossyPolymer
    /// Rich molten stamped sealing wax & satin-matte tempered dark cacao.
    case waxSeal
}

/// Procedural physically-based material presets for the 3D NieNie ASMR studio, tools, and 34 specimens.
public enum ASMRMaterialPreset: Hashable, Sendable {
    // Studio Acoustic Surfaces
    case midnightSlate
    case kyotoHinoki
    case carraraMarble
    case velvetBooth

    // Tactile Studio Tools
    case damascusSteel
    case antiqueBrass
    case oiledWalnut

    // Parameterized Specimen Surface with Dynamic Fracture Fissures
    case specimen(
        baseHex: UInt32,
        innerHex: UInt32,
        wetness: Double,
        crackIntensity: Double,
        style: SpecimenSurfaceStyle
    )

    // MARK: - Convenience Specimen Preset Factories

    public static func frostedFruit(
        baseHex: UInt32 = 0x357A3B,
        innerHex: UInt32 = 0x6E9C5C,
        wetness: Double = 0.65,
        crackIntensity: Double = 0.0
    ) -> ASMRMaterialPreset {
        .specimen(baseHex: baseHex, innerHex: innerHex, wetness: wetness, crackIntensity: crackIntensity, style: .frostedFruit)
    }

    public static func crystalIce(
        baseHex: UInt32 = 0x2C5A6E,
        innerHex: UInt32 = 0xDDF6FF,
        wetness: Double = 0.55,
        crackIntensity: Double = 0.0
    ) -> ASMRMaterialPreset {
        .specimen(baseHex: baseHex, innerHex: innerHex, wetness: wetness, crackIntensity: crackIntensity, style: .crystalIce)
    }

    public static func sugarGlaze(
        baseHex: UInt32 = 0x9B2320,
        innerHex: UInt32 = 0xC18D40,
        wetness: Double = 0.35,
        crackIntensity: Double = 0.0
    ) -> ASMRMaterialPreset {
        .specimen(baseHex: baseHex, innerHex: innerHex, wetness: wetness, crackIntensity: crackIntensity, style: .sugarGlaze)
    }

    public static func honeycombWax(
        baseHex: UInt32 = 0xA86512,
        innerHex: UInt32 = 0x5E2906,
        wetness: Double = 0.85,
        crackIntensity: Double = 0.0
    ) -> ASMRMaterialPreset {
        .specimen(baseHex: baseHex, innerHex: innerHex, wetness: wetness, crackIntensity: crackIntensity, style: .honeycombWax)
    }

    public static func chalkPowder(
        baseHex: UInt32 = 0xB8B4AC,
        innerHex: UInt32 = 0xCCC8C0,
        wetness: Double = 0.0,
        crackIntensity: Double = 0.0
    ) -> ASMRMaterialPreset {
        .specimen(baseHex: baseHex, innerHex: innerHex, wetness: wetness, crackIntensity: crackIntensity, style: .chalkPowder)
    }

    public static func blisteredCrust(
        baseHex: UInt32 = 0x9C5C24,
        innerHex: UInt32 = 0xC6B28E,
        wetness: Double = 0.05,
        crackIntensity: Double = 0.0
    ) -> ASMRMaterialPreset {
        .specimen(baseHex: baseHex, innerHex: innerHex, wetness: wetness, crackIntensity: crackIntensity, style: .blisteredCrust)
    }

    public static func artisanSoap(
        baseHex: UInt32 = 0x6B4B96,
        innerHex: UInt32 = 0x9B80C4,
        wetness: Double = 0.12,
        crackIntensity: Double = 0.0
    ) -> ASMRMaterialPreset {
        .specimen(baseHex: baseHex, innerHex: innerHex, wetness: wetness, crackIntensity: crackIntensity, style: .artisanSoap)
    }

    public static func kineticSand(
        baseHex: UInt32 = 0x9B764E,
        innerHex: UInt32 = 0xBC9A70,
        wetness: Double = 0.18,
        crackIntensity: Double = 0.0
    ) -> ASMRMaterialPreset {
        .specimen(baseHex: baseHex, innerHex: innerHex, wetness: wetness, crackIntensity: crackIntensity, style: .kineticSand)
    }

    public static func crispBotanical(
        baseHex: UInt32 = 0x2B6A32,
        innerHex: UInt32 = 0x8EB87A,
        wetness: Double = 0.55,
        crackIntensity: Double = 0.0
    ) -> ASMRMaterialPreset {
        .specimen(baseHex: baseHex, innerHex: innerHex, wetness: wetness, crackIntensity: crackIntensity, style: .crispBotanical)
    }

    public static func floralFoam(
        baseHex: UInt32 = 0x356944,
        innerHex: UInt32 = 0x1E4229,
        wetness: Double = 0.0,
        crackIntensity: Double = 0.0
    ) -> ASMRMaterialPreset {
        .specimen(baseHex: baseHex, innerHex: innerHex, wetness: wetness, crackIntensity: crackIntensity, style: .floralFoam)
    }

    public static func ceramicGlaze(
        baseHex: UInt32 = 0xB8B2A8,
        innerHex: UInt32 = 0x989084,
        wetness: Double = 0.10,
        crackIntensity: Double = 0.0
    ) -> ASMRMaterialPreset {
        .specimen(baseHex: baseHex, innerHex: innerHex, wetness: wetness, crackIntensity: crackIntensity, style: .ceramicGlaze)
    }

    public static func crystalMineral(
        baseHex: UInt32 = 0xA87686,
        innerHex: UInt32 = 0xD2A4B4,
        wetness: Double = 0.15,
        crackIntensity: Double = 0.0
    ) -> ASMRMaterialPreset {
        .specimen(baseHex: baseHex, innerHex: innerHex, wetness: wetness, crackIntensity: crackIntensity, style: .crystalMineral)
    }

    public static func glossyPolymer(
        baseHex: UInt32 = 0x446777,
        innerHex: UInt32 = 0x6D90A8,
        wetness: Double = 0.35,
        crackIntensity: Double = 0.0
    ) -> ASMRMaterialPreset {
        .specimen(baseHex: baseHex, innerHex: innerHex, wetness: wetness, crackIntensity: crackIntensity, style: .glossyPolymer)
    }

    public static func waxSeal(
        baseHex: UInt32 = 0x7A1822,
        innerHex: UInt32 = 0x4C0D14,
        wetness: Double = 0.10,
        crackIntensity: Double = 0.0
    ) -> ASMRMaterialPreset {
        .specimen(baseHex: baseHex, innerHex: innerHex, wetness: wetness, crackIntensity: crackIntensity, style: .waxSeal)
    }

    // MARK: - Domain Mapping Helpers

    public static func studioPreset(for studio: StudioEnvironment) -> ASMRMaterialPreset {
        switch studio {
        case .midnightSlate: return .midnightSlate
        case .kyotoHinoki: return .kyotoHinoki
        case .patisserieMarble: return .carraraMarble
        case .velvetBooth: return .velvetBooth
        }
    }

    public static func toolPreset(for tool: TactileTool) -> ASMRMaterialPreset {
        switch tool {
        case .hinokiKnife, .carvingBlade, .burstPop:
            return .damascusSteel
        case .brassSpoon, .pinchCrush:
            return .antiqueBrass
        case .walnutRoller:
            return .oiledWalnut
        }
    }

    public static func surfaceStyle(for specimen: ASMRSpecimen) -> SpecimenSurfaceStyle {
        switch specimen.geometryKind {
        case .frostedGrape, .strawberry, .berryCluster, .passionfruit:
            return .frostedFruit
        case .crystalCube, .iciclePrism:
            return .crystalIce
        case .hawthornSkewer, .cremeBruleeDish, .chocolateDome, .honeyJelly:
            return .sugarGlaze
        case .honeycombHex:
            return .honeycombWax
        case .powderCompact, .chalkBlock:
            return .chalkPowder
        case .baguetteLoaf, .croissant:
            return .blisteredCrust
        case .soapBar:
            return .artisanSoap
        case .sandBrick, .wetClayBrick:
            return .kineticSand
        case .mapleLeaf, .cucumber, .apple, .lotusPod, .mangoSlices:
            return .crispBotanical
        case .floralFoam:
            return .floralFoam
        case .porcelainBowl, .macaron, .macadamiaNut:
            return .ceramicGlaze
        case .saltBlock, .kohakutouJewel, .quartzGeode:
            return .crystalMineral
        case .bubbleSheet, .floamSlime:
            return .glossyPolymer
        case .cacaoBar, .waxSeal:
            return .waxSeal
        }
    }
}

// MARK: - Immutable Procedural PBR Texture Bundle

/// Immutable bundle of procedural PBR maps (`diffuse` in sRGB, linear tangent-space `normal`,
/// linear Gray8 `roughness`) plus grounded SceneKit optical parameters.
public struct ASMRPBRTextureSet: Sendable {
    public let diffuse: UIImage
    public let normal: UIImage
    public let roughness: UIImage
    public let metalness: CGFloat
    public let normalIntensity: CGFloat
    public let fresnelExponent: CGFloat
    public let transparency: CGFloat
    public let clearCoatIntensity: CGFloat
    public let writesToDepthBuffer: Bool
    public let wrapRepeat: Float
    public let resolution: Int

    public init(
        diffuse: UIImage,
        normal: UIImage,
        roughness: UIImage,
        metalness: CGFloat,
        normalIntensity: CGFloat,
        fresnelExponent: CGFloat = 1.45,
        transparency: CGFloat = 1.0,
        clearCoatIntensity: CGFloat = 0.0,
        writesToDepthBuffer: Bool = true,
        wrapRepeat: Float = 1.0,
        resolution: Int
    ) {
        self.diffuse = diffuse
        self.normal = normal
        self.roughness = roughness
        self.metalness = metalness
        self.normalIntensity = min(max(normalIntensity, 0.08), 0.32)
        self.fresnelExponent = fresnelExponent
        self.transparency = min(max(transparency, 0.25), 1.0)
        self.clearCoatIntensity = min(max(clearCoatIntensity, 0.0), 1.0)
        self.writesToDepthBuffer = writesToDepthBuffer
        self.wrapRepeat = wrapRepeat
        self.resolution = resolution
    }
}

// MARK: - Grounded Photorealistic PBR Material Synthesizer

/// Thread-safe, zero-asset procedural PBR texture synthesizer with bounded `<= 16`-entry LRU cache (`< 42 MB`).
///
/// Photorealism Invariants:
/// - **sRGB diffuse / linear data**: Diffuse `CGImage` maps are strictly tagged `CGColorSpace.sRGB`;
///   normal maps (`DeviceRGB`) and roughness maps (`DeviceGray`) remain strictly linear.
/// - **Grounded physical albedos**: Luminance and chroma are anchored in deep, jewel-rich physical ranges so highlights
///   never wash out to flat white or neon yellow under HDR studio lighting.
/// - **Controlled surface relief**: `normalIntensity` is strictly bounded to `0.08...0.32`.
/// - **Dynamic 5-stage dual-tone Voronoi fracture fissures**: Quantized buckets `0, 1, 2, 3, 4` draw contrasting
///   dark canyon crevices paired with crisp specular/frosted highlight bevel lips directly into diffuse, normal, and roughness maps.
public enum ProceduralASMRTextures {

    // MARK: - Bounded LRU Cache (`<= 16` Entries, `< 42 MB` Ceiling)

    private struct CacheKey: Hashable, Sendable {
        enum Kind: Hashable, Sendable {
            case midnightSlate
            case kyotoHinoki
            case carraraMarble
            case velvetBooth
            case damascusSteel
            case antiqueBrass
            case oiledWalnut
            case specimen(
                baseHex: UInt32,
                innerHex: UInt32,
                wetnessBucket: Int,
                crackBucket: Int,
                style: SpecimenSurfaceStyle
            )
            case specimenInner(
                innerHex: UInt32,
                baseHex: UInt32,
                wetnessBucket: Int,
                style: SpecimenSurfaceStyle
            )
        }

        let kind: Kind
        let resolution: Int

        init(preset: ASMRMaterialPreset, resolution: Int) {
            self.resolution = resolution
            switch preset {
            case .midnightSlate:
                self.kind = .midnightSlate
            case .kyotoHinoki:
                self.kind = .kyotoHinoki
            case .carraraMarble:
                self.kind = .carraraMarble
            case .velvetBooth:
                self.kind = .velvetBooth
            case .damascusSteel:
                self.kind = .damascusSteel
            case .antiqueBrass:
                self.kind = .antiqueBrass
            case .oiledWalnut:
                self.kind = .oiledWalnut
            case let .specimen(baseHex, innerHex, wetness, crackIntensity, style):
                let safeWet = clamp01(wetness)
                let wetBucket = min(max(Int((safeWet * 4.0).rounded()), 0), 4)
                let cBucket = ProceduralASMRTextures.crackBucket(for: crackIntensity)
                self.kind = .specimen(
                    baseHex: baseHex & 0x00FF_FFFF,
                    innerHex: innerHex & 0x00FF_FFFF,
                    wetnessBucket: wetBucket,
                    crackBucket: cBucket,
                    style: style
                )
            }
        }

        init(innerSpecimen: ASMRSpecimen, style: SpecimenSurfaceStyle, resolution: Int) {
            self.resolution = resolution
            let safeWet = clamp01(innerSpecimen.wetness)
            let wetBucket = min(max(Int((safeWet * 4.0).rounded()), 0), 4)
            self.kind = .specimenInner(
                innerHex: innerSpecimen.innerHex & 0x00FF_FFFF,
                baseHex: innerSpecimen.primaryHex & 0x00FF_FFFF,
                wetnessBucket: wetBucket,
                style: style
            )
        }
    }

    private struct CacheState: Sendable {
        var entries: [CacheKey: ASMRPBRTextureSet] = [:]
        var lruOrder: [CacheKey] = []
        /// Hard LRU cap: 16 sets * 2.25 MB (512x512 RGBA diffuse + RGBA normal + Gray8 roughness) = 36.0 MB (< 42 MB).
        let maxEntries: Int = 16
    }

    private static let cacheLock = OSAllocatedUnfairLock<CacheState>(initialState: CacheState())

    // MARK: - Public API

    /// Quantizes continuous `crackIntensity` (`0...1`) into 5 cache-friendly visual fracture buckets (`0, 1, 2, 3, 4`),
    /// aligned identically with `TactileSessionState.visualCrackBucket`.
    public static func crackBucket(for crackIntensity: Double) -> Int {
        let c = clamp01(crackIntensity)
        if c >= 0.88 { return 4 }
        if c >= 0.65 { return 3 }
        if c >= 0.40 { return 2 }
        if c >= 0.16 { return 1 }
        return 0
    }

    /// Creates and returns a freshly configured physically-based `SCNMaterial` for the given preset.
    public static func makePBRMaterial(
        preset: ASMRMaterialPreset,
        quality: Int = 1
    ) -> SCNMaterial {
        let material = SCNMaterial()
        configurePBRMaterial(material, preset: preset, quality: quality)
        return material
    }

    /// Convenience overload accepting `GraphicsQualityTier` directly.
    public static func makePBRMaterial(
        preset: ASMRMaterialPreset,
        tier: GraphicsQualityTier
    ) -> SCNMaterial {
        makePBRMaterial(preset: preset, quality: tier.qualityIndex)
    }

    /// Configures an existing `SCNMaterial` in place with sRGB diffuse, linear normal, and linear roughness maps.
    public static func configurePBRMaterial(
        _ material: SCNMaterial,
        preset: ASMRMaterialPreset,
        quality: Int = 1
    ) {
        let set = textureSet(for: preset, quality: quality)
        apply(textureSet: set, to: material, quality: quality)
    }

    /// Convenience overload accepting `GraphicsQualityTier` directly.
    public static func configurePBRMaterial(
        _ material: SCNMaterial,
        preset: ASMRMaterialPreset,
        tier: GraphicsQualityTier
    ) {
        configurePBRMaterial(material, preset: preset, quality: tier.qualityIndex)
    }

    /// Creates a photorealistic specimen `SCNMaterial` with dynamic 5-stage visual fracture fissures
    /// (quantized across buckets `0...4` as `crackIntensity` rises from `0.0` to `1.0`).
    public static func makeSpecimenMaterial(
        for specimen: ASMRSpecimen,
        crackIntensity: Double = 0.0,
        quality: Int = 1
    ) -> SCNMaterial {
        let material = SCNMaterial()
        configureSpecimenMaterial(material, for: specimen, crackIntensity: crackIntensity, quality: quality)
        return material
    }

    /// Creates a contrasting photorealistic interior flesh / crystal cleavage `SCNMaterial`
    /// using `specimen.innerHex` and wet juicy / crystalline / porous physical shading so fractured
    /// 3D shards reveal authentic inner faces when crushed, sliced, or carved.
    public static func makeSpecimenInnerMaterial(
        for specimen: ASMRSpecimen,
        quality: Int = 1
    ) -> SCNMaterial {
        let style = ASMRMaterialPreset.surfaceStyle(for: specimen)
        let resolution = resolutionForQuality(quality)
        let key = CacheKey(innerSpecimen: specimen, style: style, resolution: resolution)

        let set: ASMRPBRTextureSet
        if let cached = fetchFromCache(key: key) {
            set = cached
        } else {
            let wetBucket = min(max(Int((clamp01(specimen.wetness) * 4.0).rounded()), 0), 4)
            let qWet = Float(wetBucket) * 0.25
            let generated = synthesizeSpecimenInnerTextureSet(
                size: resolution,
                innerHex: specimen.innerHex & 0x00FF_FFFF,
                baseHex: specimen.primaryHex & 0x00FF_FFFF,
                wetness: qWet,
                style: style
            )
            insertIntoCache(key: key, value: generated)
            set = generated
        }

        let material = SCNMaterial()
        apply(textureSet: set, to: material, quality: quality)
        material.emission.contents = UIColor.black
        material.emission.intensity = 0.0
        return material
    }

    /// Fast in-place specimen material update (ideal for 60fps fracture progression without reallocating `SCNMaterial`).
    public static func configureSpecimenMaterial(
        _ material: SCNMaterial,
        for specimen: ASMRSpecimen,
        crackIntensity: Double = 0.0,
        quality: Int = 1
    ) {
        let style = ASMRMaterialPreset.surfaceStyle(for: specimen)
        let safeCrack = clamp01(crackIntensity)
        let preset = ASMRMaterialPreset.specimen(
            baseHex: specimen.primaryHex,
            innerHex: specimen.innerHex,
            wetness: specimen.wetness,
            crackIntensity: safeCrack,
            style: style
        )
        let set = textureSet(for: preset, quality: quality)
        apply(textureSet: set, to: material, quality: quality)

        // Subtle continuous normal relief modulation within [0.08, 0.32] as fissures deepen
        let boostedNormal = min(max(set.normalIntensity + CGFloat(safeCrack * 0.06), 0.08), 0.32)
        material.normal.intensity = boostedNormal

        // Strictly zero uniform emission washout so dual-tone cracks and grounded PBR shading stay razor-crisp
        material.emission.contents = UIColor.black
        material.emission.intensity = 0.0
    }

    /// Creates the grounded physically-based `SCNMaterial` for any of the 6 tactile tools (`Damascus`, `Brass`, `Walnut`).
    public static func makeToolMaterial(
        for tool: TactileTool,
        quality: Int = 1
    ) -> SCNMaterial {
        makePBRMaterial(preset: ASMRMaterialPreset.toolPreset(for: tool), quality: quality)
    }

    /// Convenience factory mapping a `StudioEnvironment` to its grounded acoustic surface `SCNMaterial`.
    public static func makeStudioSurfaceMaterial(
        for studio: StudioEnvironment,
        quality: Int = 1
    ) -> SCNMaterial {
        makePBRMaterial(preset: ASMRMaterialPreset.studioPreset(for: studio), quality: quality)
    }

    /// Returns (or generates & caches) the procedural `ASMRPBRTextureSet` for the given preset and quality tier.
    public static func textureSet(for preset: ASMRMaterialPreset, quality: Int = 1) -> ASMRPBRTextureSet {
        let resolution = resolutionForQuality(quality)
        let key = CacheKey(preset: preset, resolution: resolution)

        if let cached = fetchFromCache(key: key) {
            return cached
        }

        let generated = synthesizeTextureSet(for: preset, resolution: resolution)
        insertIntoCache(key: key, value: generated)
        return generated
    }

    /// Evicts all cached procedural PBR textures (e.g., on memory warning or scene teardown).
    public static func clearCache() {
        cacheLock.withLock { state in
            state.entries.removeAll(keepingCapacity: false)
            state.lruOrder.removeAll(keepingCapacity: false)
        }
    }

    /// Current number of cached PBR texture sets (`<= 16`).
    public static func cachedTextureSetCount() -> Int {
        cacheLock.withLock { state in
            state.entries.count
        }
    }

    /// Approximate total pixel-buffer memory footprint in megabytes currently held in the texture cache (`< 42 MB`).
    public static func estimatedCacheMemoryMB() -> Double {
        cacheLock.withLock { state in
            var totalBytes = 0
            for set in state.entries.values {
                let pixels = set.resolution * set.resolution
                // RGBA diffuse (4B) + RGBA normal (4B) + Gray8 roughness (1B) = 9 bytes/pixel
                totalBytes += pixels * 9
            }
            return Double(totalBytes) / (1024.0 * 1024.0)
        }
    }

    // MARK: - Private Cache Operations

    private static func resolutionForQuality(_ quality: Int) -> Int {
        // .eco30 (quality <= 0) -> 256x256; .balanced60 (1) & .studioAA (2) -> 512x512
        quality <= 0 ? 256 : 512
    }

    private static func fetchFromCache(key: CacheKey) -> ASMRPBRTextureSet? {
        cacheLock.withLock { state in
            guard let existing = state.entries[key] else { return nil }
            if let idx = state.lruOrder.firstIndex(of: key) {
                state.lruOrder.remove(at: idx)
            }
            state.lruOrder.append(key)
            return existing
        }
    }

    private static func insertIntoCache(key: CacheKey, value: ASMRPBRTextureSet) {
        cacheLock.withLock { state in
            state.entries[key] = value
            if let idx = state.lruOrder.firstIndex(of: key) {
                state.lruOrder.remove(at: idx)
            }
            state.lruOrder.append(key)

            while state.lruOrder.count > state.maxEntries {
                let evictedKey = state.lruOrder.removeFirst()
                state.entries.removeValue(forKey: evictedKey)
            }
        }
    }

    // MARK: - SceneKit Material Application

    private static func apply(textureSet set: ASMRPBRTextureSet, to material: SCNMaterial, quality: Int) {
        material.lightingModel = .physicallyBased
        material.diffuse.contents = set.diffuse
        material.normal.contents = set.normal
        material.normal.intensity = min(max(set.normalIntensity, 0.08), 0.32)
        material.roughness.contents = set.roughness
        material.roughness.intensity = 1.0
        material.metalness.contents = NSNumber(value: Double(set.metalness))
        material.fresnelExponent = set.fresnelExponent
        material.clearCoat.contents = NSNumber(value: Double(set.clearCoatIntensity))
        material.clearCoat.intensity = set.clearCoatIntensity > 0.001 ? 1.0 : 0.0
        material.clearCoatRoughness.contents = NSNumber(value: 0.09)

        if set.transparency < 0.99 {
            material.transparency = set.transparency
            material.transparencyMode = .aOne
            material.blendMode = .alpha
            material.writesToDepthBuffer = set.writesToDepthBuffer
            material.isDoubleSided = false
        } else {
            material.transparency = 1.0
            material.transparencyMode = .aOne
            material.blendMode = .alpha
            material.writesToDepthBuffer = true
            material.isDoubleSided = false
        }

        let maxAnisotropy: CGFloat = quality >= 2 ? 8.0 : (quality == 1 ? 4.0 : 1.0)
        let mipMode: SCNFilterMode = quality <= 0 ? .nearest : .linear
        let repeatTransform = SCNMatrix4MakeScale(set.wrapRepeat, set.wrapRepeat, 1.0)

        let properties = [material.diffuse, material.normal, material.roughness]
        for prop in properties {
            prop.wrapS = .repeat
            prop.wrapT = .repeat
            prop.minificationFilter = .linear
            prop.magnificationFilter = .linear
            prop.mipFilter = mipMode
            prop.maxAnisotropy = maxAnisotropy
            prop.contentsTransform = repeatTransform
        }
    }

    // MARK: - Master Synthesizer Dispatch

    private static func synthesizeTextureSet(for preset: ASMRMaterialPreset, resolution size: Int) -> ASMRPBRTextureSet {
        switch preset {
        case .midnightSlate:
            return generateMidnightSlate(size: size)
        case .kyotoHinoki:
            // Rich warm honey-cedar Japanese cypress planks (#9A6E44 .. #B4895A, roughness 0.56..0.68) — never clips white
            return generateWood(
                size: size,
                seed: 207,
                heartRGB: (0.604, 0.431, 0.267),
                springRGB: (0.706, 0.537, 0.353),
                poreRGB: (0.431, 0.282, 0.149),
                roughRange: (0.56, 0.68),
                metalness: 0.01,
                normalStrength: 0.38,
                normalIntensity: 0.17,
                knotCount: 1,
                ringFrequency: 5.5,
                plankCount: 4,
                wrapRepeat: 2.0
            )
        case .carraraMarble:
            return generateCarraraMarble(size: size)
        case .velvetBooth:
            return generateVelvetBooth(size: size)
        case .damascusSteel:
            return generateDamascusSteel(size: size)
        case .antiqueBrass:
            return generateAntiqueBrass(size: size)
        case .oiledWalnut:
            return generateWood(
                size: size,
                seed: 101,
                heartRGB: (0.125, 0.071, 0.039),
                springRGB: (0.212, 0.129, 0.078),
                poreRGB: (0.071, 0.039, 0.020),
                roughRange: (0.54, 0.68),
                metalness: 0.02,
                normalStrength: 0.46,
                normalIntensity: 0.22,
                knotCount: 2,
                ringFrequency: 6.0,
                plankCount: 0,
                wrapRepeat: 1.5
            )
        case let .specimen(baseHex, innerHex, wetness, crackIntensity, style):
            let wetBucket = min(max(Int((clamp01(wetness) * 4.0).rounded()), 0), 4)
            let qWet = Float(wetBucket) * 0.25
            let cBucket = crackBucket(for: crackIntensity)
            return generateSpecimenSurface(
                size: size,
                baseHex: baseHex & 0x00FF_FFFF,
                innerHex: innerHex & 0x00FF_FFFF,
                wetness: qWet,
                crackBucket: cBucket,
                style: style
            )
        }
    }

    // MARK: - Studio Surface Generators

    private static func generateMidnightSlate(size: Int) -> ASMRPBRTextureSet {
        let count = size * size
        var diffuse = [UInt8](repeating: 255, count: count * 4)
        var roughness = [UInt8](repeating: 194, count: count)
        var height = [Float](repeating: 0.5, count: count)

        let invSize = 1.0 / Float(size)
        let seed: UInt32 = 401
        // Rich dark charcoal obsidian slate (#1A1D24 to #252A34) with matte honed roughness (0.68...0.82)
        // so emerald grapes, glacier crystal ice, and mint Oasis foam pop without silver-grey glare.
        let cleftRGB: (Float, Float, Float) = (0.078, 0.090, 0.114)
        let deepRGB: (Float, Float, Float) = (0.102, 0.114, 0.141)
        let midRGB: (Float, Float, Float) = (0.145, 0.165, 0.204)
        let micaRGB: (Float, Float, Float) = (0.180, 0.204, 0.251)

        for y in 0..<size {
            let v = Float(y) * invSize
            let row = y * size
            for x in 0..<size {
                let u = Float(x) * invSize
                let strata = tileableValueNoise(u: u, v: v, periodX: 3, periodY: 8, seed: seed)
                let cleft = tileableValueNoise(u: u, v: v, periodX: 10, periodY: 18, seed: seed &+ 19)
                let micro = tileableValueNoise(u: u, v: v, periodX: 56, periodY: 56, seed: seed &+ 37)
                let grain = tileableValueNoise(u: u, v: v, periodX: 112, periodY: 112, seed: seed &+ 61)

                let ledge = smoothstep(0.28, 0.72, strata * 0.62 + cleft * 0.38)
                let mixVal = clampUnitFloat(ledge * 0.62 + micro * 0.24 + grain * 0.14)
                var r = lerp(deepRGB.0, midRGB.0, mixVal)
                var g = lerp(deepRGB.1, midRGB.1, mixVal)
                var b = lerp(deepRGB.2, midRGB.2, mixVal)

                // Deep obsidian stone crevice contrast
                let fissure = smoothstep(0.32, 0.08, cleft) * 0.42
                r = lerp(r, cleftRGB.0, fissure)
                g = lerp(g, cleftRGB.1, fissure)
                b = lerp(b, cleftRGB.2, fissure)

                // Ultra-restrained dark mineral micro-fleck (zero pale silver-grey sheen)
                let glint = hashFloat(x: x >> 1, y: y >> 1, seed: seed &+ 71)
                let mica: Float = glint > 0.989 ? (glint - 0.989) * 24.0 : 0.0
                if mica > 0.0 {
                    r = lerp(r, micaRGB.0, mica * 0.32)
                    g = lerp(g, micaRGB.1, mica * 0.32)
                    b = lerp(b, micaRGB.2, mica * 0.32)
                }

                let idx = row + x
                let p4 = idx * 4
                diffuse[p4] = toByte(r)
                diffuse[p4 + 1] = toByte(g)
                diffuse[p4 + 2] = toByte(b)
                diffuse[p4 + 3] = 255

                height[idx] = clampUnitFloat(0.42 + ledge * 0.30 - fissure * 0.14 + (micro - 0.5) * 0.14 + (grain - 0.5) * 0.08)
                let rough = clampFloat(0.71 + (1.0 - ledge) * 0.09 + fissure * 0.05 + (micro - 0.5) * 0.06 - mica * 0.04, min: 0.68, max: 0.82)
                roughness[idx] = toByte(rough)
            }
        }

        return ASMRPBRTextureSet(
            diffuse: makeRGBAImage(bytes: diffuse, width: size, height: size, isSRGB: true),
            normal: makeNormalMapImage(fromHeight: height, width: size, height: size, strength: 0.42),
            roughness: makeGrayscaleImage(bytes: roughness, width: size, height: size),
            metalness: 0.01,
            normalIntensity: 0.16,
            fresnelExponent: 1.10,
            wrapRepeat: 2.0,
            resolution: size
        )
    }

    private static func generateCarraraMarble(size: Int) -> ASMRPBRTextureSet {
        let count = size * size
        var diffuse = [UInt8](repeating: 255, count: count * 4)
        var roughness = [UInt8](repeating: 82, count: count)
        var height = [Float](repeating: 0.5, count: count)

        let invSize = 1.0 / Float(size)
        let twoPi: Float = 6.2831853
        let seed: UInt32 = 509
        // Grounded sculptural warm-cool Carrara stone (#C4C0B8 base, #B2AEA5 mid) with #7C7872 & #5F5C58 grey veining
        let stoneLight: (Float, Float, Float) = (0.769, 0.753, 0.722)
        let stoneMid: (Float, Float, Float) = (0.698, 0.682, 0.647)
        let veinMid: (Float, Float, Float) = (0.486, 0.471, 0.447)
        let veinDeep: (Float, Float, Float) = (0.373, 0.361, 0.345)

        for y in 0..<size {
            let v = Float(y) * invSize
            let row = y * size
            for x in 0..<size {
                let u = Float(x) * invSize
                let warp1 = tileableValueNoise(u: u, v: v, periodX: 3, periodY: 3, seed: seed)
                let warp2 = tileableValueNoise(u: u, v: v, periodX: 7, periodY: 7, seed: seed &+ 17)
                let warp3 = tileableValueNoise(u: u, v: v, periodX: 16, periodY: 16, seed: seed &+ 31)
                let warp4 = tileableValueNoise(u: u, v: v, periodX: 32, periodY: 32, seed: seed &+ 53)
                let fbm = warp1 * 0.50 + warp2 * 0.28 + warp3 * 0.14 + warp4 * 0.08

                // Multi-scale organic feathery Italian Carrara mineral veins
                let phase1 = (u * 2.0 + v * 1.0 + fbm * 1.65) * twoPi
                let veinRibbon = powf(max(0.0, 1.0 - abs(fastSin(phase1))), 4.5)
                let veinCore = powf(max(0.0, 1.0 - abs(fastSin(phase1))), 12.0)

                let phase2 = (u * 3.0 - v * 2.0 + fbm * 2.25) * twoPi
                let secondaryVein = powf(max(0.0, 1.0 - abs(fastSin(phase2))), 7.5)
                let capillaryVein = powf(max(0.0, 1.0 - abs(fastSin((u * 5.0 + v * 4.0 + fbm * 2.6) * twoPi))), 14.0)

                // Soft cloudy stone depth — never clips toward pure white
                let cloudMix = clampUnitFloat(0.28 + warp1 * 0.48 + warp2 * 0.24)
                var r = lerp(stoneMid.0, stoneLight.0, cloudMix)
                var g = lerp(stoneMid.1, stoneLight.1, cloudMix)
                var b = lerp(stoneMid.2, stoneLight.2, cloudMix)

                // Soft broad grey mineral bands (#7C7872)
                let midVeinAmt = clampUnitFloat(veinRibbon * 0.56 + secondaryVein * 0.42 + capillaryVein * 0.26)
                r = lerp(r, veinMid.0, midVeinAmt)
                g = lerp(g, veinMid.1, midVeinAmt)
                b = lerp(b, veinMid.2, midVeinAmt)

                // Crisp dark-graphite mineral spine veins (#5F5C58)
                let deepVeinAmt = clampUnitFloat(veinCore * 0.68 + capillaryVein * 0.44)
                r = lerp(r, veinDeep.0, deepVeinAmt)
                g = lerp(g, veinDeep.1, deepVeinAmt)
                b = lerp(b, veinDeep.2, deepVeinAmt)

                let idx = row + x
                let p4 = idx * 4
                diffuse[p4] = toByte(r)
                diffuse[p4 + 1] = toByte(g)
                diffuse[p4 + 2] = toByte(b)
                diffuse[p4 + 3] = 255

                height[idx] = clampUnitFloat(0.52 + (warp3 - 0.5) * 0.06 - veinRibbon * 0.08 - veinCore * 0.12)
                let rough = clampFloat(0.26 + veinRibbon * 0.07 + veinCore * 0.04 + (1.0 - warp2) * 0.04, min: 0.26, max: 0.38)
                roughness[idx] = toByte(rough)
            }
        }

        return ASMRPBRTextureSet(
            diffuse: makeRGBAImage(bytes: diffuse, width: size, height: size, isSRGB: true),
            normal: makeNormalMapImage(fromHeight: height, width: size, height: size, strength: 0.26),
            roughness: makeGrayscaleImage(bytes: roughness, width: size, height: size),
            metalness: 0.01,
            normalIntensity: 0.11,
            fresnelExponent: 1.45,
            wrapRepeat: 2.0,
            resolution: size
        )
    }

    private static func generateVelvetBooth(size: Int) -> ASMRPBRTextureSet {
        let count = size * size
        var diffuse = [UInt8](repeating: 255, count: count * 4)
        var roughness = [UInt8](repeating: 234, count: count)
        var height = [Float](repeating: 0.5, count: count)

        let invSize = 1.0 / Float(size)
        let seed: UInt32 = 613
        // Rich acoustic matte charcoal-plum velvet (#141118 -> #1B1820)
        let deepRGB: (Float, Float, Float) = (0.078, 0.067, 0.094)
        let napRGB: (Float, Float, Float) = (0.106, 0.094, 0.125)

        for y in 0..<size {
            let v = Float(y) * invSize
            let row = y * size
            for x in 0..<size {
                let u = Float(x) * invSize
                let sheen = tileableValueNoise(u: u, v: v, periodX: 3, periodY: 4, seed: seed)
                let weaveU = tileableValueNoise(u: u, v: v, periodX: 64, periodY: 16, seed: seed &+ 13)
                let weaveV = tileableValueNoise(u: u, v: v, periodX: 16, periodY: 64, seed: seed &+ 29)
                let pile = tileableValueNoise(u: u, v: v, periodX: 96, periodY: 96, seed: seed &+ 53)

                let fabricMix = clampUnitFloat(sheen * 0.52 + (weaveU * 0.5 + weaveV * 0.5) * 0.26 + pile * 0.22)
                let r = lerp(deepRGB.0, napRGB.0, fabricMix)
                let g = lerp(deepRGB.1, napRGB.1, fabricMix)
                let b = lerp(deepRGB.2, napRGB.2, fabricMix)

                let idx = row + x
                let p4 = idx * 4
                diffuse[p4] = toByte(r)
                diffuse[p4 + 1] = toByte(g)
                diffuse[p4 + 2] = toByte(b)
                diffuse[p4 + 3] = 255

                height[idx] = clampUnitFloat(0.46 + (pile - 0.5) * 0.28 + (weaveU - weaveV) * 0.14)
                let rough = clampFloat(0.89 + (1.0 - sheen) * 0.05 + (pile - 0.5) * 0.04, min: 0.88, max: 0.96)
                roughness[idx] = toByte(rough)
            }
        }

        return ASMRPBRTextureSet(
            diffuse: makeRGBAImage(bytes: diffuse, width: size, height: size, isSRGB: true),
            normal: makeNormalMapImage(fromHeight: height, width: size, height: size, strength: 0.36),
            roughness: makeGrayscaleImage(bytes: roughness, width: size, height: size),
            metalness: 0.0,
            normalIntensity: 0.15,
            fresnelExponent: 1.65,
            wrapRepeat: 3.0,
            resolution: size
        )
    }

    // MARK: - Tool Material Generators (Damascus Steel, Antique Brass, Oiled Walnut)

    private static func generateDamascusSteel(size: Int) -> ASMRPBRTextureSet {
        let count = size * size
        var diffuse = [UInt8](repeating: 255, count: count * 4)
        var roughness = [UInt8](repeating: 66, count: count)
        var height = [Float](repeating: 0.5, count: count)

        let invSize = 1.0 / Float(size)
        let twoPi: Float = 6.2831853
        let seed: UInt32 = 719
        // Forged 67-layer Japanese Damascus wave steel (#383E47 etched high-carbon <-> #9DA5B0 satin nickel)
        let etchedRGB: (Float, Float, Float) = (0.220, 0.243, 0.278)
        let brightRGB: (Float, Float, Float) = (0.616, 0.647, 0.690)

        for y in 0..<size {
            let v = Float(y) * invSize
            let row = y * size
            for x in 0..<size {
                let u = Float(x) * invSize
                let w1 = tileableValueNoise(u: u, v: v, periodX: 3, periodY: 6, seed: seed)
                let w2 = tileableValueNoise(u: u, v: v, periodX: 8, periodY: 14, seed: seed &+ 23)
                let grind = tileableValueNoise(u: u, v: v, periodX: 96, periodY: 6, seed: seed &+ 47)

                let foldPhase = (v * 14.0 + w1 * 3.2 + w2 * 1.15) * twoPi
                let band = 0.5 + 0.5 * fastSin(foldPhase)
                let crispBand = smoothstep(0.28, 0.72, band)
                let mixVal = clampUnitFloat(crispBand * 0.86 + grind * 0.14)

                let r = lerp(etchedRGB.0, brightRGB.0, mixVal)
                let g = lerp(etchedRGB.1, brightRGB.1, mixVal)
                let b = lerp(etchedRGB.2, brightRGB.2, mixVal)

                let idx = row + x
                let p4 = idx * 4
                diffuse[p4] = toByte(r)
                diffuse[p4 + 1] = toByte(g)
                diffuse[p4 + 2] = toByte(b)
                diffuse[p4 + 3] = 255

                height[idx] = clampUnitFloat(0.46 + crispBand * 0.14 + (grind - 0.5) * 0.08)
                let rough = clampFloat(0.18 + (1.0 - crispBand) * 0.14 + (grind - 0.5) * 0.04, min: 0.16, max: 0.36)
                roughness[idx] = toByte(rough)
            }
        }

        return ASMRPBRTextureSet(
            diffuse: makeRGBAImage(bytes: diffuse, width: size, height: size, isSRGB: true),
            normal: makeNormalMapImage(fromHeight: height, width: size, height: size, strength: 0.30),
            roughness: makeGrayscaleImage(bytes: roughness, width: size, height: size),
            metalness: 0.90,
            normalIntensity: 0.12,
            fresnelExponent: 1.8,
            wrapRepeat: 1.0,
            resolution: size
        )
    }

    private static func generateAntiqueBrass(size: Int) -> ASMRPBRTextureSet {
        let count = size * size
        var diffuse = [UInt8](repeating: 255, count: count * 4)
        var roughness = [UInt8](repeating: 84, count: count)
        var height = [Float](repeating: 0.5, count: count)

        let invSize = 1.0 / Float(size)
        let seed: UInt32 = 823
        let darkRGB: (Float, Float, Float) = (0.455, 0.333, 0.133)
        let lightRGB: (Float, Float, Float) = (0.635, 0.486, 0.227)

        for y in 0..<size {
            let v = Float(y) * invSize
            let row = y * size
            for x in 0..<size {
                let u = Float(x) * invSize
                let brush = tileableValueNoise(u: u, v: v, periodX: 8, periodY: 96, seed: seed)
                let fine = tileableValueNoise(u: u, v: v, periodX: 24, periodY: 128, seed: seed &+ 19)
                let patina = tileableValueNoise(u: u, v: v, periodX: 4, periodY: 4, seed: seed &+ 41)

                let mixVal = clampUnitFloat(brush * 0.48 + fine * 0.24 + patina * 0.28)
                let r = lerp(darkRGB.0, lightRGB.0, mixVal)
                let g = lerp(darkRGB.1, lightRGB.1, mixVal)
                let b = lerp(darkRGB.2, lightRGB.2, mixVal)

                let idx = row + x
                let p4 = idx * 4
                diffuse[p4] = toByte(r)
                diffuse[p4 + 1] = toByte(g)
                diffuse[p4 + 2] = toByte(b)
                diffuse[p4 + 3] = 255

                height[idx] = clampUnitFloat(0.50 + (brush - 0.5) * 0.14 + (fine - 0.5) * 0.08)
                let rough = clampFloat(0.25 + (1.0 - patina) * 0.10 + (1.0 - brush) * 0.05, min: 0.24, max: 0.40)
                roughness[idx] = toByte(rough)
            }
        }

        return ASMRPBRTextureSet(
            diffuse: makeRGBAImage(bytes: diffuse, width: size, height: size, isSRGB: true),
            normal: makeNormalMapImage(fromHeight: height, width: size, height: size, strength: 0.30),
            roughness: makeGrayscaleImage(bytes: roughness, width: size, height: size),
            metalness: 0.86,
            normalIntensity: 0.13,
            fresnelExponent: 1.7,
            wrapRepeat: 1.0,
            resolution: size
        )
    }

    private static func generateWood(
        size: Int,
        seed: UInt32,
        heartRGB: (Float, Float, Float),
        springRGB: (Float, Float, Float),
        poreRGB: (Float, Float, Float),
        roughRange: (Float, Float),
        metalness: CGFloat,
        normalStrength: Float,
        normalIntensity: CGFloat,
        knotCount: Int,
        ringFrequency: Float,
        plankCount: Int = 0,
        wrapRepeat: Float
    ) -> ASMRPBRTextureSet {
        let count = size * size
        var diffuse = [UInt8](repeating: 255, count: count * 4)
        var roughness = [UInt8](repeating: 164, count: count)
        var height = [Float](repeating: 0.5, count: count)

        let invSize = 1.0 / Float(size)
        let twoPi: Float = 6.2831853
        let roughSpan = roughRange.1 - roughRange.0

        for y in 0..<size {
            let v = Float(y) * invSize
            let row = y * size

            var plankIndex = 0
            var plankShift: Float = 0.0
            var plankTone: Float = 1.0
            var seamMask: Float = 0.0
            if plankCount > 0 {
                let pScaled = v * Float(plankCount)
                plankIndex = Int(floor(pScaled)) % plankCount
                let frac = pScaled - floor(pScaled)
                let distEdge = min(frac, 1.0 - frac)
                seamMask = smoothstep(0.022, 0.004, distEdge)
                let pHash = hashFloat(x: plankIndex, y: 17, seed: seed &+ 313)
                plankShift = pHash * 0.65
                plankTone = 0.90 + pHash * 0.16
            }

            for x in 0..<size {
                let u = Float(x) * invSize
                let pu = (u + plankShift).truncatingRemainder(dividingBy: 1.0)

                let warpLow = tileableValueNoise(u: pu, v: v, periodX: 2, periodY: 3, seed: seed)
                let warpMid = tileableValueNoise(u: pu, v: v, periodX: 3, periodY: 6, seed: seed &+ 17)
                let warp = (warpLow - 0.5) * 0.20 + (warpMid - 0.5) * 0.07

                var knotInfluence: Float = 0.0
                if knotCount >= 1 {
                    let du1 = wrappedDelta(pu - 0.31) * 0.90
                    let dv1 = wrappedDelta(v - 0.36) * 2.8
                    knotInfluence += exp(-sqrt(du1 * du1 + dv1 * dv1) * 7.5) * 0.50
                }
                if knotCount >= 2 {
                    let du2 = wrappedDelta(pu - 0.73) * 1.00
                    let dv2 = wrappedDelta(v - 0.74) * 3.1
                    knotInfluence += exp(-sqrt(du2 * du2 + dv2 * dv2) * 8.5) * 0.42
                }

                let archBend = 0.10 * fastSin((pu + warpLow * 0.35) * twoPi)
                let ringPhase = (v + warp + archBend) * ringFrequency + knotInfluence * 1.05 + Float(plankIndex) * 0.37
                let ringWave = 0.5 + 0.5 * fastSin(ringPhase * twoPi)
                let ringSoft = ringWave * ringWave * (3.0 - 2.0 * ringWave)
                let invRing = 1.0 - ringWave
                let latewood = invRing * invRing * invRing

                let fiber = tileableValueNoise(u: pu, v: v, periodX: 5, periodY: 48, seed: seed &+ 31)
                let fine = tileableValueNoise(u: pu, v: v, periodX: 8, periodY: 96, seed: seed &+ 43)
                let microPore = tileableValueNoise(u: pu, v: v, periodX: 10, periodY: 112, seed: seed &+ 53)
                let poreMask: Float = microPore < 0.24 ? (0.24 - microPore) * 3.2 : 0.0

                let fiberBlend = fiber * 0.62 + fine * 0.38
                let grainMix = clampUnitFloat(ringSoft * 0.56 + fiberBlend * 0.32 + warpLow * 0.12)
                var r = lerp(heartRGB.0, springRGB.0, grainMix) * plankTone
                var g = lerp(heartRGB.1, springRGB.1, grainMix) * plankTone
                var b = lerp(heartRGB.2, springRGB.2, grainMix) * plankTone

                let darkBlend = clampUnitFloat(latewood * 0.42 + poreMask * 0.46 + knotInfluence * 0.24 + seamMask * 0.78)
                r = lerp(r, poreRGB.0, darkBlend)
                g = lerp(g, poreRGB.1, darkBlend)
                b = lerp(b, poreRGB.2, darkBlend)

                let idx = row + x
                let p4 = idx * 4
                diffuse[p4] = toByte(r)
                diffuse[p4 + 1] = toByte(g)
                diffuse[p4 + 2] = toByte(b)
                diffuse[p4 + 3] = 255

                height[idx] = clampUnitFloat(0.52 + (ringSoft - 0.5) * 0.14 + (fiberBlend - 0.5) * 0.10 - latewood * 0.08 - poreMask * 0.18 - seamMask * 0.28)
                let roughMix = clampUnitFloat(0.16 + (1.0 - grainMix) * 0.42 + latewood * 0.18 + poreMask * 0.28 + seamMask * 0.24)
                roughness[idx] = toByte(clampFloat(roughRange.0 + roughSpan * roughMix, min: roughRange.0, max: roughRange.1))
            }
        }

        return ASMRPBRTextureSet(
            diffuse: makeRGBAImage(bytes: diffuse, width: size, height: size, isSRGB: true),
            normal: makeNormalMapImage(fromHeight: height, width: size, height: size, strength: normalStrength),
            roughness: makeGrayscaleImage(bytes: roughness, width: size, height: size),
            metalness: metalness,
            normalIntensity: normalIntensity,
            fresnelExponent: 1.3,
            wrapRepeat: wrapRepeat,
            resolution: size
        )
    }

    // MARK: - Unified 14-Style Photorealistic Specimen Generator + 5-Stage Dual-Tone Fracture Fissures

    private static func generateSpecimenSurface(
        size: Int,
        baseHex: UInt32,
        innerHex: UInt32,
        wetness: Float,
        crackBucket: Int,
        style: SpecimenSurfaceStyle
    ) -> ASMRPBRTextureSet {
        let count = size * size
        var diffuse = [UInt8](repeating: 255, count: count * 4)
        var roughness = [UInt8](repeating: 128, count: count)
        var height = [Float](repeating: 0.5, count: count)

        let invSize = 1.0 / Float(size)
        let twoPi: Float = 6.2831853

        // Ground diffuse albedo into rich, deep physical ranges so highlights NEVER clip to white or neon yellow
        let albedoProfile = albedoParameters(for: style)
        let baseRGB = richGroundedAlbedo(
            from: baseHex,
            maxLuma: albedoProfile.maxLuma,
            minLuma: albedoProfile.minLuma,
            satBoost: albedoProfile.satBoost,
            gamma: albedoProfile.gamma
        )
        let innerRGB = richGroundedAlbedo(
            from: innerHex,
            maxLuma: min(0.64, albedoProfile.maxLuma + 0.16),
            minLuma: 0.10,
            satBoost: 1.14,
            gamma: 1.12
        )
        let seed: UInt32 = (baseHex & 0xFFFF) ^ ((innerHex & 0xFFFF) &* 31) ^ styleSeed(for: style)

        // Precompute Voronoi fracture site lattices ONLY when crackBucket > 0 (zero-overhead pristine path)
        let primaryCells = 5
        let secondaryCells = 10
        var pSiteX = [Float]()
        var pSiteY = [Float]()
        var sSiteX = [Float]()
        var sSiteY = [Float]()
        if crackBucket > 0 {
            pSiteX = [Float](repeating: 0.5, count: primaryCells * primaryCells)
            pSiteY = [Float](repeating: 0.5, count: primaryCells * primaryCells)
            for cy in 0..<primaryCells {
                for cx in 0..<primaryCells {
                    let ci = cy * primaryCells + cx
                    pSiteX[ci] = 0.14 + 0.72 * hashFloat(x: cx, y: cy, seed: seed &+ 101)
                    pSiteY[ci] = 0.14 + 0.72 * hashFloat(x: cx, y: cy, seed: seed &+ 211)
                }
            }
            if crackBucket >= 2 {
                sSiteX = [Float](repeating: 0.5, count: secondaryCells * secondaryCells)
                sSiteY = [Float](repeating: 0.5, count: secondaryCells * secondaryCells)
                for cy in 0..<secondaryCells {
                    for cx in 0..<secondaryCells {
                        let ci = cy * secondaryCells + cx
                        sSiteX[ci] = 0.12 + 0.76 * hashFloat(x: cx, y: cy, seed: seed &+ 307)
                        sSiteY[ci] = 0.12 + 0.76 * hashFloat(x: cx, y: cy, seed: seed &+ 419)
                    }
                }
            }
        }

        // Precompute Voronoi crystal/pore sites for crystalMineral & floralFoam
        let microGrid = (style == .floralFoam) ? 18 : ((style == .crystalMineral) ? 8 : 0)
        var mSiteX = [Float]()
        var mSiteY = [Float]()
        if microGrid > 0 {
            mSiteX = [Float](repeating: 0.5, count: microGrid * microGrid)
            mSiteY = [Float](repeating: 0.5, count: microGrid * microGrid)
            for cy in 0..<microGrid {
                for cx in 0..<microGrid {
                    let ci = cy * microGrid + cx
                    mSiteX[ci] = 0.14 + 0.72 * hashFloat(x: cx, y: cy, seed: seed &+ 541)
                    mSiteY[ci] = 0.14 + 0.72 * hashFloat(x: cx, y: cy, seed: seed &+ 653)
                }
            }
        }

        let isTranslucent = isTranslucentStyle(style)
        let crackIntensityNorm = Float(crackBucket) * 0.25

        for y in 0..<size {
            let v = Float(y) * invSize
            let row = y * size
            for x in 0..<size {
                let u = Float(x) * invSize

                var r = baseRGB.0
                var g = baseRGB.1
                var b = baseRGB.2
                var h: Float = 0.5
                var rough: Float = 0.45

                switch style {
                case .frostedFruit:
                    // Rich saturated jewel fruit skin (Shine Muscat emerald #2C6E31-#3F883B, ruby #9E1F2A, indigo #24346B)
                    // with ONLY delicate localized 14-22% micro-frost stipples — NEVER a solid white blanket!
                    let skinVar = tileableValueNoise(u: u, v: v, periodX: 6, periodY: 6, seed: seed)
                    let skinMicro = tileableValueNoise(u: u, v: v, periodX: 28, periodY: 28, seed: seed &+ 11)
                    let frostPatchNoise = tileableValueNoise(u: u, v: v, periodX: 12, periodY: 12, seed: seed &+ 17)
                    let rimeStipple = tileableValueNoise(u: u, v: v, periodX: 72, periodY: 72, seed: seed &+ 37)
                    let glint = hashFloat(x: x >> 1, y: y >> 1, seed: seed &+ 59)

                    let skinTone = 0.84 + skinVar * 0.24 + (skinMicro - 0.5) * 0.06
                    r = clampUnitFloat(baseRGB.0 * skinTone)
                    g = clampUnitFloat(baseRGB.1 * skinTone)
                    b = clampUnitFloat(baseRGB.2 * skinTone)

                    // Localized crisp sparkling micro-frost stipples (14-22% localized frost bloom)
                    let frostZone = smoothstep(0.56, 0.86, frostPatchNoise)
                    let stippleGrain = smoothstep(0.58, 0.92, rimeStipple)
                    let frostBloom = clampUnitFloat(frostZone * (0.14 + stippleGrain * 0.08))
                    let sparkle: Float = (glint > 0.986 && frostZone > 0.15) ? 0.34 : 0.0
                    let iceDust = clampUnitFloat(frostBloom + sparkle * 0.45)
                    r = lerp(r, 0.84, iceDust)
                    g = lerp(g, 0.91, iceDust)
                    b = lerp(b, 0.94, iceDust)

                    h = clampUnitFloat(0.48 + (skinVar - 0.5) * 0.10 + frostBloom * 0.26 + (rimeStipple - 0.5) * 0.14 * frostZone + sparkle * 0.18)
                    rough = clampFloat(0.24 + frostBloom * 0.46 + (1.0 - skinVar) * 0.06 - wetness * 0.04 - sparkle * 0.08, min: 0.22, max: 0.38)

                case .crystalIce:
                    // True translucent clear glacier cocktail ice tinted cool deep glacier slate-cyan (#2C5A6E)
                    let stria = tileableValueNoise(u: u, v: v, periodX: 4, periodY: 14, seed: seed)
                    let micro = tileableValueNoise(u: u, v: v, periodX: 48, periodY: 48, seed: seed &+ 41)
                    let bubble = tileableValueNoise(u: u, v: v, periodX: 32, periodY: 32, seed: seed &+ 73)
                    let internalVein = powf(clampUnitFloat(1.0 - abs(stria - 0.5) * 4.4), 3.5)
                    let frozenSpeck: Float = bubble > 0.90 ? (bubble - 0.90) * 3.8 : 0.0

                    let glacierR = lerp(baseRGB.0, 0.173, 0.72)
                    let glacierG = lerp(baseRGB.1, 0.353, 0.72)
                    let glacierB = lerp(baseRGB.2, 0.431, 0.72)

                    let depthVar = 0.78 + stria * 0.28
                    r = clampUnitFloat(glacierR * depthVar)
                    g = clampUnitFloat(glacierG * depthVar)
                    b = clampUnitFloat(glacierB * depthVar)

                    // Subtle sparse internal crystalline air veils (keeps ice crystal-clear, never opaque milky white!)
                    let veilAmt = clampUnitFloat(internalVein * 0.16 + frozenSpeck * 0.26)
                    r = lerp(r, 0.78, veilAmt)
                    g = lerp(g, 0.92, veilAmt)
                    b = lerp(b, 0.98, veilAmt)

                    h = clampUnitFloat(0.50 + (stria - 0.5) * 0.14 + (micro - 0.5) * 0.06 + internalVein * 0.08)
                    rough = clampFloat(0.04 + internalVein * 0.025 + frozenSpeck * 0.04 + (micro - 0.5) * 0.015, min: 0.03, max: 0.08)

                case .sugarGlaze:
                    // Deep jewel-lacquer candied hawthorn ruby glaze / torched amber brûlée with crisp spun-sugar sheen & sparkle
                    let swirl1 = tileableValueNoise(u: u, v: v, periodX: 5, periodY: 5, seed: seed)
                    let swirl2 = tileableValueNoise(u: u, v: v, periodX: 14, periodY: 14, seed: seed &+ 19)
                    let blister = tileableValueNoise(u: u, v: v, periodX: 30, periodY: 30, seed: seed &+ 43)
                    let glazeVeil = powf(max(0.0, 1.0 - abs(swirl2 - 0.5) * 3.8), 2.8)
                    let glintHash = hashFloat(x: x >> 1, y: y >> 1, seed: seed &+ 67)
                    let sugarSparkle: Float = glintHash > 0.984 ? (glintHash - 0.984) * 42.0 : 0.0
                    let caramelMix = clampUnitFloat(smoothstep(0.24, 0.78, swirl1 * 0.58 + swirl2 * 0.42))

                    r = lerp(baseRGB.0 * 0.80, lerp(baseRGB.0 * 1.12, innerRGB.0, 0.32), caramelMix)
                    g = lerp(baseRGB.1 * 0.78, lerp(baseRGB.1 * 1.06, innerRGB.1, 0.32), caramelMix)
                    b = lerp(baseRGB.2 * 0.78, lerp(baseRGB.2 * 1.06, innerRGB.2, 0.32), caramelMix)

                    // Spun-sugar crystalline highlight ribbon & micro-facet ruby/amber glints
                    let lusterLift = clampUnitFloat(glazeVeil * 0.28 + sugarSparkle * 0.44)
                    r = clampUnitFloat(lerp(r, min(1.0, innerRGB.0 * 1.18 + 0.16), lusterLift))
                    g = clampUnitFloat(lerp(g, min(1.0, innerRGB.1 * 1.14 + 0.14), lusterLift))
                    b = clampUnitFloat(lerp(b, min(1.0, innerRGB.2 * 1.14 + 0.14), lusterLift))

                    let heatDark = smoothstep(0.74, 0.96, blister) * 0.30
                    r *= (1.0 - heatDark)
                    g *= (1.0 - heatDark * 1.18)
                    b *= (1.0 - heatDark * 1.28)

                    h = clampUnitFloat(0.50 + (swirl1 - 0.5) * 0.14 + (blister - 0.5) * 0.22 + glazeVeil * 0.10 + sugarSparkle * 0.14)
                    rough = clampFloat(0.055 + (1.0 - wetness) * 0.045 + heatDark * 0.15 - glazeVeil * 0.018 - sugarSparkle * 0.03, min: 0.035, max: 0.20)

                case .honeycombWax:
                    // Deep rich roasted golden beeswax (#8A4E0B .. #A86512) + dark glossy wildflower amber honey (#5E2906)
                    let hexEdge = hexagonalCellWallDistance(u: u * 7.0, v: v * 7.0)
                    let wallMask = smoothstep(0.115, 0.035, hexEdge)
                    let meniscusRing = smoothstep(0.24, 0.08, hexEdge) * (1.0 - wallMask)
                    let organic = tileableValueNoise(u: u, v: v, periodX: 24, periodY: 24, seed: seed)
                    let waxGrain = tileableValueNoise(u: u, v: v, periodX: 64, periodY: 64, seed: seed &+ 31)

                    // Raised beeswax rim walls (anchored cleanly away from lemon yellow!)
                    let waxHighR = lerp(baseRGB.0, 0.659, 0.72)
                    let waxHighG = lerp(baseRGB.1, 0.396, 0.72)
                    let waxHighB = lerp(baseRGB.2, 0.071, 0.72)
                    let waxLowR: Float = 0.541
                    let waxLowG: Float = 0.306
                    let waxLowB: Float = 0.043

                    let waxTone = clampUnitFloat(0.28 + organic * 0.52 + waxGrain * 0.20)
                    let waxR = lerp(waxLowR, waxHighR, waxTone)
                    let waxG = lerp(waxLowG, waxHighG, waxTone)
                    let waxB = lerp(waxLowB, waxHighB, waxTone)

                    // Dark glossy wildflower amber honey recesses (#5E2906 -> #8C3F09 meniscus rim)
                    let honeyMix = clampUnitFloat(meniscusRing * 0.65 + organic * 0.22)
                    let honeyR = lerp(0.369, 0.549, honeyMix)
                    let honeyG = lerp(0.161, 0.247, honeyMix)
                    let honeyB = lerp(0.024, 0.035, honeyMix)

                    r = lerp(honeyR, waxR, wallMask)
                    g = lerp(honeyG, waxG, wallMask)
                    b = lerp(honeyB, waxB, wallMask)

                    h = clampUnitFloat(0.22 + wallMask * 0.60 + meniscusRing * 0.08 + (organic - 0.5) * 0.08)
                    rough = clampFloat(lerp(0.16, 0.34, wallMask) + (waxGrain - 0.5) * 0.03, min: 0.16, max: 0.34)

                case .chalkPowder:
                    // Ultra-matte compressed magnesium-carbonate chalk / velvet pressed powder (grounded, never clipped white)
                    let press = tileableValueNoise(u: u, v: v, periodX: 6, periodY: 16, seed: seed)
                    let grain = tileableValueNoise(u: u, v: v, periodX: 48, periodY: 48, seed: seed &+ 29)
                    let dust = tileableValueNoise(u: u, v: v, periodX: 96, periodY: 96, seed: seed &+ 53)
                    let blend = clampUnitFloat(press * 0.35 + grain * 0.40 + dust * 0.25)

                    r = lerp(baseRGB.0 * 0.84, lerp(baseRGB.0, innerRGB.0, 0.30), blend)
                    g = lerp(baseRGB.1 * 0.84, lerp(baseRGB.1, innerRGB.1, 0.30), blend)
                    b = lerp(baseRGB.2 * 0.84, lerp(baseRGB.2, innerRGB.2, 0.30), blend)

                    h = clampUnitFloat(0.44 + (press - 0.5) * 0.16 + (grain - 0.5) * 0.22 + (dust - 0.5) * 0.18)
                    rough = clampFloat(0.86 + (1.0 - press) * 0.06 + (dust - 0.5) * 0.05, min: 0.84, max: 0.96)

                case .blisteredCrust:
                    // Artisan Maillard-toasted bakery crust with blistered chestnuts & subtle flour-dusted grignes
                    let dome = tileableValueNoise(u: u, v: v, periodX: 8, periodY: 8, seed: seed)
                    let blister = tileableValueNoise(u: u, v: v, periodX: 22, periodY: 22, seed: seed &+ 19)
                    let flake = tileableValueNoise(u: u, v: v, periodX: 54, periodY: 54, seed: seed &+ 47)
                    let scoreLine = abs(fastSin((u * 3.0 + v * 1.5 + dome * 0.35) * twoPi))
                    let flourDust = clampUnitFloat(smoothstep(0.16, 0.0, scoreLine) * 0.48)

                    let toast = smoothstep(0.32, 0.84, dome * 0.55 + blister * 0.45)
                    r = lerp(baseRGB.0 * 0.66, baseRGB.0 * 1.06, toast)
                    g = lerp(baseRGB.1 * 0.56, baseRGB.1 * 1.00, toast)
                    b = lerp(baseRGB.2 * 0.48, baseRGB.2 * 0.94, toast)

                    r = clampUnitFloat(lerp(r, innerRGB.0, flourDust))
                    g = clampUnitFloat(lerp(g, innerRGB.1, flourDust))
                    b = clampUnitFloat(lerp(b, innerRGB.2, flourDust))

                    h = clampUnitFloat(0.36 + toast * 0.36 + (flake - 0.5) * 0.20 - flourDust * 0.14)
                    rough = clampFloat(0.54 + flourDust * 0.28 + (1.0 - toast) * 0.14, min: 0.50, max: 0.88)

                case .artisanSoap:
                    // Rich saturated Provence lavender-violet (#4E3275 .. #6B4B96) with subtle creamy (#9B80C4) marbling swirls
                    let w1 = tileableValueNoise(u: u, v: v, periodX: 3, periodY: 4, seed: seed)
                    let w2 = tileableValueNoise(u: u, v: v, periodX: 7, periodY: 9, seed: seed &+ 17)
                    let micro = tileableValueNoise(u: u, v: v, periodX: 36, periodY: 36, seed: seed &+ 43)
                    let swirlWave = 0.5 + 0.5 * fastSin((u * 2.0 + v * 3.0 + w1 * 1.9 + w2 * 0.72) * twoPi)
                    let creamyRibbon = powf(smoothstep(0.46, 0.88, swirlWave), 1.35)
                    let bodyDepth = smoothstep(0.20, 0.80, w1 * 0.65 + w2 * 0.35)
                    let speck = hashFloat(x: x >> 2, y: y >> 2, seed: seed &+ 61)
                    let botanicalFlecks: Float = speck > 0.985 ? 0.52 : 0.0

                    let deepR = baseRGB.0 * 0.73
                    let deepG = baseRGB.1 * 0.68
                    let deepB = baseRGB.2 * 0.78
                    let creamR = lerp(innerRGB.0, 0.608, 0.45)
                    let creamG = lerp(innerRGB.1, 0.502, 0.45)
                    let creamB = lerp(innerRGB.2, 0.769, 0.45)

                    r = lerp(deepR, baseRGB.0, bodyDepth)
                    g = lerp(deepG, baseRGB.1, bodyDepth)
                    b = lerp(deepB, baseRGB.2, bodyDepth)

                    let swirlAmt = creamyRibbon * 0.44
                    r = lerp(r, creamR, swirlAmt)
                    g = lerp(g, creamG, swirlAmt)
                    b = lerp(b, creamB, swirlAmt)

                    if botanicalFlecks > 0.0 {
                        r *= (1.0 - botanicalFlecks * 0.50)
                        g *= (1.0 - botanicalFlecks * 0.48)
                        b *= (1.0 - botanicalFlecks * 0.42)
                    }

                    h = clampUnitFloat(0.50 + (creamyRibbon - 0.5) * 0.09 + (micro - 0.5) * 0.04 + botanicalFlecks * 0.14)
                    rough = clampFloat(0.32 + (1.0 - creamyRibbon) * 0.08 + (1.0 - bodyDepth) * 0.03 + botanicalFlecks * 0.08, min: 0.30, max: 0.44)

                case .kineticSand:
                    // Micro-granular cohesive sand & damp studio terracotta grains with fine mineral quartz flecks
                    let clump = tileableValueNoise(u: u, v: v, periodX: 10, periodY: 10, seed: seed)
                    let midGrain = tileableValueNoise(u: u, v: v, periodX: 44, periodY: 44, seed: seed &+ 23)
                    let fineGrain = hashFloat(x: x, y: y, seed: seed &+ 59)
                    let sparkle: Float = fineGrain > 0.974 ? 0.45 : 0.0

                    let sandMix = clampUnitFloat(clump * 0.30 + midGrain * 0.40 + fineGrain * 0.30)
                    r = lerp(baseRGB.0 * 0.78, lerp(baseRGB.0, innerRGB.0, 0.48), sandMix)
                    g = lerp(baseRGB.1 * 0.78, lerp(baseRGB.1, innerRGB.1, 0.48), sandMix)
                    b = lerp(baseRGB.2 * 0.78, lerp(baseRGB.2, innerRGB.2, 0.48), sandMix)

                    if sparkle > 0.0 {
                        r = lerp(r, 0.80, sparkle * 0.34)
                        g = lerp(g, 0.76, sparkle * 0.34)
                        b = lerp(b, 0.68, sparkle * 0.34)
                    }

                    h = clampUnitFloat(0.32 + midGrain * 0.38 + fineGrain * 0.26)
                    rough = clampFloat(0.74 + (1.0 - sandMix) * 0.14 - wetness * 0.22 - sparkle * 0.26, min: 0.36, max: 0.90)

                case .crispBotanical:
                    // Rich organic plant epidermis with directional vascular veins & turgor pores
                    let vein = tileableValueNoise(u: u, v: v, periodX: 4, periodY: 24, seed: seed)
                    let rib = 0.5 + 0.5 * fastSin((u * 12.0 + vein * 1.4) * twoPi)
                    let pores = tileableValueNoise(u: u, v: v, periodX: 48, periodY: 48, seed: seed &+ 31)
                    let toneMix = clampUnitFloat(rib * 0.42 + vein * 0.38 + pores * 0.20)

                    r = lerp(baseRGB.0 * 0.78, lerp(baseRGB.0, innerRGB.0, 0.22), toneMix)
                    g = lerp(baseRGB.1 * 0.78, lerp(baseRGB.1, innerRGB.1, 0.22), toneMix)
                    b = lerp(baseRGB.2 * 0.78, lerp(baseRGB.2, innerRGB.2, 0.22), toneMix)

                    h = clampUnitFloat(0.46 + (rib - 0.5) * 0.20 + (pores - 0.5) * 0.14)
                    rough = clampFloat(lerp(0.66, 0.24, wetness) + (1.0 - rib) * 0.08, min: 0.22, max: 0.78)

                case .floralFoam:
                    // Unmistakable dry Oasis floral foam porous micro-cellular sponge matrix
                    let (f1, f2) = voronoiF1F2(u: u, v: v, grid: microGrid, siteX: mSiteX, siteY: mSiteY)
                    let poreCenter = smoothstep(0.38, 0.06, f1)
                    let cellWall = smoothstep(0.14, 0.02, f2 - f1)
                    let dust = tileableValueNoise(u: u, v: v, periodX: 64, periodY: 64, seed: seed &+ 37)

                    r = lerp(baseRGB.0, baseRGB.0 * 0.42, poreCenter * 0.72)
                    g = lerp(baseRGB.1, baseRGB.1 * 0.42, poreCenter * 0.72)
                    b = lerp(baseRGB.2, baseRGB.2 * 0.44, poreCenter * 0.72)

                    let rimLift = cellWall * 0.16 + (dust - 0.5) * 0.08
                    r = clampUnitFloat(r + rimLift * 0.20)
                    g = clampUnitFloat(g + rimLift * 0.26)
                    b = clampUnitFloat(b + rimLift * 0.20)

                    h = clampUnitFloat(0.58 - poreCenter * 0.44 + cellWall * 0.18 + (dust - 0.5) * 0.12)
                    rough = clampFloat(0.87 + poreCenter * 0.07 + (dust - 0.5) * 0.04, min: 0.86, max: 0.96)

                case .ceramicGlaze:
                    // Grounded kiln-fired satin-gloss porcelain & smooth almond macaron shell (never clips white)
                    let glaze = tileableValueNoise(u: u, v: v, periodX: 6, periodY: 6, seed: seed)
                    let micro = tileableValueNoise(u: u, v: v, periodX: 36, periodY: 36, seed: seed &+ 29)
                    let fleck = hashFloat(x: x >> 1, y: y >> 1, seed: seed &+ 71)
                    let ironFleck: Float = fleck > 0.988 ? 0.42 : 0.0

                    r = lerp(baseRGB.0 * 0.90, lerp(baseRGB.0, innerRGB.0, 0.20), glaze)
                    g = lerp(baseRGB.1 * 0.90, lerp(baseRGB.1, innerRGB.1, 0.20), glaze)
                    b = lerp(baseRGB.2 * 0.90, lerp(baseRGB.2, innerRGB.2, 0.20), glaze)

                    if ironFleck > 0.0 {
                        r = lerp(r, 0.34, ironFleck)
                        g = lerp(g, 0.29, ironFleck)
                        b = lerp(b, 0.25, ironFleck)
                    }

                    h = clampUnitFloat(0.50 + (glaze - 0.5) * 0.06 + (micro - 0.5) * 0.05)
                    rough = clampFloat(0.20 + (1.0 - glaze) * 0.10 + ironFleck * 0.14, min: 0.18, max: 0.36)

                case .crystalMineral:
                    // Sharp angular Voronoi cleaved mineral facets with druzy veins & crisp micro-facet sparkle
                    // (Kohakutou sugar crystal, Rose Quartz geode druzy, Maldon sea salt)
                    let (f1, f2, cellHash) = voronoiFacet(u: u, v: v, grid: microGrid, siteX: mSiteX, siteY: mSiteY, seed: seed)
                    let ridge = smoothstep(0.115, 0.0, f2 - f1)
                    let druzyNoise = tileableValueNoise(u: u, v: v, periodX: 52, periodY: 52, seed: seed &+ 47)
                    let glintHash = hashFloat(x: x >> 1, y: y >> 1, seed: seed &+ 83)
                    let microSparkle: Float = glintHash > 0.976 ? (glintHash - 0.976) * 34.0 : 0.0
                    let facetShade = 0.68 + cellHash * 0.44

                    r = clampUnitFloat(lerp(baseRGB.0 * facetShade, lerp(innerRGB.0, 0.96, 0.22), ridge * 0.54))
                    g = clampUnitFloat(lerp(baseRGB.1 * facetShade, lerp(innerRGB.1, 0.96, 0.22), ridge * 0.54))
                    b = clampUnitFloat(lerp(baseRGB.2 * facetShade, lerp(innerRGB.2, 0.98, 0.22), ridge * 0.54))

                    if microSparkle > 0.0 {
                        let glAmt = clampUnitFloat(microSparkle * 0.46)
                        r = clampUnitFloat(lerp(r, lerp(innerRGB.0, 0.98, 0.48), glAmt))
                        g = clampUnitFloat(lerp(g, lerp(innerRGB.1, 0.98, 0.48), glAmt))
                        b = clampUnitFloat(lerp(b, lerp(innerRGB.2, 1.00, 0.48), glAmt))
                    }

                    h = clampUnitFloat(0.36 + (1.0 - min(f1, 1.0)) * 0.44 + cellHash * 0.14 - ridge * 0.20 + (druzyNoise - 0.5) * 0.08 + microSparkle * 0.14)
                    rough = clampFloat(0.07 + cellHash * 0.11 + ridge * 0.26 + (druzyNoise - 0.5) * 0.04 - microSparkle * 0.10, min: 0.05, max: 0.40)

                case .glossyPolymer:
                    // Smoky cool translucent polymer (#3B586E .. #537691) with crisp dome rim shading on dark velvet
                    let pillowU = (u * 6.0).truncatingRemainder(dividingBy: 1.0) - 0.5
                    let pillowV = (v * 6.0).truncatingRemainder(dividingBy: 1.0) - 0.5
                    let distSq = pillowU * pillowU + pillowV * pillowV
                    let dist = sqrt(distSq)
                    let dome: Float = distSq < 0.19 ? sqrt(max(0.0, 1.0 - distSq / 0.19)) : 0.0
                    let rimRing = smoothstep(0.34, 0.43, dist) * smoothstep(0.49, 0.43, dist)
                    let shoulderHighlight = smoothstep(0.24, 0.38, dist) * smoothstep(0.44, 0.36, dist)
                    let sheen = tileableValueNoise(u: u, v: v, periodX: 10, periodY: 10, seed: seed)

                    let baseToneR = lerp(baseRGB.0, 0.231, 0.44)
                    let baseToneG = lerp(baseRGB.1, 0.345, 0.44)
                    let baseToneB = lerp(baseRGB.2, 0.431, 0.44)
                    let crownToneR = lerp(baseRGB.0 * 1.24, 0.325, 0.44)
                    let crownToneG = lerp(baseRGB.1 * 1.24, 0.463, 0.44)
                    let crownToneB = lerp(baseRGB.2 * 1.24, 0.569, 0.44)

                    let domeMix = clampUnitFloat(dome * 0.72 + sheen * 0.16)
                    r = lerp(baseToneR, crownToneR, domeMix)
                    g = lerp(baseToneG, crownToneG, domeMix)
                    b = lerp(baseToneB, crownToneB, domeMix)

                    // Dark smoky rim shading around each inflated dome perimeter
                    r = lerp(r, baseToneR * 0.54, rimRing * 0.76)
                    g = lerp(g, baseToneG * 0.54, rimRing * 0.76)
                    b = lerp(b, baseToneB * 0.60, rimRing * 0.76)

                    // Crisp cool specular shoulder highlight
                    r = lerp(r, 0.62, shoulderHighlight * 0.28)
                    g = lerp(g, 0.78, shoulderHighlight * 0.28)
                    b = lerp(b, 0.88, shoulderHighlight * 0.28)

                    h = clampUnitFloat(0.24 + dome * 0.62 - rimRing * 0.18 + (sheen - 0.5) * 0.05)
                    rough = clampFloat(0.08 + (1.0 - dome) * 0.05 + rimRing * 0.04, min: 0.07, max: 0.15)

                case .waxSeal:
                    // Molten stamped burgundy sealing wax & rich tempered 75% dark cacao bar
                    let flow = tileableValueNoise(u: u, v: v, periodX: 5, periodY: 5, seed: seed)
                    let micro = tileableValueNoise(u: u, v: v, periodX: 28, periodY: 28, seed: seed &+ 31)
                    let ring = 0.5 + 0.5 * fastSin((sqrt((u - 0.5) * (u - 0.5) + (v - 0.5) * (v - 0.5)) * 10.0 + flow * 0.8) * twoPi)

                    let mixW = clampUnitFloat(0.42 + flow * 0.42 + ring * 0.16)
                    r = lerp(baseRGB.0 * 0.76, lerp(baseRGB.0, innerRGB.0, 0.26), mixW)
                    g = lerp(baseRGB.1 * 0.76, lerp(baseRGB.1, innerRGB.1, 0.26), mixW)
                    b = lerp(baseRGB.2 * 0.76, lerp(baseRGB.2, innerRGB.2, 0.26), mixW)

                    h = clampUnitFloat(0.46 + (flow - 0.5) * 0.16 + (ring - 0.5) * 0.14 + (micro - 0.5) * 0.06)
                    rough = clampFloat(0.27 + (1.0 - flow) * 0.12 + (micro - 0.5) * 0.04, min: 0.26, max: 0.44)
                }

                // MARK: High-Definition Dual-Tone Voronoi Fracture Veins (Buckets 1..4)
                if crackBucket > 0 {
                    // 2-octave jagged organic warp so fracture lines cleave naturally like real crystal/caramel/soap/chalk
                    let jx1 = (tileableValueNoise(u: u, v: v, periodX: 14, periodY: 14, seed: seed &+ 701) - 0.5) * 0.052
                    let jy1 = (tileableValueNoise(u: u, v: v, periodX: 14, periodY: 14, seed: seed &+ 809) - 0.5) * 0.052
                    let jx2 = (tileableValueNoise(u: u, v: v, periodX: 32, periodY: 32, seed: seed &+ 947) - 0.5) * 0.018
                    let jy2 = (tileableValueNoise(u: u, v: v, periodX: 32, periodY: 32, seed: seed &+ 1_061) - 0.5) * 0.018
                    let wu = (u + jx1 + jx2 + 1.0).truncatingRemainder(dividingBy: 1.0)
                    let wv = (v + jy1 + jy2 + 1.0).truncatingRemainder(dividingBy: 1.0)

                    let (pf1, pf2) = voronoiF1F2(u: wu, v: wv, grid: primaryCells, siteX: pSiteX, siteY: pSiteY)
                    let primaryEdge = pf2 - pf1

                    // Progressive outward fracture zone across buckets 1..4
                    let stressField = tileableValueNoise(u: u, v: v, periodX: 3, periodY: 3, seed: seed &+ 907)
                    let coverageThreshold: Float
                    let primaryWidth: Float
                    switch crackBucket {
                    case 1: coverageThreshold = 0.48; primaryWidth = 0.036
                    case 2: coverageThreshold = 0.28; primaryWidth = 0.050
                    case 3: coverageThreshold = 0.10; primaryWidth = 0.062
                    default: coverageThreshold = 0.0; primaryWidth = 0.074
                    }
                    let zoneMask = smoothstep(coverageThreshold - 0.10, coverageThreshold + 0.14, stressField)

                    var coreFissure = smoothstep(primaryWidth * 0.68, 0.003, primaryEdge) * zoneMask
                    var flankHalo = smoothstep(primaryWidth * 2.15, primaryWidth * 0.52, primaryEdge) * (1.0 - coreFissure) * zoneMask
                    var bevelHighlight: Float = 0.0

                    // Directional offset bevel edge evaluated only in the narrow crack neighborhood (~8% of pixels)
                    if primaryEdge < primaryWidth * 2.4 && zoneMask > 0.005 {
                        let bu = (wu + 0.0055).truncatingRemainder(dividingBy: 1.0)
                        let bv = (wv + 0.0055).truncatingRemainder(dividingBy: 1.0)
                        let (bf1, bf2) = voronoiF1F2(u: bu, v: bv, grid: primaryCells, siteX: pSiteX, siteY: pSiteY)
                        let bevelEdge = bf2 - bf1
                        bevelHighlight = smoothstep(primaryWidth * 0.86, 0.004, bevelEdge) * (1.0 - coreFissure * 0.72) * zoneMask
                    }

                    // Branching secondary spiderweb fracture network from bucket 2 upward
                    if crackBucket >= 2 {
                        let (sf1, sf2) = voronoiF1F2(u: wu, v: wv, grid: secondaryCells, siteX: sSiteX, siteY: sSiteY)
                        let secondaryEdge = sf2 - sf1
                        let secWidth: Float
                        let secWeight: Float
                        switch crackBucket {
                        case 2: secWidth = 0.028; secWeight = 0.48
                        case 3: secWidth = 0.042; secWeight = 0.78
                        default: secWidth = 0.058; secWeight = 0.96
                        }
                        let secZone: Float = crackBucket >= 3 ? 1.0 : zoneMask
                        let secCore = smoothstep(secWidth * 0.65, 0.003, secondaryEdge) * secWeight * secZone
                        let secFlank = smoothstep(secWidth * 1.85, secWidth * 0.50, secondaryEdge) * (1.0 - secCore) * secWeight * 0.72 * secZone
                        coreFissure = max(coreFissure, secCore)
                        flankHalo = max(flankHalo, secFlank * 0.65)
                        bevelHighlight = max(bevelHighlight, secFlank * 0.75)
                    }

                    if coreFissure > 0.005 || bevelHighlight > 0.005 || flankHalo > 0.005 {
                        if style == .crystalIce {
                            // Crystal Ice: razor-crisp ice-white (#DDF6FF) + dark-cyan (#143647) dual-edge internal cleavage lightning!
                            let darkFlankAmt = clampUnitFloat(flankHalo * 0.88)
                            r = lerp(r, 0.078, darkFlankAmt)
                            g = lerp(g, 0.212, darkFlankAmt)
                            b = lerp(b, 0.278, darkFlankAmt)

                            let lightCoreAmt = clampUnitFloat(coreFissure * (0.88 + crackIntensityNorm * 0.12) + bevelHighlight * 0.46)
                            r = lerp(r, 0.867, lightCoreAmt)
                            g = lerp(g, 0.965, lightCoreAmt)
                            b = lerp(b, 1.000, lightCoreAmt)

                            h = clampUnitFloat(h - flankHalo * 0.24 - coreFissure * 0.38 + bevelHighlight * 0.24)
                            rough = clampFloat(lerp(rough, 0.58, clampUnitFloat(coreFissure * 0.92 + bevelHighlight * 0.36)), min: 0.03, max: 0.74)
                        } else if isTranslucent {
                            // Frosted Fruit / Sugar Glaze / Crystal Mineral / Glossy Polymer:
                            // High-contrast dark fracture canyon + luminous crisp specular/frosted bevel edge!
                            let shadowR = baseRGB.0 * 0.16
                            let shadowG = baseRGB.1 * 0.16
                            let shadowB = baseRGB.2 * 0.18
                            let lipR = lerp(innerRGB.0, 0.94, 0.50)
                            let lipG = lerp(innerRGB.1, 0.97, 0.50)
                            let lipB = lerp(innerRGB.2, 0.99, 0.50)

                            let flankAmt = clampUnitFloat(flankHalo * 0.30)
                            r = lerp(r, lipR, flankAmt)
                            g = lerp(g, lipG, flankAmt)
                            b = lerp(b, lipB, flankAmt)

                            let bevelAmt = clampUnitFloat(bevelHighlight * 0.80)
                            r = lerp(r, lipR, bevelAmt)
                            g = lerp(g, lipG, bevelAmt)
                            b = lerp(b, lipB, bevelAmt)

                            let coreAmt = clampUnitFloat(coreFissure * (0.86 + crackIntensityNorm * 0.12))
                            r = lerp(r, shadowR, coreAmt)
                            g = lerp(g, shadowG, coreAmt)
                            b = lerp(b, shadowB, coreAmt)

                            h = clampUnitFloat(h - coreFissure * 0.48 + bevelHighlight * 0.22)
                            rough = clampFloat(lerp(rough, 0.68, coreAmt) - bevelHighlight * 0.10, min: 0.06, max: 0.86)
                        } else {
                            // Opaque Materials (Soap / Honeycomb / Bakery / Chalk / Foam / Sand / Botanical / Wax):
                            // Deep shadowed interior crevice canyon + crisp bright specular exposed-inner bevel edge!
                            let coreShadowR = min(baseRGB.0, innerRGB.0) * 0.20
                            let coreShadowG = min(baseRGB.1, innerRGB.1) * 0.20
                            let coreShadowB = min(baseRGB.2, innerRGB.2) * 0.20
                            let bevelR = lerp(innerRGB.0, 0.92, 0.28)
                            let bevelG = lerp(innerRGB.1, 0.90, 0.28)
                            let bevelB = lerp(innerRGB.2, 0.86, 0.28)

                            let flankAmt = clampUnitFloat(flankHalo * 0.28)
                            r = lerp(r, innerRGB.0, flankAmt)
                            g = lerp(g, innerRGB.1, flankAmt)
                            b = lerp(b, innerRGB.2, flankAmt)

                            let bevelAmt = clampUnitFloat(bevelHighlight * 0.78)
                            r = lerp(r, bevelR, bevelAmt)
                            g = lerp(g, bevelG, bevelAmt)
                            b = lerp(b, bevelB, bevelAmt)

                            let coreAmt = clampUnitFloat(coreFissure * (0.88 + crackIntensityNorm * 0.10))
                            r = lerp(r, coreShadowR, coreAmt)
                            g = lerp(g, coreShadowG, coreAmt)
                            b = lerp(b, coreShadowB, coreAmt)

                            h = clampUnitFloat(h - coreFissure * 0.54 + bevelHighlight * 0.20)
                            rough = clampFloat(lerp(rough, 0.92, coreAmt) - bevelHighlight * 0.14, min: 0.12, max: 0.96)
                        }
                    }
                }

                let idx = row + x
                let p4 = idx * 4
                diffuse[p4] = toByte(r)
                diffuse[p4 + 1] = toByte(g)
                diffuse[p4 + 2] = toByte(b)
                diffuse[p4 + 3] = 255

                height[idx] = h
                roughness[idx] = toByte(rough)
            }
        }

        let optical = opticalParameters(for: style, wetness: wetness)
        return ASMRPBRTextureSet(
            diffuse: makeRGBAImage(bytes: diffuse, width: size, height: size, isSRGB: true),
            normal: makeNormalMapImage(fromHeight: height, width: size, height: size, strength: optical.normalStrength),
            roughness: makeGrayscaleImage(bytes: roughness, width: size, height: size),
            metalness: optical.metalness,
            normalIntensity: optical.normalIntensity,
            fresnelExponent: optical.fresnelExponent,
            transparency: optical.transparency,
            clearCoatIntensity: optical.clearCoat,
            writesToDepthBuffer: optical.writesToDepthBuffer,
            wrapRepeat: optical.wrapRepeat,
            resolution: size
        )
    }

    // MARK: - Contrasting Inner Flesh / Crystal Cleavage Synthesizer

    private static func synthesizeSpecimenInnerTextureSet(
        size: Int,
        innerHex: UInt32,
        baseHex: UInt32,
        wetness: Float,
        style: SpecimenSurfaceStyle
    ) -> ASMRPBRTextureSet {
        let count = size * size
        var diffuse = [UInt8](repeating: 255, count: count * 4)
        var roughness = [UInt8](repeating: 96, count: count)
        var height = [Float](repeating: 0.5, count: count)

        let invSize = 1.0 / Float(size)
        let twoPi: Float = 6.2831853
        let seed: UInt32 = (innerHex & 0xFFFF) ^ ((baseHex & 0xFFFF) &* 17) ^ styleSeed(for: style) ^ 0x5A3C

        let innerMaxLuma: Float = (style == .chalkPowder || style == .ceramicGlaze) ? 0.64 : 0.54
        let innerRGB = richGroundedAlbedo(
            from: innerHex,
            maxLuma: innerMaxLuma,
            minLuma: 0.12,
            satBoost: 1.24,
            gamma: 1.18
        )
        let outerTint = richGroundedAlbedo(
            from: baseHex,
            maxLuma: 0.42,
            minLuma: 0.10,
            satBoost: 1.15,
            gamma: 1.15
        )

        let useFacets = style == .crystalIce || style == .sugarGlaze || style == .crystalMineral
        let facetGrid = useFacets ? 7 : 0
        var fSiteX = [Float]()
        var fSiteY = [Float]()
        if facetGrid > 0 {
            fSiteX = [Float](repeating: 0.5, count: facetGrid * facetGrid)
            fSiteY = [Float](repeating: 0.5, count: facetGrid * facetGrid)
            for cy in 0..<facetGrid {
                for cx in 0..<facetGrid {
                    let ci = cy * facetGrid + cx
                    fSiteX[ci] = 0.14 + 0.72 * hashFloat(x: cx, y: cy, seed: seed &+ 131)
                    fSiteY[ci] = 0.14 + 0.72 * hashFloat(x: cx, y: cy, seed: seed &+ 241)
                }
            }
        }

        let isJuicy = style == .frostedFruit || (style == .crispBotanical && wetness >= 0.45)
        let isHoney = style == .honeycombWax
        let isDryPorous = style == .blisteredCrust || style == .chalkPowder || style == .floralFoam || style == .kineticSand || (style == .crispBotanical && wetness < 0.45)

        for y in 0..<size {
            let v = Float(y) * invSize
            let row = y * size
            for x in 0..<size {
                let u = Float(x) * invSize

                var r = innerRGB.0
                var g = innerRGB.1
                var b = innerRGB.2
                var h: Float = 0.5
                var rough: Float = 0.30

                if style == .crystalIce {
                    // Clear crystalline interior cleavage planes (#2C5A6E .. #7EB8CE) with icy specular bevels
                    let (f1, f2, cellHash) = voronoiFacet(u: u, v: v, grid: facetGrid, siteX: fSiteX, siteY: fSiteY, seed: seed)
                    let ridge = smoothstep(0.09, 0.0, f2 - f1)
                    let shade = 0.78 + cellHash * 0.34
                    r = lerp(0.173 * shade, 0.84, ridge * 0.55)
                    g = lerp(0.365 * shade, 0.95, ridge * 0.55)
                    b = lerp(0.455 * shade, 0.99, ridge * 0.55)
                    h = clampUnitFloat(0.36 + (1.0 - min(f1, 1.0)) * 0.46 + cellHash * 0.12 - ridge * 0.16)
                    rough = clampFloat(0.04 + ridge * 0.24 + cellHash * 0.05, min: 0.04, max: 0.32)
                } else if useFacets {
                    // Crystalline snapped sugar-glass / mineral crystal cleavage interior with crisp druzy micro-glints
                    let (f1, f2, cellHash) = voronoiFacet(u: u, v: v, grid: facetGrid, siteX: fSiteX, siteY: fSiteY, seed: seed)
                    let ridge = smoothstep(0.10, 0.0, f2 - f1)
                    let glintHash = hashFloat(x: x >> 1, y: y >> 1, seed: seed &+ 97)
                    let innerGlint: Float = glintHash > 0.978 ? (glintHash - 0.978) * 34.0 : 0.0
                    let shade = 0.72 + cellHash * 0.42
                    let lift = clampUnitFloat(ridge * 0.54 + innerGlint * 0.42)
                    r = clampUnitFloat(lerp(innerRGB.0 * shade, lerp(innerRGB.0, 0.96, 0.42), lift))
                    g = clampUnitFloat(lerp(innerRGB.1 * shade, lerp(innerRGB.1, 0.96, 0.42), lift))
                    b = clampUnitFloat(lerp(innerRGB.2 * shade, lerp(innerRGB.2, 0.98, 0.42), lift))
                    h = clampUnitFloat(0.34 + (1.0 - min(f1, 1.0)) * 0.48 + cellHash * 0.14 - ridge * 0.18 + innerGlint * 0.12)
                    rough = clampFloat(0.07 + cellHash * 0.09 + ridge * 0.20 - innerGlint * 0.06, min: 0.05, max: 0.34)
                } else if isHoney {
                    // Glossy dripping wildflower amber honey interior (#5E2906 .. #964A0C)
                    let flow1 = tileableValueNoise(u: u, v: v, periodX: 6, periodY: 6, seed: seed)
                    let flow2 = tileableValueNoise(u: u, v: v, periodX: 18, periodY: 18, seed: seed &+ 37)
                    let m = clampUnitFloat(flow1 * 0.65 + flow2 * 0.35)
                    r = lerp(0.369, 0.612, m)
                    g = lerp(0.161, 0.314, m)
                    b = lerp(0.024, 0.051, m)
                    h = clampUnitFloat(0.42 + (flow1 - 0.5) * 0.22 + (flow2 - 0.5) * 0.10)
                    rough = clampFloat(0.10 + (1.0 - m) * 0.08, min: 0.09, max: 0.20)
                } else if isJuicy {
                    // Glistening translucent cellular fruit flesh with radial fibrous pulp veins
                    let du = u - 0.5
                    let dv = v - 0.5
                    let angle = atan2f(dv, du)
                    let radial = 0.5 + 0.5 * fastSin(angle * 10.0 + tileableValueNoise(u: u, v: v, periodX: 8, periodY: 8, seed: seed) * twoPi * 0.45)
                    let pulpCell = tileableValueNoise(u: u, v: v, periodX: 28, periodY: 28, seed: seed &+ 29)
                    let juice = tileableValueNoise(u: u, v: v, periodX: 64, periodY: 64, seed: seed &+ 53)
                    let pulpMix = clampUnitFloat(radial * 0.45 + pulpCell * 0.35 + juice * 0.20)

                    r = lerp(outerTint.0 * 0.88, innerRGB.0, 0.45 + pulpMix * 0.55)
                    g = lerp(outerTint.1 * 0.88, innerRGB.1, 0.45 + pulpMix * 0.55)
                    b = lerp(outerTint.2 * 0.88, innerRGB.2, 0.45 + pulpMix * 0.55)
                    h = clampUnitFloat(0.46 + (radial - 0.5) * 0.18 + (pulpCell - 0.5) * 0.16)
                    rough = clampFloat(0.14 + (1.0 - pulpMix) * 0.10 - wetness * 0.03, min: 0.12, max: 0.26)
                } else if isDryPorous {
                    // Open airy crumb / snapped mineral chalk / micro-porous floral foam interior
                    let pores = tileableValueNoise(u: u, v: v, periodX: 24, periodY: 24, seed: seed)
                    let fine = tileableValueNoise(u: u, v: v, periodX: 64, periodY: 64, seed: seed &+ 31)
                    let cavity = smoothstep(0.42, 0.14, pores)
                    let tone = clampUnitFloat(0.82 + fine * 0.24 - cavity * 0.34)
                    r = clampUnitFloat(innerRGB.0 * tone)
                    g = clampUnitFloat(innerRGB.1 * tone)
                    b = clampUnitFloat(innerRGB.2 * tone)
                    h = clampUnitFloat(0.56 - cavity * 0.40 + (fine - 0.5) * 0.18)
                    rough = clampFloat(0.78 + cavity * 0.14 + (1.0 - fine) * 0.04, min: 0.76, max: 0.95)
                } else {
                    // Freshly sliced/carved satin soap, wax, porcelain, or smoky polymer interior
                    let shear = tileableValueNoise(u: u, v: v, periodX: 6, periodY: 22, seed: seed)
                    let micro = tileableValueNoise(u: u, v: v, periodX: 40, periodY: 40, seed: seed &+ 47)
                    let tone = 0.84 + shear * 0.22 + (micro - 0.5) * 0.06
                    r = clampUnitFloat(innerRGB.0 * tone)
                    g = clampUnitFloat(innerRGB.1 * tone)
                    b = clampUnitFloat(innerRGB.2 * tone)
                    h = clampUnitFloat(0.50 + (shear - 0.5) * 0.14 + (micro - 0.5) * 0.08)
                    rough = clampFloat(0.20 + (1.0 - shear) * 0.12 - wetness * 0.06, min: 0.14, max: 0.38)
                }

                let idx = row + x
                let p4 = idx * 4
                diffuse[p4] = toByte(r)
                diffuse[p4 + 1] = toByte(g)
                diffuse[p4 + 2] = toByte(b)
                diffuse[p4 + 3] = 255

                height[idx] = h
                roughness[idx] = toByte(rough)
            }
        }

        let isIce = style == .crystalIce
        let isPolymer = style == .glossyPolymer
        let transparency: CGFloat = isIce ? 0.42 : (isPolymer ? 0.66 : 1.0)
        let clearCoat: CGFloat = isIce ? 0.60 : (isHoney ? 0.62 : (isJuicy ? 0.48 : (useFacets ? 0.44 : (isDryPorous ? 0.0 : 0.20))))
        let fresnel: CGFloat = isIce ? 3.0 : (isJuicy || isHoney ? 2.05 : (isDryPorous ? 1.2 : 1.65))
        let normalInt: CGFloat = isDryPorous ? 0.24 : (useFacets ? 0.20 : 0.16)
        let normalStr: Float = isDryPorous ? 0.52 : 0.38
        let metalVal: CGFloat = isIce ? 0.05 : 0.02

        return ASMRPBRTextureSet(
            diffuse: makeRGBAImage(bytes: diffuse, width: size, height: size, isSRGB: true),
            normal: makeNormalMapImage(fromHeight: height, width: size, height: size, strength: normalStr),
            roughness: makeGrayscaleImage(bytes: roughness, width: size, height: size),
            metalness: metalVal,
            normalIntensity: normalInt,
            fresnelExponent: fresnel,
            transparency: transparency,
            clearCoatIntensity: clearCoat,
            writesToDepthBuffer: isIce == false,
            wrapRepeat: 1.0,
            resolution: size
        )
    }

    // MARK: - Style Optical & Grounded Albedo Profiles

    private struct StyleOpticalProfile {
        let metalness: CGFloat
        let normalStrength: Float
        let normalIntensity: CGFloat // Strictly bounded 0.08...0.32
        let fresnelExponent: CGFloat
        let transparency: CGFloat
        let clearCoat: CGFloat
        let writesToDepthBuffer: Bool
        let wrapRepeat: Float
    }

    private struct StyleAlbedoProfile {
        let maxLuma: Float
        let minLuma: Float
        let satBoost: Float
        let gamma: Float
    }

    private static func opticalParameters(for style: SpecimenSurfaceStyle, wetness: Float) -> StyleOpticalProfile {
        let wet = CGFloat(clampUnitFloat(wetness))
        switch style {
        case .frostedFruit:
            return StyleOpticalProfile(metalness: 0.02, normalStrength: 0.46, normalIntensity: 0.20, fresnelExponent: 1.85 + wet * 0.35, transparency: 1.0, clearCoat: 0.16 + wet * 0.12, writesToDepthBuffer: true, wrapRepeat: 1.0)
        case .crystalIce:
            return StyleOpticalProfile(metalness: 0.05, normalStrength: 0.36, normalIntensity: 0.14, fresnelExponent: 3.2, transparency: 0.36, clearCoat: 0.52, writesToDepthBuffer: false, wrapRepeat: 1.0)
        case .sugarGlaze:
            return StyleOpticalProfile(metalness: 0.02, normalStrength: 0.40, normalIntensity: 0.16, fresnelExponent: 2.75, transparency: 0.94, clearCoat: 0.86, writesToDepthBuffer: true, wrapRepeat: 1.0)
        case .honeycombWax:
            return StyleOpticalProfile(metalness: 0.01, normalStrength: 0.56, normalIntensity: 0.28, fresnelExponent: 1.75, transparency: 1.0, clearCoat: 0.22 + wet * 0.14, writesToDepthBuffer: true, wrapRepeat: 1.0)
        case .chalkPowder:
            return StyleOpticalProfile(metalness: 0.0, normalStrength: 0.44, normalIntensity: 0.20, fresnelExponent: 1.15, transparency: 1.0, clearCoat: 0.0, writesToDepthBuffer: true, wrapRepeat: 1.0)
        case .blisteredCrust:
            return StyleOpticalProfile(metalness: 0.0, normalStrength: 0.56, normalIntensity: 0.26, fresnelExponent: 1.25, transparency: 1.0, clearCoat: 0.0, writesToDepthBuffer: true, wrapRepeat: 1.0)
        case .artisanSoap:
            return StyleOpticalProfile(metalness: 0.01, normalStrength: 0.30, normalIntensity: 0.13, fresnelExponent: 1.45, transparency: 1.0, clearCoat: 0.08, writesToDepthBuffer: true, wrapRepeat: 1.0)
        case .kineticSand:
            return StyleOpticalProfile(metalness: 0.02, normalStrength: 0.54, normalIntensity: 0.26, fresnelExponent: 1.25, transparency: 1.0, clearCoat: 0.0, writesToDepthBuffer: true, wrapRepeat: 1.0)
        case .crispBotanical:
            return StyleOpticalProfile(metalness: 0.01, normalStrength: 0.42, normalIntensity: 0.18, fresnelExponent: 1.45 + wet * 0.35, transparency: 1.0, clearCoat: wet * 0.26, writesToDepthBuffer: true, wrapRepeat: 1.0)
        case .floralFoam:
            return StyleOpticalProfile(metalness: 0.0, normalStrength: 0.60, normalIntensity: 0.28, fresnelExponent: 1.1, transparency: 1.0, clearCoat: 0.0, writesToDepthBuffer: true, wrapRepeat: 1.0)
        case .ceramicGlaze:
            return StyleOpticalProfile(metalness: 0.02, normalStrength: 0.28, normalIntensity: 0.11, fresnelExponent: 1.75, transparency: 1.0, clearCoat: 0.34, writesToDepthBuffer: true, wrapRepeat: 1.0)
        case .crystalMineral:
            return StyleOpticalProfile(metalness: 0.06, normalStrength: 0.52, normalIntensity: 0.25, fresnelExponent: 2.65, transparency: 0.86, clearCoat: 0.68, writesToDepthBuffer: true, wrapRepeat: 1.0)
        case .glossyPolymer:
            return StyleOpticalProfile(metalness: 0.03, normalStrength: 0.38, normalIntensity: 0.16, fresnelExponent: 2.65, transparency: 0.62, clearCoat: 0.58, writesToDepthBuffer: true, wrapRepeat: 1.0)
        case .waxSeal:
            return StyleOpticalProfile(metalness: 0.02, normalStrength: 0.40, normalIntensity: 0.16, fresnelExponent: 1.60, transparency: 1.0, clearCoat: 0.20, writesToDepthBuffer: true, wrapRepeat: 1.0)
        }
    }

    private static func albedoParameters(for style: SpecimenSurfaceStyle) -> StyleAlbedoProfile {
        switch style {
        case .frostedFruit:
            return StyleAlbedoProfile(maxLuma: 0.37, minLuma: 0.10, satBoost: 1.15, gamma: 1.32)
        case .crystalIce:
            return StyleAlbedoProfile(maxLuma: 0.31, minLuma: 0.16, satBoost: 1.45, gamma: 1.45)
        case .sugarGlaze:
            return StyleAlbedoProfile(maxLuma: 0.44, minLuma: 0.08, satBoost: 1.24, gamma: 1.22)
        case .honeycombWax:
            return StyleAlbedoProfile(maxLuma: 0.42, minLuma: 0.14, satBoost: 1.18, gamma: 1.38)
        case .chalkPowder:
            return StyleAlbedoProfile(maxLuma: 0.70, minLuma: 0.20, satBoost: 1.04, gamma: 1.06)
        case .blisteredCrust:
            return StyleAlbedoProfile(maxLuma: 0.44, minLuma: 0.14, satBoost: 1.12, gamma: 1.20)
        case .artisanSoap:
            return StyleAlbedoProfile(maxLuma: 0.36, minLuma: 0.18, satBoost: 1.55, gamma: 1.42)
        case .kineticSand:
            return StyleAlbedoProfile(maxLuma: 0.48, minLuma: 0.14, satBoost: 1.12, gamma: 1.16)
        case .crispBotanical:
            return StyleAlbedoProfile(maxLuma: 0.44, minLuma: 0.10, satBoost: 1.10, gamma: 1.22)
        case .floralFoam:
            return StyleAlbedoProfile(maxLuma: 0.36, minLuma: 0.12, satBoost: 1.16, gamma: 1.22)
        case .ceramicGlaze:
            return StyleAlbedoProfile(maxLuma: 0.68, minLuma: 0.14, satBoost: 1.06, gamma: 1.10)
        case .crystalMineral:
            return StyleAlbedoProfile(maxLuma: 0.62, minLuma: 0.16, satBoost: 1.28, gamma: 1.18)
        case .glossyPolymer:
            return StyleAlbedoProfile(maxLuma: 0.37, minLuma: 0.18, satBoost: 1.42, gamma: 1.65)
        case .waxSeal:
            return StyleAlbedoProfile(maxLuma: 0.36, minLuma: 0.08, satBoost: 1.10, gamma: 1.22)
        }
    }

    private static func isTranslucentStyle(_ style: SpecimenSurfaceStyle) -> Bool {
        switch style {
        case .frostedFruit, .crystalIce, .sugarGlaze, .crystalMineral, .glossyPolymer:
            return true
        case .honeycombWax, .chalkPowder, .blisteredCrust, .artisanSoap,
             .kineticSand, .crispBotanical, .floralFoam, .ceramicGlaze, .waxSeal:
            return false
        }
    }

    private static func styleSeed(for style: SpecimenSurfaceStyle) -> UInt32 {
        switch style {
        case .frostedFruit: return 1_009
        case .crystalIce: return 2_017
        case .sugarGlaze: return 3_023
        case .honeycombWax: return 4_027
        case .chalkPowder: return 5_039
        case .blisteredCrust: return 6_047
        case .artisanSoap: return 7_057
        case .kineticSand: return 8_069
        case .crispBotanical: return 9_091
        case .floralFoam: return 10_103
        case .ceramicGlaze: return 11_117
        case .crystalMineral: return 12_119
        case .glossyPolymer: return 13_127
        case .waxSeal: return 14_143
        }
    }

    // MARK: - Tileable Voronoi, Hexagonal Lattice & Sobel Normal Synthesis

    @inline(__always)
    private static func voronoiF1F2(
        u: Float,
        v: Float,
        grid: Int,
        siteX: [Float],
        siteY: [Float]
    ) -> (Float, Float) {
        let fGrid = Float(grid)
        let gu = u * fGrid
        let gv = v * fGrid
        let baseCX = Int(floor(gu))
        let baseCY = Int(floor(gv))

        var d1Sq: Float = 10.0
        var d2Sq: Float = 10.0

        for oy in -1...1 {
            let cy = baseCY + oy
            let ny = ((cy % grid) + grid) % grid
            let row = ny * grid
            for ox in -1...1 {
                let cx = baseCX + ox
                let nx = ((cx % grid) + grid) % grid
                let ci = row + nx
                let dx = gu - (Float(cx) + siteX[ci])
                let dy = gv - (Float(cy) + siteY[ci])
                let dSq = dx * dx + dy * dy
                if dSq < d1Sq {
                    d2Sq = d1Sq
                    d1Sq = dSq
                } else if dSq < d2Sq {
                    d2Sq = dSq
                }
            }
        }
        return (sqrt(max(d1Sq, 0.0)), sqrt(max(d2Sq, 0.0)))
    }

    @inline(__always)
    private static func voronoiFacet(
        u: Float,
        v: Float,
        grid: Int,
        siteX: [Float],
        siteY: [Float],
        seed: UInt32
    ) -> (Float, Float, Float) {
        let fGrid = Float(grid)
        let gu = u * fGrid
        let gv = v * fGrid
        let baseCX = Int(floor(gu))
        let baseCY = Int(floor(gv))

        var d1Sq: Float = 10.0
        var d2Sq: Float = 10.0
        var bestNX = 0
        var bestNY = 0

        for oy in -1...1 {
            let cy = baseCY + oy
            let ny = ((cy % grid) + grid) % grid
            let row = ny * grid
            for ox in -1...1 {
                let cx = baseCX + ox
                let nx = ((cx % grid) + grid) % grid
                let ci = row + nx
                let dx = gu - (Float(cx) + siteX[ci])
                let dy = gv - (Float(cy) + siteY[ci])
                let dSq = dx * dx + dy * dy
                if dSq < d1Sq {
                    d2Sq = d1Sq
                    d1Sq = dSq
                    bestNX = nx
                    bestNY = ny
                } else if dSq < d2Sq {
                    d2Sq = dSq
                }
            }
        }
        let cellTone = hashFloat(x: bestNX, y: bestNY, seed: seed &+ 911)
        return (sqrt(max(d1Sq, 0.0)), sqrt(max(d2Sq, 0.0)), cellTone)
    }

    /// Distance from nearest hexagonal cell wall (0.0 at wall center, ~0.5 at cell center).
    @inline(__always)
    private static func hexagonalCellWallDistance(u: Float, v: Float) -> Float {
        let sX: Float = 1.0
        let sY: Float = 1.7320508
        let halfSX: Float = 0.5
        let halfSY: Float = 0.8660254

        let ax = u - floor(u / sX) * sX - halfSX
        let ay = v - floor(v / sY) * sY - halfSY

        let u2 = u + halfSX
        let v2 = v + halfSY
        let bx = u2 - floor(u2 / sX) * sX - halfSX
        let by = v2 - floor(v2 / sY) * sY - halfSY

        let da = ax * ax + ay * ay
        let db = bx * bx + by * by
        let px = da < db ? abs(ax) : abs(bx)
        let py = da < db ? abs(ay) : abs(by)

        let hexMetric = max(px * 0.5 + py * 0.8660254, px)
        return max(0.0, 0.5 - hexMetric)
    }

    private static func makeNormalMapImage(
        fromHeight height: [Float],
        width: Int,
        height hSize: Int,
        strength: Float
    ) -> UIImage {
        let count = width * hSize
        var normalBytes = [UInt8](repeating: 255, count: count * 4)
        let wMask = width - 1
        let hMask = hSize - 1
        let isPow2 = (width & wMask) == 0 && (hSize & hMask) == 0

        for y in 0..<hSize {
            let yUp = isPow2 ? ((y - 1) & hMask) : ((y - 1 + hSize) % hSize)
            let yDn = isPow2 ? ((y + 1) & hMask) : ((y + 1) % hSize)
            let row = y * width
            let rowUp = yUp * width
            let rowDn = yDn * width

            for x in 0..<width {
                let xLt = isPow2 ? ((x - 1) & wMask) : ((x - 1 + width) % width)
                let xRt = isPow2 ? ((x + 1) & wMask) : ((x + 1) % width)

                let tl = height[rowUp + xLt]
                let tc = height[rowUp + x]
                let tr = height[rowUp + xRt]
                let ml = height[row + xLt]
                let mr = height[row + xRt]
                let bl = height[rowDn + xLt]
                let bc = height[rowDn + x]
                let br = height[rowDn + xRt]

                let dX = ((tr + 2.0 * mr + br) - (tl + 2.0 * ml + bl)) * strength
                let dY = ((bl + 2.0 * bc + br) - (tl + 2.0 * tc + tr)) * strength

                let nx = -dX
                let ny = -dY
                let nz: Float = 1.0
                let invLen = 1.0 / sqrt(nx * nx + ny * ny + nz * nz)

                let p4 = (row + x) * 4
                normalBytes[p4] = toByte(nx * invLen * 0.5 + 0.5)
                normalBytes[p4 + 1] = toByte(ny * invLen * 0.5 + 0.5)
                normalBytes[p4 + 2] = toByte(nz * invLen * 0.5 + 0.5)
                normalBytes[p4 + 3] = 255
            }
        }

        // Normal maps MUST remain strictly linear (never sRGB-gamma-decoded)
        return makeRGBAImage(bytes: normalBytes, width: width, height: hSize, isSRGB: false)
    }

    // MARK: - CoreGraphics Image Builders (Zero Force Unwraps)

    private static func makeRGBAImage(bytes: [UInt8], width: Int, height: Int, isSRGB: Bool) -> UIImage {
        let data = Data(bytes)
        guard let provider = CGDataProvider(data: data as CFData) else {
            return fallbackSolidImage(red: 72, green: 68, blue: 64)
        }
        let colorSpace: CGColorSpace
        if isSRGB, let srgb = CGColorSpace(name: CGColorSpace.sRGB) {
            colorSpace = srgb
        } else {
            colorSpace = CGColorSpaceCreateDeviceRGB()
        }
        let bitmapInfo = CGBitmapInfo(rawValue: CGImageAlphaInfo.noneSkipLast.rawValue)
        guard let cgImage = CGImage(
            width: width,
            height: height,
            bitsPerComponent: 8,
            bitsPerPixel: 32,
            bytesPerRow: width * 4,
            space: colorSpace,
            bitmapInfo: bitmapInfo,
            provider: provider,
            decode: nil,
            shouldInterpolate: true,
            intent: .defaultIntent
        ) else {
            return fallbackSolidImage(red: 72, green: 68, blue: 64)
        }
        return UIImage(cgImage: cgImage, scale: 1.0, orientation: .up)
    }

    private static func makeGrayscaleImage(bytes: [UInt8], width: Int, height: Int) -> UIImage {
        let data = Data(bytes)
        guard let provider = CGDataProvider(data: data as CFData) else {
            return fallbackSolidImage(red: 128, green: 128, blue: 128)
        }
        let colorSpace = CGColorSpaceCreateDeviceGray()
        let bitmapInfo = CGBitmapInfo(rawValue: CGImageAlphaInfo.none.rawValue)
        guard let cgImage = CGImage(
            width: width,
            height: height,
            bitsPerComponent: 8,
            bitsPerPixel: 8,
            bytesPerRow: width,
            space: colorSpace,
            bitmapInfo: bitmapInfo,
            provider: provider,
            decode: nil,
            shouldInterpolate: true,
            intent: .defaultIntent
        ) else {
            return fallbackSolidImage(red: 128, green: 128, blue: 128)
        }
        return UIImage(cgImage: cgImage, scale: 1.0, orientation: .up)
    }

    private static func fallbackSolidImage(red: UInt8, green: UInt8, blue: UInt8) -> UIImage {
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        var pixel: [UInt8] = [red, green, blue, 255]
        let bitmapInfo = CGBitmapInfo(rawValue: CGImageAlphaInfo.noneSkipLast.rawValue)
        if let ctx = CGContext(
            data: &pixel,
            width: 1,
            height: 1,
            bitsPerComponent: 8,
            bytesPerRow: 4,
            space: colorSpace,
            bitmapInfo: bitmapInfo.rawValue
        ), let cgImage = ctx.makeImage() {
            return UIImage(cgImage: cgImage, scale: 1.0, orientation: .up)
        }
        return UIImage()
    }

    // MARK: - Deterministic Seamless Tileable Noise & Color Math Helpers

    @inline(__always)
    private static func richGroundedAlbedo(
        from hex: UInt32,
        maxLuma: Float,
        minLuma: Float = 0.06,
        satBoost: Float = 1.12,
        gamma: Float = 1.15
    ) -> (Float, Float, Float) {
        let (r0, g0, b0) = rgbComponents(from: hex)
        let rawLuma = 0.299 * r0 + 0.587 * g0 + 0.114 * b0

        // Scale gamma smoothly with input brightness so already-grounded colors stay rich without double-darkening
        let brightnessFactor = smoothstep(maxLuma * 0.55, maxLuma * 1.10, rawLuma)
        let effGamma = 1.0 + (gamma - 1.0) * (0.35 + 0.65 * brightnessFactor)

        var r = effGamma > 1.001 ? powf(max(r0, 0.0), effGamma) : r0
        var g = effGamma > 1.001 ? powf(max(g0, 0.0), effGamma) : g0
        var b = effGamma > 1.001 ? powf(max(b0, 0.0), effGamma) : b0

        // Hue-preserving chroma enrichment around luminance so deep albedos stay jewel-saturated
        let lum0 = 0.299 * r + 0.587 * g + 0.114 * b
        let effSat = 1.0 + (satBoost - 1.0) * (0.45 + 0.55 * brightnessFactor)
        if effSat > 1.001 {
            r = clampUnitFloat(lum0 + (r - lum0) * effSat)
            g = clampUnitFloat(lum0 + (g - lum0) * effSat)
            b = clampUnitFloat(lum0 + (b - lum0) * effSat)
        }

        let luma = 0.299 * r + 0.587 * g + 0.114 * b
        let scale: Float
        if luma > maxLuma {
            scale = maxLuma / max(luma, 0.001)
        } else if luma < minLuma {
            scale = minLuma / max(luma, 0.015)
        } else {
            scale = 1.0
        }
        return (
            clampUnitFloat(r * scale),
            clampUnitFloat(g * scale),
            clampUnitFloat(b * scale)
        )
    }

    @inline(__always)
    private static func tileableValueNoise(
        u: Float,
        v: Float,
        periodX: Int,
        periodY: Int,
        seed: UInt32
    ) -> Float {
        let fx = u * Float(periodX)
        let fy = v * Float(periodY)
        let ix = Int(floor(fx))
        let iy = Int(floor(fy))
        let tx = fx - Float(ix)
        let ty = fy - Float(iy)

        let sx = tx * tx * (3.0 - 2.0 * tx)
        let sy = ty * ty * (3.0 - 2.0 * ty)

        let x0 = ((ix % periodX) + periodX) % periodX
        let x1 = (x0 + 1) % periodX
        let y0 = ((iy % periodY) + periodY) % periodY
        let y1 = (y0 + 1) % periodY

        let n00 = hashFloat(x: x0, y: y0, seed: seed)
        let n10 = hashFloat(x: x1, y: y0, seed: seed)
        let n01 = hashFloat(x: x0, y: y1, seed: seed)
        let n11 = hashFloat(x: x1, y: y1, seed: seed)

        let nx0 = n00 + (n10 - n00) * sx
        let nx1 = n01 + (n11 - n01) * sx
        return nx0 + (nx1 - nx0) * sy
    }

    @inline(__always)
    private static func hashFloat(x: Int, y: Int, seed: UInt32) -> Float {
        var h = UInt32(truncatingIfNeeded: x) &* 374_761_393
        h = h &+ (UInt32(truncatingIfNeeded: y) &* 668_265_263)
        h = h &+ (seed &* 2_246_822_519)
        h = (h ^ (h >> 13)) &* 1_274_126_177
        h = h ^ (h >> 16)
        return Float(h & 0x00FF_FFFF) * (1.0 / 16_777_215.0)
    }

    @inline(__always)
    private static func fastSin(_ radians: Float) -> Float {
        let twoPi: Float = 6.2831853
        let pi: Float = 3.1415927
        var x = radians.truncatingRemainder(dividingBy: twoPi)
        if x > pi { x -= twoPi }
        if x < -pi { x += twoPi }
        let b: Float = 1.27323954
        let c: Float = -0.40528473
        let y = b * x + c * x * abs(x)
        return 0.225 * (y * abs(y) - y) + y
    }

    @inline(__always)
    private static func smoothstep(_ edge0: Float, _ edge1: Float, _ x: Float) -> Float {
        let span = edge1 - edge0
        if abs(span) < 1e-6 { return x >= edge1 ? 1.0 : 0.0 }
        let t = clampUnitFloat((x - edge0) / span)
        return t * t * (3.0 - 2.0 * t)
    }

    @inline(__always)
    private static func wrappedDelta(_ d: Float) -> Float {
        var val = d
        if val > 0.5 { val -= 1.0 }
        if val < -0.5 { val += 1.0 }
        return val
    }

    @inline(__always)
    private static func lerp(_ a: Float, _ b: Float, _ t: Float) -> Float {
        a + (b - a) * t
    }

    @inline(__always)
    private static func clamp01(_ value: Double) -> Double {
        guard value.isFinite else { return 0.0 }
        return min(max(value, 0.0), 1.0)
    }

    @inline(__always)
    private static func clampUnitFloat(_ value: Float) -> Float {
        guard value.isFinite else { return 0.0 }
        return min(max(value, 0.0), 1.0)
    }

    @inline(__always)
    private static func clampFloat(_ value: Float, min lo: Float, max hi: Float) -> Float {
        guard value.isFinite else { return lo }
        return Swift.min(Swift.max(value, lo), hi)
    }

    @inline(__always)
    private static func toByte(_ unit: Float) -> UInt8 {
        let clamped = clampUnitFloat(unit)
        return UInt8(min(max(Int(clamped * 255.0 + 0.5), 0), 255))
    }

    @inline(__always)
    private static func rgbComponents(from hex: UInt32) -> (Float, Float, Float) {
        let r = Float((hex >> 16) & 0xFF) * (1.0 / 255.0)
        let g = Float((hex >> 8) & 0xFF) * (1.0 / 255.0)
        let b = Float(hex & 0xFF) * (1.0 / 255.0)
        return (r, g, b)
    }
}
