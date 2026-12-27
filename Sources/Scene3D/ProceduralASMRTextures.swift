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
        baseHex: UInt32 = 0x3D6E52,
        innerHex: UInt32 = 0x7EC28A,
        wetness: Double = 0.65,
        crackIntensity: Double = 0.0
    ) -> ASMRMaterialPreset {
        .specimen(baseHex: baseHex, innerHex: innerHex, wetness: wetness, crackIntensity: crackIntensity, style: .frostedFruit)
    }

    public static func crystalIce(
        baseHex: UInt32 = 0xA8D6E4,
        innerHex: UInt32 = 0xDDF2F8,
        wetness: Double = 0.55,
        crackIntensity: Double = 0.0
    ) -> ASMRMaterialPreset {
        .specimen(baseHex: baseHex, innerHex: innerHex, wetness: wetness, crackIntensity: crackIntensity, style: .crystalIce)
    }

    public static func sugarGlaze(
        baseHex: UInt32 = 0xA83228,
        innerHex: UInt32 = 0xD68F3C,
        wetness: Double = 0.35,
        crackIntensity: Double = 0.0
    ) -> ASMRMaterialPreset {
        .specimen(baseHex: baseHex, innerHex: innerHex, wetness: wetness, crackIntensity: crackIntensity, style: .sugarGlaze)
    }

    public static func honeycombWax(
        baseHex: UInt32 = 0xC48A28,
        innerHex: UInt32 = 0x995812,
        wetness: Double = 0.85,
        crackIntensity: Double = 0.0
    ) -> ASMRMaterialPreset {
        .specimen(baseHex: baseHex, innerHex: innerHex, wetness: wetness, crackIntensity: crackIntensity, style: .honeycombWax)
    }

    public static func chalkPowder(
        baseHex: UInt32 = 0xCFC8BC,
        innerHex: UInt32 = 0xE0DAD0,
        wetness: Double = 0.0,
        crackIntensity: Double = 0.0
    ) -> ASMRMaterialPreset {
        .specimen(baseHex: baseHex, innerHex: innerHex, wetness: wetness, crackIntensity: crackIntensity, style: .chalkPowder)
    }

    public static func blisteredCrust(
        baseHex: UInt32 = 0x9A6532,
        innerHex: UInt32 = 0xD4BF98,
        wetness: Double = 0.05,
        crackIntensity: Double = 0.0
    ) -> ASMRMaterialPreset {
        .specimen(baseHex: baseHex, innerHex: innerHex, wetness: wetness, crackIntensity: crackIntensity, style: .blisteredCrust)
    }

    public static func artisanSoap(
        baseHex: UInt32 = 0x8F7AA8,
        innerHex: UInt32 = 0xCEC2DC,
        wetness: Double = 0.12,
        crackIntensity: Double = 0.0
    ) -> ASMRMaterialPreset {
        .specimen(baseHex: baseHex, innerHex: innerHex, wetness: wetness, crackIntensity: crackIntensity, style: .artisanSoap)
    }

    public static func kineticSand(
        baseHex: UInt32 = 0xB8936A,
        innerHex: UInt32 = 0xD2B28A,
        wetness: Double = 0.18,
        crackIntensity: Double = 0.0
    ) -> ASMRMaterialPreset {
        .specimen(baseHex: baseHex, innerHex: innerHex, wetness: wetness, crackIntensity: crackIntensity, style: .kineticSand)
    }

    public static func crispBotanical(
        baseHex: UInt32 = 0x3A6E3E,
        innerHex: UInt32 = 0xB5D4A2,
        wetness: Double = 0.55,
        crackIntensity: Double = 0.0
    ) -> ASMRMaterialPreset {
        .specimen(baseHex: baseHex, innerHex: innerHex, wetness: wetness, crackIntensity: crackIntensity, style: .crispBotanical)
    }

    public static func floralFoam(
        baseHex: UInt32 = 0x3D6E48,
        innerHex: UInt32 = 0x294E32,
        wetness: Double = 0.0,
        crackIntensity: Double = 0.0
    ) -> ASMRMaterialPreset {
        .specimen(baseHex: baseHex, innerHex: innerHex, wetness: wetness, crackIntensity: crackIntensity, style: .floralFoam)
    }

    public static func ceramicGlaze(
        baseHex: UInt32 = 0xCDC6B8,
        innerHex: UInt32 = 0xA89E8E,
        wetness: Double = 0.10,
        crackIntensity: Double = 0.0
    ) -> ASMRMaterialPreset {
        .specimen(baseHex: baseHex, innerHex: innerHex, wetness: wetness, crackIntensity: crackIntensity, style: .ceramicGlaze)
    }

    public static func crystalMineral(
        baseHex: UInt32 = 0xC695A4,
        innerHex: UInt32 = 0xE2C4CE,
        wetness: Double = 0.15,
        crackIntensity: Double = 0.0
    ) -> ASMRMaterialPreset {
        .specimen(baseHex: baseHex, innerHex: innerHex, wetness: wetness, crackIntensity: crackIntensity, style: .crystalMineral)
    }

    public static func glossyPolymer(
        baseHex: UInt32 = 0x9BC6D4,
        innerHex: UInt32 = 0xCEE6EE,
        wetness: Double = 0.35,
        crackIntensity: Double = 0.0
    ) -> ASMRMaterialPreset {
        .specimen(baseHex: baseHex, innerHex: innerHex, wetness: wetness, crackIntensity: crackIntensity, style: .glossyPolymer)
    }

    public static func waxSeal(
        baseHex: UInt32 = 0x8E272A,
        innerHex: UInt32 = 0x5C1518,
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
/// - **Grounded physical albedos**: Luminance is gently anchored in rich physical ranges so highlights
///   never wash out to flat white under PBR studio lighting.
/// - **Controlled surface relief**: `normalIntensity` is strictly bounded to `0.08...0.32`.
/// - **Dynamic 5-stage visual fracture fissures**: Quantized buckets `0, 1, 2, 3, 4` draw glowing frost/crystal
///   cleavage veins or shadowed inner-flesh fissures directly into diffuse, normal, and roughness maps.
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
        let boostedNormal = min(max(set.normalIntensity + CGFloat(safeCrack * 0.045), 0.08), 0.32)
        material.normal.intensity = boostedNormal

        // Faint crystalline frost-vein internal scatter glow when translucent specimens approach shatter
        if isTranslucentStyle(style), safeCrack > 0.18 {
            let (ir, ig, ib) = rgbComponents(from: specimen.innerHex)
            let glowR = CGFloat(lerp(ir, 0.92, 0.55))
            let glowG = CGFloat(lerp(ig, 0.96, 0.55))
            let glowB = CGFloat(lerp(ib, 1.00, 0.55))
            material.emission.contents = UIColor(red: glowR, green: glowG, blue: glowB, alpha: 1.0)
            material.emission.intensity = CGFloat(safeCrack * 0.14)
        } else {
            material.emission.contents = UIColor.black
            material.emission.intensity = 0.0
        }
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
        material.clearCoatRoughness.contents = NSNumber(value: 0.08)

        if set.transparency < 0.99 {
            material.transparency = set.transparency
            material.transparencyMode = .aOne
            material.blendMode = .alpha
            material.writesToDepthBuffer = true
            material.isDoubleSided = false
        } else {
            material.transparency = 1.0
            material.transparencyMode = .aOne
            material.blendMode = .alpha
            material.writesToDepthBuffer = true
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
            return generateWood(
                size: size,
                seed: 207,
                heartRGB: (0.427, 0.290, 0.180),
                springRGB: (0.545, 0.392, 0.263),
                poreRGB: (0.310, 0.200, 0.118),
                roughRange: (0.60, 0.74),
                metalness: 0.02,
                normalStrength: 0.36,
                normalIntensity: 0.18,
                knotCount: 1,
                ringFrequency: 6.0,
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
        var roughness = [UInt8](repeating: 150, count: count)
        var height = [Float](repeating: 0.5, count: count)

        let invSize = 1.0 / Float(size)
        let seed: UInt32 = 401
        // Grounded dark honed basalt slate (#18191E to #25272F)
        let deepRGB: (Float, Float, Float) = (0.094, 0.098, 0.118)
        let midRGB: (Float, Float, Float) = (0.145, 0.153, 0.184)
        let micaRGB: (Float, Float, Float) = (0.255, 0.268, 0.302)

        for y in 0..<size {
            let v = Float(y) * invSize
            let row = y * size
            for x in 0..<size {
                let u = Float(x) * invSize
                let strata = tileableValueNoise(u: u, v: v, periodX: 3, periodY: 8, seed: seed)
                let cleft = tileableValueNoise(u: u, v: v, periodX: 10, periodY: 18, seed: seed &+ 19)
                let micro = tileableValueNoise(u: u, v: v, periodX: 48, periodY: 48, seed: seed &+ 37)

                let ledge = smoothstep(0.32, 0.68, strata * 0.65 + cleft * 0.35)
                let mixVal = clampUnitFloat(ledge * 0.72 + micro * 0.28)
                var r = lerp(deepRGB.0, midRGB.0, mixVal)
                var g = lerp(deepRGB.1, midRGB.1, mixVal)
                var b = lerp(deepRGB.2, midRGB.2, mixVal)

                // Subtle mineral quartz sparkle specks
                let glint = hashFloat(x: x >> 1, y: y >> 1, seed: seed &+ 71)
                let mica: Float = glint > 0.985 ? (glint - 0.985) * 32.0 : 0.0
                if mica > 0.0 {
                    r = lerp(r, micaRGB.0, mica * 0.45)
                    g = lerp(g, micaRGB.1, mica * 0.45)
                    b = lerp(b, micaRGB.2, mica * 0.45)
                }

                let idx = row + x
                let p4 = idx * 4
                diffuse[p4] = toByte(r)
                diffuse[p4 + 1] = toByte(g)
                diffuse[p4 + 2] = toByte(b)
                diffuse[p4 + 3] = 255

                height[idx] = clampUnitFloat(0.42 + ledge * 0.32 + (micro - 0.5) * 0.12)
                let rough = clampFloat(0.48 + (1.0 - ledge) * 0.16 + (micro - 0.5) * 0.06 - mica * 0.14, min: 0.42, max: 0.68)
                roughness[idx] = toByte(rough)
            }
        }

        return ASMRPBRTextureSet(
            diffuse: makeRGBAImage(bytes: diffuse, width: size, height: size, isSRGB: true),
            normal: makeNormalMapImage(fromHeight: height, width: size, height: size, strength: 0.38),
            roughness: makeGrayscaleImage(bytes: roughness, width: size, height: size),
            metalness: 0.04,
            normalIntensity: 0.16,
            fresnelExponent: 1.5,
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
        // Grounded Italian Carrara ivory (#CFCAC0 -> #BEB8AD) — never blows out to clipped white!
        let stoneLight: (Float, Float, Float) = (0.812, 0.792, 0.753)
        let stoneMid: (Float, Float, Float) = (0.745, 0.722, 0.678)
        let veinCool: (Float, Float, Float) = (0.482, 0.494, 0.518)
        let veinGold: (Float, Float, Float) = (0.635, 0.561, 0.443)

        for y in 0..<size {
            let v = Float(y) * invSize
            let row = y * size
            for x in 0..<size {
                let u = Float(x) * invSize
                let warp1 = tileableValueNoise(u: u, v: v, periodX: 3, periodY: 3, seed: seed)
                let warp2 = tileableValueNoise(u: u, v: v, periodX: 7, periodY: 7, seed: seed &+ 17)
                let warp3 = tileableValueNoise(u: u, v: v, periodX: 16, periodY: 16, seed: seed &+ 31)
                let fbm = warp1 * 0.55 + warp2 * 0.30 + warp3 * 0.15

                // Diagonal feathery mineral veins
                let phase = (u * 2.0 + v * 1.0 + fbm * 1.45) * twoPi
                let veinSin = abs(fastSin(phase))
                let primaryVein = powf(max(0.0, 1.0 - veinSin), 6.5)
                let secondaryVein = powf(max(0.0, 1.0 - abs(fastSin((u * 4.0 - v * 2.0 + fbm * 2.1) * twoPi))), 9.0)

                var r = lerp(stoneMid.0, stoneLight.0, 0.35 + warp1 * 0.65)
                var g = lerp(stoneMid.1, stoneLight.1, 0.35 + warp1 * 0.65)
                var b = lerp(stoneMid.2, stoneLight.2, 0.35 + warp1 * 0.65)

                let coolAmt = clampUnitFloat(primaryVein * 0.58 + secondaryVein * 0.32)
                r = lerp(r, veinCool.0, coolAmt)
                g = lerp(g, veinCool.1, coolAmt)
                b = lerp(b, veinCool.2, coolAmt)

                // Whisper of warm champagne calcite trace along fine secondary veins
                let goldAmt = clampUnitFloat(secondaryVein * 0.28)
                r = lerp(r, veinGold.0, goldAmt)
                g = lerp(g, veinGold.1, goldAmt)
                b = lerp(b, veinGold.2, goldAmt)

                let idx = row + x
                let p4 = idx * 4
                diffuse[p4] = toByte(r)
                diffuse[p4 + 1] = toByte(g)
                diffuse[p4 + 2] = toByte(b)
                diffuse[p4 + 3] = 255

                height[idx] = clampUnitFloat(0.52 + (warp3 - 0.5) * 0.06 - primaryVein * 0.10)
                let rough = clampFloat(0.24 + primaryVein * 0.11 + (1.0 - warp2) * 0.05, min: 0.22, max: 0.40)
                roughness[idx] = toByte(rough)
            }
        }

        return ASMRPBRTextureSet(
            diffuse: makeRGBAImage(bytes: diffuse, width: size, height: size, isSRGB: true),
            normal: makeNormalMapImage(fromHeight: height, width: size, height: size, strength: 0.24),
            roughness: makeGrayscaleImage(bytes: roughness, width: size, height: size),
            metalness: 0.02,
            normalIntensity: 0.10,
            fresnelExponent: 1.65,
            wrapRepeat: 2.0,
            resolution: size
        )
    }

    private static func generateVelvetBooth(size: Int) -> ASMRPBRTextureSet {
        let count = size * size
        var diffuse = [UInt8](repeating: 255, count: count * 4)
        var roughness = [UInt8](repeating: 215, count: count)
        var height = [Float](repeating: 0.5, count: count)

        let invSize = 1.0 / Float(size)
        let seed: UInt32 = 613
        // Rich acoustic dark obsidian-plum velvet (#1A1620 -> #292332)
        let deepRGB: (Float, Float, Float) = (0.102, 0.086, 0.125)
        let napRGB: (Float, Float, Float) = (0.172, 0.145, 0.208)

        for y in 0..<size {
            let v = Float(y) * invSize
            let row = y * size
            for x in 0..<size {
                let u = Float(x) * invSize
                let sheen = tileableValueNoise(u: u, v: v, periodX: 3, periodY: 4, seed: seed)
                let weaveU = tileableValueNoise(u: u, v: v, periodX: 64, periodY: 16, seed: seed &+ 13)
                let weaveV = tileableValueNoise(u: u, v: v, periodX: 16, periodY: 64, seed: seed &+ 29)
                let pile = tileableValueNoise(u: u, v: v, periodX: 96, periodY: 96, seed: seed &+ 53)

                let fabricMix = clampUnitFloat(sheen * 0.55 + (weaveU * 0.5 + weaveV * 0.5) * 0.25 + pile * 0.20)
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
                let rough = clampFloat(0.78 + (1.0 - sheen) * 0.12 + (pile - 0.5) * 0.06, min: 0.76, max: 0.94)
                roughness[idx] = toByte(rough)
            }
        }

        return ASMRPBRTextureSet(
            diffuse: makeRGBAImage(bytes: diffuse, width: size, height: size, isSRGB: true),
            normal: makeNormalMapImage(fromHeight: height, width: size, height: size, strength: 0.34),
            roughness: makeGrayscaleImage(bytes: roughness, width: size, height: size),
            metalness: 0.0,
            normalIntensity: 0.14,
            fresnelExponent: 1.9,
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
            for x in 0..<size {
                let u = Float(x) * invSize

                let warpLow = tileableValueNoise(u: u, v: v, periodX: 2, periodY: 3, seed: seed)
                let warpMid = tileableValueNoise(u: u, v: v, periodX: 3, periodY: 6, seed: seed &+ 17)
                let warp = (warpLow - 0.5) * 0.22 + (warpMid - 0.5) * 0.08

                var knotInfluence: Float = 0.0
                if knotCount >= 1 {
                    let du1 = wrappedDelta(u - 0.31) * 0.90
                    let dv1 = wrappedDelta(v - 0.36) * 2.8
                    knotInfluence += exp(-sqrt(du1 * du1 + dv1 * dv1) * 7.5) * 0.55
                }
                if knotCount >= 2 {
                    let du2 = wrappedDelta(u - 0.73) * 1.00
                    let dv2 = wrappedDelta(v - 0.74) * 3.1
                    knotInfluence += exp(-sqrt(du2 * du2 + dv2 * dv2) * 8.5) * 0.44
                }

                let archBend = 0.12 * fastSin((u + warpLow * 0.35) * twoPi)
                let ringPhase = (v + warp + archBend) * ringFrequency + knotInfluence * 1.10
                let ringWave = 0.5 + 0.5 * fastSin(ringPhase * twoPi)
                let ringSoft = ringWave * ringWave * (3.0 - 2.0 * ringWave)
                let invRing = 1.0 - ringWave
                let latewood = invRing * invRing * invRing

                let fiber = tileableValueNoise(u: u, v: v, periodX: 5, periodY: 48, seed: seed &+ 31)
                let fine = tileableValueNoise(u: u, v: v, periodX: 8, periodY: 96, seed: seed &+ 43)
                let microPore = tileableValueNoise(u: u, v: v, periodX: 10, periodY: 112, seed: seed &+ 53)
                let poreMask: Float = microPore < 0.24 ? (0.24 - microPore) * 3.2 : 0.0

                let fiberBlend = fiber * 0.62 + fine * 0.38
                let grainMix = clampUnitFloat(ringSoft * 0.58 + fiberBlend * 0.30 + warpLow * 0.12)
                var r = lerp(heartRGB.0, springRGB.0, grainMix)
                var g = lerp(heartRGB.1, springRGB.1, grainMix)
                var b = lerp(heartRGB.2, springRGB.2, grainMix)

                let darkBlend = clampUnitFloat(latewood * 0.42 + poreMask * 0.46 + knotInfluence * 0.24)
                r = lerp(r, poreRGB.0, darkBlend)
                g = lerp(g, poreRGB.1, darkBlend)
                b = lerp(b, poreRGB.2, darkBlend)

                let idx = row + x
                let p4 = idx * 4
                diffuse[p4] = toByte(r)
                diffuse[p4 + 1] = toByte(g)
                diffuse[p4 + 2] = toByte(b)
                diffuse[p4 + 3] = 255

                height[idx] = clampUnitFloat(0.52 + (ringSoft - 0.5) * 0.14 + (fiberBlend - 0.5) * 0.10 - latewood * 0.08 - poreMask * 0.18)
                let roughMix = clampUnitFloat(0.18 + (1.0 - grainMix) * 0.42 + latewood * 0.18 + poreMask * 0.32)
                roughness[idx] = toByte(clampUnitFloat(roughRange.0 + roughSpan * roughMix))
            }
        }

        return ASMRPBRTextureSet(
            diffuse: makeRGBAImage(bytes: diffuse, width: size, height: size, isSRGB: true),
            normal: makeNormalMapImage(fromHeight: height, width: size, height: size, strength: normalStrength),
            roughness: makeGrayscaleImage(bytes: roughness, width: size, height: size),
            metalness: metalness,
            normalIntensity: normalIntensity,
            fresnelExponent: 1.4,
            wrapRepeat: wrapRepeat,
            resolution: size
        )
    }

    // MARK: - Unified 14-Style Photorealistic Specimen Generator + 5-Stage Dynamic Crack Fissures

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

        // Ground diffuse albedo cleanly so highlights under studio PBR lighting never clip to flat white
        let baseRGB = groundedAlbedo(from: baseHex, maxLuma: maxLumaForStyle(style))
        let innerRGB = groundedAlbedo(from: innerHex, maxLuma: 0.86)
        let seed: UInt32 = (baseHex & 0xFFFF) ^ ((innerHex & 0xFFFF) &* 31) ^ styleSeed(for: style)

        // Precompute Voronoi fracture site lattices ONLY when crackBucket > 0 (fast zero-overhead pristine mode!)
        let primaryCells = 6
        let secondaryCells = 12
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
            if crackBucket >= 3 {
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

        let isLuminousCrack = isTranslucentStyle(style)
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
                    // Glistening fruit skin dusted with sparkling powdery rime frost crystals
                    let skinVar = tileableValueNoise(u: u, v: v, periodX: 6, periodY: 6, seed: seed)
                    let frostCloud = tileableValueNoise(u: u, v: v, periodX: 14, periodY: 14, seed: seed &+ 17)
                    let rimeCrystal = tileableValueNoise(u: u, v: v, periodX: 64, periodY: 64, seed: seed &+ 37)
                    let glint = hashFloat(x: x >> 1, y: y >> 1, seed: seed &+ 59)

                    let skinTone = 0.86 + skinVar * 0.24
                    r = clampUnitFloat(baseRGB.0 * skinTone)
                    g = clampUnitFloat(baseRGB.1 * skinTone)
                    b = clampUnitFloat(baseRGB.2 * skinTone)

                    // Frost bloom halo & sharp rime micro-crystals
                    let frostMask = clampUnitFloat(smoothstep(0.32, 0.78, frostCloud * 0.65 + rimeCrystal * 0.35) * 0.52)
                    let sparkle: Float = glint > 0.972 ? 0.58 : 0.0
                    let iceDust = clampUnitFloat(frostMask + sparkle * 0.35)
                    r = lerp(r, 0.86, iceDust)
                    g = lerp(g, 0.92, iceDust)
                    b = lerp(b, 0.96, iceDust)

                    h = clampUnitFloat(0.46 + (frostCloud - 0.5) * 0.18 + (rimeCrystal - 0.5) * 0.22 + sparkle * 0.18)
                    rough = clampFloat(lerp(0.30, 0.72, frostMask) - wetness * 0.14 - sparkle * 0.22, min: 0.14, max: 0.78)

                case .crystalIce:
                    // Deep translucent arctic ice with internal frozen air micro-bubbles & glacial striations
                    let stria = tileableValueNoise(u: u, v: v, periodX: 4, periodY: 14, seed: seed)
                    let cloud = tileableValueNoise(u: u, v: v, periodX: 10, periodY: 10, seed: seed &+ 23)
                    let micro = tileableValueNoise(u: u, v: v, periodX: 42, periodY: 42, seed: seed &+ 41)
                    let bubble = tileableValueNoise(u: u, v: v, periodX: 28, periodY: 28, seed: seed &+ 73)
                    let internalVein = powf(clampUnitFloat(1.0 - abs(stria - 0.5) * 3.8), 3.0)
                    let frozenSpeck: Float = bubble > 0.84 ? (bubble - 0.84) * 3.5 : 0.0

                    let mixInner = clampUnitFloat(cloud * 0.35 + internalVein * 0.42 + frozenSpeck * 0.45)
                    r = lerp(baseRGB.0, innerRGB.0, mixInner)
                    g = lerp(baseRGB.1, innerRGB.1, mixInner)
                    b = lerp(baseRGB.2, innerRGB.2, mixInner)

                    h = clampUnitFloat(0.50 + (stria - 0.5) * 0.16 + (micro - 0.5) * 0.08 + internalVein * 0.10)
                    rough = clampFloat(0.06 + internalVein * 0.10 + frozenSpeck * 0.12 + (micro - 0.5) * 0.04, min: 0.05, max: 0.28)

                case .sugarGlaze:
                    // Glossy candied sugar glass / caramelized brûlée with warm amber heat swirls
                    let swirl1 = tileableValueNoise(u: u, v: v, periodX: 5, periodY: 5, seed: seed)
                    let swirl2 = tileableValueNoise(u: u, v: v, periodX: 14, periodY: 14, seed: seed &+ 19)
                    let blister = tileableValueNoise(u: u, v: v, periodX: 30, periodY: 30, seed: seed &+ 43)
                    let caramelMix = clampUnitFloat(smoothstep(0.28, 0.76, swirl1 * 0.6 + swirl2 * 0.4))

                    r = lerp(baseRGB.0, innerRGB.0, caramelMix * 0.48)
                    g = lerp(baseRGB.1, innerRGB.1, caramelMix * 0.48)
                    b = lerp(baseRGB.2, innerRGB.2, caramelMix * 0.48)

                    let heatDark = smoothstep(0.76, 0.96, blister) * 0.24
                    r *= (1.0 - heatDark)
                    g *= (1.0 - heatDark * 1.15)
                    b *= (1.0 - heatDark * 1.25)

                    h = clampUnitFloat(0.50 + (swirl1 - 0.5) * 0.14 + (blister - 0.5) * 0.24)
                    rough = clampFloat(0.08 + (1.0 - wetness) * 0.06 + heatDark * 0.18, min: 0.06, max: 0.26)

                case .honeycombWax:
                    // Exact geometric hexagonal beeswax walls with glistening recessed golden honey cells
                    let hexEdge = hexagonalCellWallDistance(u: u * 7.0, v: v * 7.0)
                    let wallMask = smoothstep(0.11, 0.04, hexEdge)
                    let organic = tileableValueNoise(u: u, v: v, periodX: 24, periodY: 24, seed: seed)

                    // Wax rim vs deep glowing honey pool
                    r = lerp(innerRGB.0, baseRGB.0, wallMask)
                    g = lerp(innerRGB.1, baseRGB.1, wallMask)
                    b = lerp(innerRGB.2, baseRGB.2, wallMask)

                    let tone = 0.90 + organic * 0.20
                    r = clampUnitFloat(r * tone)
                    g = clampUnitFloat(g * tone)
                    b = clampUnitFloat(b * tone)

                    h = clampUnitFloat(0.26 + wallMask * 0.56 + (organic - 0.5) * 0.08)
                    // Raised beeswax walls are waxy satin (0.50); honey pools are glossy liquid (0.12)
                    rough = clampFloat(lerp(0.12, 0.54, wallMask) - wetness * 0.05, min: 0.08, max: 0.62)

                case .chalkPowder:
                    // Ultra-matte compressed magnesium-carbonate chalk / velvet pressed powder
                    let press = tileableValueNoise(u: u, v: v, periodX: 6, periodY: 16, seed: seed)
                    let grain = tileableValueNoise(u: u, v: v, periodX: 48, periodY: 48, seed: seed &+ 29)
                    let dust = tileableValueNoise(u: u, v: v, periodX: 96, periodY: 96, seed: seed &+ 53)
                    let blend = clampUnitFloat(press * 0.35 + grain * 0.40 + dust * 0.25)

                    r = lerp(baseRGB.0 * 0.88, innerRGB.0, blend * 0.45)
                    g = lerp(baseRGB.1 * 0.88, innerRGB.1, blend * 0.45)
                    b = lerp(baseRGB.2 * 0.88, innerRGB.2, blend * 0.45)

                    h = clampUnitFloat(0.44 + (press - 0.5) * 0.16 + (grain - 0.5) * 0.22 + (dust - 0.5) * 0.18)
                    rough = clampFloat(0.84 + (1.0 - press) * 0.08 + (dust - 0.5) * 0.06, min: 0.82, max: 0.96)

                case .blisteredCrust:
                    // Artisan toasted bakery crust with Maillard blisters & flour-dusted scoring valleys
                    let dome = tileableValueNoise(u: u, v: v, periodX: 8, periodY: 8, seed: seed)
                    let blister = tileableValueNoise(u: u, v: v, periodX: 22, periodY: 22, seed: seed &+ 19)
                    let flake = tileableValueNoise(u: u, v: v, periodX: 54, periodY: 54, seed: seed &+ 47)
                    let scoreLine = abs(fastSin((u * 3.0 + v * 1.5 + dome * 0.35) * twoPi))
                    let flourDust = clampUnitFloat(smoothstep(0.18, 0.0, scoreLine) * 0.65)

                    let toast = smoothstep(0.35, 0.82, dome * 0.55 + blister * 0.45)
                    r = lerp(baseRGB.0 * 0.72, baseRGB.0 * 1.12, toast)
                    g = lerp(baseRGB.1 * 0.62, baseRGB.1 * 1.06, toast)
                    b = lerp(baseRGB.2 * 0.54, baseRGB.2 * 1.02, toast)

                    r = clampUnitFloat(lerp(r, innerRGB.0, flourDust))
                    g = clampUnitFloat(lerp(g, innerRGB.1, flourDust))
                    b = clampUnitFloat(lerp(b, innerRGB.2, flourDust))

                    h = clampUnitFloat(0.36 + toast * 0.36 + (flake - 0.5) * 0.20 - flourDust * 0.14)
                    rough = clampFloat(0.56 + flourDust * 0.26 + (1.0 - toast) * 0.14, min: 0.52, max: 0.88)

                case .artisanSoap:
                    // Silky cold-process marbled artisan soap with creamy botanical ribbon swirls
                    let w1 = tileableValueNoise(u: u, v: v, periodX: 3, periodY: 4, seed: seed)
                    let w2 = tileableValueNoise(u: u, v: v, periodX: 7, periodY: 9, seed: seed &+ 17)
                    let swirl = 0.5 + 0.5 * fastSin((u * 2.0 + v * 3.0 + w1 * 1.9 + w2 * 0.65) * twoPi)
                    let creamy = smoothstep(0.32, 0.72, swirl)
                    let speck = hashFloat(x: x >> 2, y: y >> 2, seed: seed &+ 61)
                    let botanicalFlecks: Float = speck > 0.986 ? 0.45 : 0.0

                    r = lerp(baseRGB.0, innerRGB.0, creamy * 0.58)
                    g = lerp(baseRGB.1, innerRGB.1, creamy * 0.58)
                    b = lerp(baseRGB.2, innerRGB.2, creamy * 0.58)

                    if botanicalFlecks > 0.0 {
                        r *= (1.0 - botanicalFlecks * 0.45)
                        g *= (1.0 - botanicalFlecks * 0.42)
                        b *= (1.0 - botanicalFlecks * 0.38)
                    }

                    h = clampUnitFloat(0.50 + (creamy - 0.5) * 0.08 + botanicalFlecks * 0.12)
                    rough = clampFloat(0.30 + (1.0 - creamy) * 0.09 + botanicalFlecks * 0.20, min: 0.26, max: 0.50)

                case .kineticSand:
                    // Micro-granular cohesive sand grains with subtle shimmering mineral quartz crystals
                    let clump = tileableValueNoise(u: u, v: v, periodX: 10, periodY: 10, seed: seed)
                    let midGrain = tileableValueNoise(u: u, v: v, periodX: 44, periodY: 44, seed: seed &+ 23)
                    let fineGrain = hashFloat(x: x, y: y, seed: seed &+ 59)
                    let sparkle: Float = fineGrain > 0.968 ? 0.55 : 0.0

                    let sandMix = clampUnitFloat(clump * 0.30 + midGrain * 0.40 + fineGrain * 0.30)
                    r = lerp(baseRGB.0 * 0.84, innerRGB.0, sandMix * 0.65)
                    g = lerp(baseRGB.1 * 0.84, innerRGB.1, sandMix * 0.65)
                    b = lerp(baseRGB.2 * 0.84, innerRGB.2, sandMix * 0.65)

                    if sparkle > 0.0 {
                        r = lerp(r, 0.88, sparkle * 0.42)
                        g = lerp(g, 0.86, sparkle * 0.42)
                        b = lerp(b, 0.80, sparkle * 0.42)
                    }

                    h = clampUnitFloat(0.32 + midGrain * 0.38 + fineGrain * 0.26)
                    rough = clampFloat(0.72 + (1.0 - sandMix) * 0.14 - wetness * 0.18 - sparkle * 0.32, min: 0.38, max: 0.90)

                case .crispBotanical:
                    // Natural plant epidermis with directional vascular veins & crisp turgor micro-pores
                    let vein = tileableValueNoise(u: u, v: v, periodX: 4, periodY: 24, seed: seed)
                    let rib = 0.5 + 0.5 * fastSin((u * 12.0 + vein * 1.4) * twoPi)
                    let pores = tileableValueNoise(u: u, v: v, periodX: 48, periodY: 48, seed: seed &+ 31)
                    let toneMix = clampUnitFloat(rib * 0.42 + vein * 0.38 + pores * 0.20)

                    r = lerp(baseRGB.0 * 0.82, lerp(baseRGB.0, innerRGB.0, 0.28), toneMix)
                    g = lerp(baseRGB.1 * 0.82, lerp(baseRGB.1, innerRGB.1, 0.28), toneMix)
                    b = lerp(baseRGB.2 * 0.82, lerp(baseRGB.2, innerRGB.2, 0.28), toneMix)

                    h = clampUnitFloat(0.46 + (rib - 0.5) * 0.20 + (pores - 0.5) * 0.14)
                    rough = clampFloat(lerp(0.64, 0.26, wetness) + (1.0 - rib) * 0.08, min: 0.22, max: 0.78)

                case .floralFoam:
                    // Unmistakable dry Oasis floral foam porous micro-cellular sponge matrix
                    let (f1, f2) = voronoiF1F2(u: u, v: v, grid: microGrid, siteX: mSiteX, siteY: mSiteY)
                    let poreCenter = smoothstep(0.36, 0.06, f1)
                    let cellWall = smoothstep(0.14, 0.02, f2 - f1)
                    let dust = tileableValueNoise(u: u, v: v, periodX: 64, periodY: 64, seed: seed &+ 37)

                    r = lerp(baseRGB.0, innerRGB.0 * 0.65, poreCenter * 0.58)
                    g = lerp(baseRGB.1, innerRGB.1 * 0.65, poreCenter * 0.58)
                    b = lerp(baseRGB.2, innerRGB.2 * 0.65, poreCenter * 0.58)

                    let rimLift = cellWall * 0.18 + (dust - 0.5) * 0.10
                    r = clampUnitFloat(r + rimLift * 0.25)
                    g = clampUnitFloat(g + rimLift * 0.30)
                    b = clampUnitFloat(b + rimLift * 0.25)

                    h = clampUnitFloat(0.58 - poreCenter * 0.42 + cellWall * 0.16 + (dust - 0.5) * 0.12)
                    rough = clampFloat(0.86 + poreCenter * 0.08 + (dust - 0.5) * 0.04, min: 0.84, max: 0.96)

                case .ceramicGlaze:
                    // Delicate kiln-fired satin-gloss porcelain & smooth macaron eggshell with subtle glaze flecks
                    let glaze = tileableValueNoise(u: u, v: v, periodX: 6, periodY: 6, seed: seed)
                    let micro = tileableValueNoise(u: u, v: v, periodX: 36, periodY: 36, seed: seed &+ 29)
                    let fleck = hashFloat(x: x >> 1, y: y >> 1, seed: seed &+ 71)
                    let ironFleck: Float = fleck > 0.990 ? 0.38 : 0.0

                    r = lerp(baseRGB.0 * 0.93, innerRGB.0, glaze * 0.18)
                    g = lerp(baseRGB.1 * 0.93, innerRGB.1, glaze * 0.18)
                    b = lerp(baseRGB.2 * 0.93, innerRGB.2, glaze * 0.18)

                    if ironFleck > 0.0 {
                        r = lerp(r, 0.36, ironFleck)
                        g = lerp(g, 0.31, ironFleck)
                        b = lerp(b, 0.27, ironFleck)
                    }

                    h = clampUnitFloat(0.50 + (glaze - 0.5) * 0.06 + (micro - 0.5) * 0.05)
                    rough = clampFloat(0.18 + (1.0 - glaze) * 0.09 + ironFleck * 0.16, min: 0.15, max: 0.34)

                case .crystalMineral:
                    // Angular Voronoi cleaved mineral facets (Rose Quartz, Kohakutou Jewel, Sea Salt)
                    let (f1, f2, cellHash) = voronoiFacet(u: u, v: v, grid: microGrid, siteX: mSiteX, siteY: mSiteY, seed: seed)
                    let ridge = smoothstep(0.10, 0.0, f2 - f1)
                    let facetShade = 0.84 + cellHash * 0.30

                    r = clampUnitFloat(lerp(baseRGB.0 * facetShade, innerRGB.0, ridge * 0.52))
                    g = clampUnitFloat(lerp(baseRGB.1 * facetShade, innerRGB.1, ridge * 0.52))
                    b = clampUnitFloat(lerp(baseRGB.2 * facetShade, innerRGB.2, ridge * 0.52))

                    h = clampUnitFloat(0.36 + (1.0 - min(f1, 1.0)) * 0.44 + cellHash * 0.12 - ridge * 0.18)
                    rough = clampFloat(0.12 + cellHash * 0.10 + ridge * 0.22, min: 0.10, max: 0.38)

                case .glossyPolymer:
                    // Translucent glossy LDPE bubble-wrap air pillows & glossy floam slime membrane
                    let pillowU = (u * 8.0).truncatingRemainder(dividingBy: 1.0) - 0.5
                    let pillowV = (v * 8.0).truncatingRemainder(dividingBy: 1.0) - 0.5
                    let distSq = pillowU * pillowU + pillowV * pillowV
                    let dome: Float = distSq < 0.18 ? sqrt(max(0.0, 1.0 - distSq / 0.18)) : 0.0
                    let sheen = tileableValueNoise(u: u, v: v, periodX: 12, periodY: 12, seed: seed)

                    r = lerp(baseRGB.0 * 0.90, innerRGB.0, dome * 0.48 + sheen * 0.12)
                    g = lerp(baseRGB.1 * 0.90, innerRGB.1, dome * 0.48 + sheen * 0.12)
                    b = lerp(baseRGB.2 * 0.90, innerRGB.2, dome * 0.48 + sheen * 0.12)

                    h = clampUnitFloat(0.28 + dome * 0.58 + (sheen - 0.5) * 0.06)
                    rough = clampFloat(0.10 + (1.0 - dome) * 0.12, min: 0.08, max: 0.26)

                case .waxSeal:
                    // Molten stamped sealing wax & rich tempered dark cacao bar
                    let flow = tileableValueNoise(u: u, v: v, periodX: 5, periodY: 5, seed: seed)
                    let micro = tileableValueNoise(u: u, v: v, periodX: 28, periodY: 28, seed: seed &+ 31)
                    let ring = 0.5 + 0.5 * fastSin((sqrt((u - 0.5) * (u - 0.5) + (v - 0.5) * (v - 0.5)) * 10.0 + flow * 0.8) * twoPi)

                    r = lerp(innerRGB.0, baseRGB.0, 0.42 + flow * 0.42 + ring * 0.16)
                    g = lerp(innerRGB.1, baseRGB.1, 0.42 + flow * 0.42 + ring * 0.16)
                    b = lerp(innerRGB.2, baseRGB.2, 0.42 + flow * 0.42 + ring * 0.16)

                    h = clampUnitFloat(0.46 + (flow - 0.5) * 0.16 + (ring - 0.5) * 0.14 + (micro - 0.5) * 0.06)
                    rough = clampFloat(0.28 + (1.0 - flow) * 0.12 + (micro - 0.5) * 0.04, min: 0.26, max: 0.46)
                }

                // MARK: Dynamic 5-Stage Progressive Visual Fracture Fissures (Buckets 1..4)
                if crackBucket > 0 {
                    // Jagged organic warp so cracks cleave naturally like real crystal/caramel/chalk
                    let jx = (tileableValueNoise(u: u, v: v, periodX: 16, periodY: 16, seed: seed &+ 701) - 0.5) * 0.055
                    let jy = (tileableValueNoise(u: u, v: v, periodX: 16, periodY: 16, seed: seed &+ 809) - 0.5) * 0.055
                    let wu = (u + jx + 1.0).truncatingRemainder(dividingBy: 1.0)
                    let wv = (v + jy + 1.0).truncatingRemainder(dividingBy: 1.0)

                    let (pf1, pf2) = voronoiF1F2(u: wu, v: wv, grid: primaryCells, siteX: pSiteX, siteY: pSiteY)
                    let primaryEdge = pf2 - pf1

                    // Mask cracks outward from central stress zone at lower buckets, full surface at buckets 3-4
                    let stressField = tileableValueNoise(u: u, v: v, periodX: 3, periodY: 3, seed: seed &+ 907)
                    let coverageThreshold: Float
                    let primaryWidth: Float
                    switch crackBucket {
                    case 1: coverageThreshold = 0.56; primaryWidth = 0.024
                    case 2: coverageThreshold = 0.34; primaryWidth = 0.036
                    case 3: coverageThreshold = 0.14; primaryWidth = 0.046
                    default: coverageThreshold = 0.0; primaryWidth = 0.058
                    }
                    let zoneMask = smoothstep(coverageThreshold - 0.10, coverageThreshold + 0.14, stressField)
                    var fissure = smoothstep(primaryWidth, 0.004, primaryEdge) * zoneMask

                    // Add fine spiderweb secondary branching fracture network in buckets 3 & 4
                    if crackBucket >= 3 {
                        let (sf1, sf2) = voronoiF1F2(u: wu, v: wv, grid: secondaryCells, siteX: sSiteX, siteY: sSiteY)
                        let secondaryEdge = sf2 - sf1
                        let secWidth: Float = crackBucket == 3 ? 0.034 : 0.052
                        let secWeight: Float = crackBucket == 3 ? 0.68 : 0.94
                        let secCrack = smoothstep(secWidth, 0.004, secondaryEdge) * secWeight
                        fissure = max(fissure, secCrack)
                    }

                    // Halo flank around each fracture lip for realistic crisp light catching
                    let lipHalo = smoothstep(primaryWidth * 2.1, primaryWidth * 0.6, primaryEdge) * zoneMask * 0.35

                    if fissure > 0.005 || lipHalo > 0.005 {
                        if isLuminousCrack {
                            // Translucent / Frost / Sugar / Crystal: glowing frost-white internal cleavage veins!
                            let frostR: Float = lerp(innerRGB.0, 0.95, 0.68)
                            let frostG: Float = lerp(innerRGB.1, 0.97, 0.68)
                            let frostB: Float = lerp(innerRGB.2, 0.99, 0.68)
                            let crackBlend = clampUnitFloat(fissure * (0.72 + crackIntensityNorm * 0.25))
                            r = lerp(r, frostR, crackBlend)
                            g = lerp(g, frostG, crackBlend)
                            b = lerp(b, frostB, crackBlend)

                            // Crisp frosted lip scattering
                            r = lerp(r, frostR, lipHalo * 0.38)
                            g = lerp(g, frostG, lipHalo * 0.38)
                            b = lerp(b, frostB, lipHalo * 0.38)

                            h = clampUnitFloat(h - fissure * 0.34 + lipHalo * 0.08)
                            rough = clampFloat(lerp(rough, 0.58, crackBlend), min: 0.06, max: 0.85)
                        } else {
                            // Opaque / Bakery / Chalk / Soap / Honeycomb: shadowed crevice exposing inner flesh!
                            let coreShadowR = innerRGB.0 * 0.42
                            let coreShadowG = innerRGB.1 * 0.42
                            let coreShadowB = innerRGB.2 * 0.42
                            let deepCrevice = clampUnitFloat(fissure * (0.78 + crackIntensityNorm * 0.20))

                            // Brightened exposed inner rim right along the fissure lip
                            r = lerp(r, innerRGB.0, lipHalo * 0.52)
                            g = lerp(g, innerRGB.1, lipHalo * 0.52)
                            b = lerp(b, innerRGB.2, lipHalo * 0.52)

                            // Deep dark canyon inside the crack center
                            r = lerp(r, coreShadowR, deepCrevice)
                            g = lerp(g, coreShadowG, deepCrevice)
                            b = lerp(b, coreShadowB, deepCrevice)

                            h = clampUnitFloat(h - fissure * 0.42 + lipHalo * 0.07)
                            rough = clampFloat(lerp(rough, 0.92, deepCrevice), min: 0.12, max: 0.96)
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
            wrapRepeat: optical.wrapRepeat,
            resolution: size
        )
    }

    // MARK: - Style Optical Profile Tuning

    private struct StyleOpticalProfile {
        let metalness: CGFloat
        let normalStrength: Float
        let normalIntensity: CGFloat // Strictly bounded 0.08...0.32
        let fresnelExponent: CGFloat
        let transparency: CGFloat
        let clearCoat: CGFloat
        let wrapRepeat: Float
    }

    private static func opticalParameters(for style: SpecimenSurfaceStyle, wetness: Float) -> StyleOpticalProfile {
        let wet = CGFloat(clampUnitFloat(wetness))
        switch style {
        case .frostedFruit:
            return StyleOpticalProfile(metalness: 0.02, normalStrength: 0.44, normalIntensity: 0.20, fresnelExponent: 1.8 + wet * 0.5, transparency: 1.0, clearCoat: 0.22 + wet * 0.25, wrapRepeat: 1.0)
        case .crystalIce:
            return StyleOpticalProfile(metalness: 0.04, normalStrength: 0.34, normalIntensity: 0.14, fresnelExponent: 2.6, transparency: 0.78, clearCoat: 0.65, wrapRepeat: 1.0)
        case .sugarGlaze:
            return StyleOpticalProfile(metalness: 0.02, normalStrength: 0.36, normalIntensity: 0.15, fresnelExponent: 2.3, transparency: 0.92, clearCoat: 0.72, wrapRepeat: 1.0)
        case .honeycombWax:
            return StyleOpticalProfile(metalness: 0.01, normalStrength: 0.56, normalIntensity: 0.28, fresnelExponent: 1.9, transparency: 1.0, clearCoat: 0.35 + wet * 0.25, wrapRepeat: 1.0)
        case .chalkPowder:
            return StyleOpticalProfile(metalness: 0.0, normalStrength: 0.42, normalIntensity: 0.20, fresnelExponent: 1.15, transparency: 1.0, clearCoat: 0.0, wrapRepeat: 1.0)
        case .blisteredCrust:
            return StyleOpticalProfile(metalness: 0.0, normalStrength: 0.54, normalIntensity: 0.26, fresnelExponent: 1.25, transparency: 1.0, clearCoat: 0.0, wrapRepeat: 1.0)
        case .artisanSoap:
            return StyleOpticalProfile(metalness: 0.01, normalStrength: 0.28, normalIntensity: 0.12, fresnelExponent: 1.55, transparency: 1.0, clearCoat: 0.18, wrapRepeat: 1.0)
        case .kineticSand:
            return StyleOpticalProfile(metalness: 0.02, normalStrength: 0.52, normalIntensity: 0.26, fresnelExponent: 1.25, transparency: 1.0, clearCoat: 0.0, wrapRepeat: 1.0)
        case .crispBotanical:
            return StyleOpticalProfile(metalness: 0.01, normalStrength: 0.40, normalIntensity: 0.18, fresnelExponent: 1.45 + wet * 0.4, transparency: 1.0, clearCoat: wet * 0.32, wrapRepeat: 1.0)
        case .floralFoam:
            return StyleOpticalProfile(metalness: 0.0, normalStrength: 0.58, normalIntensity: 0.28, fresnelExponent: 1.1, transparency: 1.0, clearCoat: 0.0, wrapRepeat: 1.0)
        case .ceramicGlaze:
            return StyleOpticalProfile(metalness: 0.02, normalStrength: 0.26, normalIntensity: 0.10, fresnelExponent: 1.85, transparency: 1.0, clearCoat: 0.48, wrapRepeat: 1.0)
        case .crystalMineral:
            return StyleOpticalProfile(metalness: 0.06, normalStrength: 0.50, normalIntensity: 0.24, fresnelExponent: 2.25, transparency: 0.90, clearCoat: 0.52, wrapRepeat: 1.0)
        case .glossyPolymer:
            return StyleOpticalProfile(metalness: 0.03, normalStrength: 0.34, normalIntensity: 0.14, fresnelExponent: 2.45, transparency: 0.80, clearCoat: 0.70, wrapRepeat: 1.0)
        case .waxSeal:
            return StyleOpticalProfile(metalness: 0.02, normalStrength: 0.38, normalIntensity: 0.16, fresnelExponent: 1.65, transparency: 1.0, clearCoat: 0.24, wrapRepeat: 1.0)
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

    private static func maxLumaForStyle(_ style: SpecimenSurfaceStyle) -> Float {
        switch style {
        case .chalkPowder, .ceramicGlaze, .crystalIce:
            return 0.82
        case .crystalMineral, .glossyPolymer:
            return 0.80
        default:
            return 0.76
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
    private static func groundedAlbedo(from hex: UInt32, maxLuma: Float) -> (Float, Float, Float) {
        let (r0, g0, b0) = rgbComponents(from: hex)
        let luma = 0.299 * r0 + 0.587 * g0 + 0.114 * b0
        let scale: Float
        if luma > maxLuma {
            scale = maxLuma / max(luma, 0.001)
        } else if luma < 0.06 {
            scale = 0.06 / max(luma, 0.015)
        } else {
            scale = 1.0
        }
        return (
            clampUnitFloat(r0 * scale),
            clampUnitFloat(g0 * scale),
            clampUnitFloat(b0 * scale)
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
